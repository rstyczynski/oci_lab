"""Validate E.2 native OCI evidence; these functions perform no cloud operations."""

from datetime import datetime
import copy
import json
import sys

import e1_guard
from e1_guard import require


def check_plan(plan, expected, mode, state):
    """Permit one reviewed storage addition while retaining E.1's checks."""
    address = 'oci_core_volume_group.boot[0]'
    allowed = e1_guard.WORKLOAD | e1_guard.CLOUD_GUARD | {address}
    require(all(r['address'] in allowed for r in plan['resource_changes'] if r['mode'] == 'managed'),
            'unreviewed E.2 resource')
    changes = {r['address']: r['change'] for r in plan['resource_changes']
               if r['mode'] == 'managed'}
    require(set(changes) <= allowed, 'unreviewed E.2 resource')
    require(expected['enable_volume_replication'] is True
            and plan['variables']['enable_volume_replication']['value'] is True,
            'storage replication must be explicitly enabled')
    lab = expected['lab']
    if mode == 'disable-replication':
        require(expected.get('disable_volume_group_replication') is True
                and plan['variables']['disable_volume_group_replication']['value'] is True,
                'cleanup must explicitly disable replication')
        require(address in changes, 'missing source group cleanup update')
        for key, change in changes.items():
            if key != address:
                require(change['actions'] == ['no-op'], 'cleanup changes another resource')
        change = changes[address]
        require(change['actions'] == ['update'], 'cleanup must update in place')
        before, after = change['before'], change['after']
        require(before['id'] == state.get(address) == after['id']
                and before['compartment_id'] == lab['compartment_id']
                and before['availability_domain'] == lab['primary_ad']
                and before['freeform_tags'].get('oci-lab-e1-run') == lab['run_id'],
                'unverified source group cleanup identity')
        require(after['volume_group_replicas_deletion'] is True
                and after['preserve_volume_replica'] is False,
                'cleanup must disable all replication')
        allowed_changes = {'volume_group_replicas_deletion', 'preserve_volume_replica',
                           'volume_group_replicas'}
        require(all(before.get(key) == after.get(key)
                    for key in (before.keys() | after.keys()) - allowed_changes),
                'cleanup changes group membership or unrelated fields')
        delegated = copy.deepcopy(plan)
        delegated['resource_changes'] = [r for r in delegated['resource_changes'] if r['address'] != address]
        e1_guard.check_plan(delegated, expected, 'destroy', state)
        return
    if mode == 'create':
        require(plan['variables'].get('disable_volume_group_replication', {}).get('value', False) is False,
                'setup cannot disable its replica')
        require(address in changes, 'missing source volume group')
    if address in changes:
        change = changes[address]
        require(change['actions'] in ([['delete'], ['no-op']] if mode == 'destroy' else [['create']]),
                'unexpected volume group action')
        if change['actions'] != ['no-op']:
            value = change['before' if mode == 'destroy' else 'after']
            require(value['compartment_id'] == lab['compartment_id']
                    and value['freeform_tags'].get('oci-lab-e1-run') == lab['run_id'],
                    'unexpected volume group scope or ownership')
            if mode == 'destroy':
                require(value['id'] == state.get(address), 'unverified volume group state identity')
            else:
                require(value['availability_domain'] == lab['primary_ad']
                        and len(value['volume_group_replicas']) == 1
                        and value['volume_group_replicas'][0]['availability_domain'] == lab['standby_ad']
                        and len(value['source_details']) == 1
                        and value['source_details'][0]['type'] == 'volumeIds',
                        'unexpected volume group source or replica placement')
                config = next(r for r in plan['configuration']['root_module']['resources']
                              if r['address'] == 'oci_core_volume_group.boot')
                refs = config['expressions']['source_details'][0]['volume_ids']['references']
                require(config['provider_config_key'] == 'oci'
                        and refs[0] == 'oci_core_instance.primary.boot_volume_id'
                        and set(refs) <= {'oci_core_instance.primary.boot_volume_id', 'oci_core_instance.primary'},
                        'volume group must use the verified primary boot volume')
    delegated = copy.deepcopy(plan)
    delegated['resource_changes'] = [r for r in delegated['resource_changes'] if r['address'] != address]
    delegated['variables']['enable_volume_replication']['value'] = False
    e1_guard.check_plan(delegated, expected, mode, state)


def timestamp(value):
    parsed = datetime.fromisoformat(value.replace("Z", "+00:00"))
    require(parsed.utcoffset() is not None, "timestamp must include a timezone")
    return parsed


def replica_ready(replica, replica_id, source_id, standby_ad, marker_time):
    """Keep the full timestamp precision; equal or older sync is insufficient."""
    try:
        return (replica["id"] == replica_id
                and replica["volume-group-id"] == source_id
                and replica["availability-domain"] == standby_ad
                and replica["lifecycle-state"] == "AVAILABLE"
                and timestamp(replica["time-last-synced"]) > timestamp(marker_time))
    except (ValueError, KeyError, TypeError, AttributeError):
        return False


def activated_boot(group, boot_volumes, replica_id, child, standby_ad):
    """Identify the sole boot member of this one-VM activation experiment.

    Pass native group data and boot-volume list data, without their CLI envelopes.
    This verifies lineage and placement, not hydration, guest boot or marker data.
    """
    try:
        require(group["compartment-id"] == child
                and group["availability-domain"] == standby_ad
                and group["lifecycle-state"] == "AVAILABLE",
                "activated group is outside the expected scope or unavailable")
        source = group["source-details"]
        require(source["type"] == "volumeGroupReplicaId"
                and source["volume-group-replica-id"] == replica_id,
                "activated group has unexpected replica lineage")
        members = group["volume-ids"]
        require(isinstance(members, list) and len(members) == 1,
                "expected exactly one activated volume")
        candidates = [boot for boot in boot_volumes if boot["id"] == members[0]]
        require(len(candidates) == 1, "expected exactly one activated boot volume")
        boot = candidates[0]
        require(boot["volume-group-id"] == group["id"]
                and boot["compartment-id"] == child
                and boot["availability-domain"] == standby_ad
                and boot["lifecycle-state"] == "AVAILABLE",
                "boot volume is outside the activated group or unavailable")
        return boot["id"]
    except (KeyError, TypeError, IndexError) as error:
        raise ValueError("incomplete native activation evidence") from error


def main(command, *args):
    if command == 'fixture':
        print(json.dumps(e1_guard.fixture(*args)))
    elif command == 'plan':
        mode, plan, expected, state = args
        check_plan(e1_guard.read(plan), e1_guard.read(expected), mode,
                   e1_guard.read(state) if mode in ('destroy', 'disable-replication') else None)
    elif command == 'replica':
        path, replica, source, ad, marker = args
        return 0 if replica_ready(e1_guard.read(path)['data'], replica, source, ad, marker) else 1
    elif command == 'activation':
        group, boots, replica, child, ad = args
        print(activated_boot(e1_guard.read(group)['data'], e1_guard.read(boots)['data'], replica, child, ad))
    else:
        raise ValueError('unknown E.2 evidence check')
    return 0


if __name__ == '__main__':
    try:
        sys.exit(main(*sys.argv[1:]))
    except (ValueError, KeyError, TypeError, OSError, StopIteration, IndexError) as error:
        print(f'E.2 evidence check failed: {error}', file=sys.stderr)
        sys.exit(1)
