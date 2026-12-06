"""Validate saved native transition evidence. No OCI mutation or orchestration."""
import argparse
import json
from pathlib import Path


def require(condition, message):
    if not condition:
        raise ValueError(message)


def check_pair(primary, standby, scope, drill=False):
    require(scope['primary'] != scope['standby'], 'groups must be distinct')
    for group, identity, peer, role in (
        (primary, scope['primary'], scope['standby'], 'PRIMARY'),
        (standby, scope['standby'], scope['primary'], 'STANDBY'),
    ):
        data = group['data']
        require(data['id'] == identity, 'group identity differs')
        require(data['compartment-id'] == scope['compartment'], 'compartment differs')
        require(data['freeform-tags']['oci-lab-e1-run'] == scope['run'], 'owner differs')
        require(data['peer-id'] == peer and data['role'] == role, 'peer or role differs')
        require(data['lifecycle-state'] == ('INACTIVE' if drill else 'ACTIVE'),
                'group lifecycle differs')
        substate = data.get('lifecycle-sub-state')
        require(substate == 'DR_DRILL_IN_PROGRESS' if drill else substate in (None, 'NONE'),
                'group substate differs')


def check_execution(execution, expected):
    data = execution['data']
    for key in ('id', 'plan-id', 'dr-protection-group-id', 'plan-execution-type'):
        require(data[key] == expected[key], 'execution correlation differs: ' + key)
    require(data['lifecycle-state'] == 'SUCCEEDED', 'execution did not succeed')



def check_journey(directory):
    """Qualify IT-1..4 from actual native responses, never summary booleans."""
    from e2_guard import replica_ready
    directory = Path(directory).resolve(strict=True)
    read = lambda name: json.loads((directory / name).read_text())
    text = lambda name: (directory / name).read_text().strip()
    lab, settings = read('lab.json'), read('lab.tfvars.json')['lab']
    a, b = lab['primary_group_id'], lab['standby_group_id']
    scope = dict(primary=a, standby=b, compartment=settings['compartment_id'], run=settings['run_id'])
    reverse = scope | {'primary': b, 'standby': a}
    for first, second, expected, drill in (
        ('reverse-primary.json', 'reverse-standby.json', reverse, False),
        ('returned-primary.json', 'returned-standby.json', scope, False),
        ('drill-primary.json', 'drill-standby.json', scope, True),
        ('stopped-drill-primary.json', 'stopped-drill-standby.json', scope, False),
        ('outward-primary.json', 'outward-standby.json', reverse, False),
        ('final-primary.json', 'final-standby.json', scope, False),
    ):
        check_pair(read(first), read(second), expected, drill)
    executions = (
        ('precheck', 'failover-plan.json', b, 'FAILOVER_PRECHECK'),
        ('failover', 'failover-plan.json', b, 'FAILOVER'),
        ('return-precheck', 'return-plan.json', a, 'SWITCHOVER_PRECHECK'),
        ('return', 'return-plan.json', a, 'SWITCHOVER'),
        ('postreturn-precheck', 'outward-plan.json', b, 'SWITCHOVER_PRECHECK'),
        ('postreturn-failover-precheck', 'postreturn-failover-plan.json', b, 'FAILOVER_PRECHECK'),
        ('start-drill-precheck', 'start-drill-plan.json', b, 'START_DRILL_PRECHECK'),
        ('start-drill', 'start-drill-plan.json', b, 'START_DRILL'),
        ('stop-drill-precheck', 'stop-drill-plan.json', b, 'STOP_DRILL_PRECHECK'),
        ('stop-drill', 'stop-drill-plan.json', b, 'STOP_DRILL'),
        ('postdrill-precheck', 'outward-plan.json', b, 'SWITCHOVER_PRECHECK'),
        ('outward', 'outward-plan.json', b, 'SWITCHOVER'),
        ('final-return-precheck', 'final-return-plan.json', a, 'SWITCHOVER_PRECHECK'),
        ('final-return', 'final-return-plan.json', a, 'SWITCHOVER'),
        ('final-protection-precheck', 'final-protection-plan.json', b, 'SWITCHOVER_PRECHECK'),
        ('final-failover-precheck', 'final-failover-plan.json', b, 'FAILOVER_PRECHECK'),
    )
    for label, plan_file, group, kind in executions:
        plan = read(plan_file)['data']
        require(plan['dr-protection-group-id'] == group and
                plan['lifecycle-state'] == 'ACTIVE' and
                plan['compartment-id'] == scope['compartment'] and
                plan['freeform-tags']['oci-lab-e1-run'] == scope['run'] and
                plan['type'] == kind.removesuffix('_PRECHECK'),
                'native plan scope, type or readiness differs')
        submitted = read(label + '-submit.json')['data']['id']
        record = ('failover.json' if label == 'failover' else
                  label + ('-execution.json' if label in ('return', 'start-drill', 'stop-drill', 'outward', 'final-return') else '.json'))
        check_execution(read(record), {'id': submitted, 'plan-id': plan['id'],
            'dr-protection-group-id': group, 'plan-execution-type': kind})
    require((directory / 'crash-marker-expected').read_bytes() ==
            (directory / 'marker-recovered').read_bytes(), 'crash marker differs')
    require(read('source-stop.json')['data']['id'] == lab['primary_id'] and
            read('source-stop.json')['data']['lifecycle-state'] == 'STOPPED',
            'source crash was not verified')
    guest_cases = (
        ('returned', 'returned-instance.json', 'returned-vnics.json', 'return-written', settings['primary_ad'], lab['primary_subnet_id'], 'returned-primary.json', 'postreturn-volume-group.json'),
        ('outward', 'outward-instance.json', 'outward-vnics.json', 'return-written', settings['standby_ad'], lab['standby_subnet_id'], 'outward-primary.json', 'final-reverse-volume.json'),
        ('final-return', 'final-return-instance.json', 'final-return-vnics.json', 'final-write-output', settings['primary_ad'], lab['primary_subnet_id'], 'final-primary.json', 'final-protection-group.json'),
    )
    for label, instance_file, vnic_file, marker_file, ad, subnet, owner_file, volume_file in guest_cases:
        instance = read(instance_file)['data']
        members = [member['member-id'] for member in read(owner_file)['data']['members']
                   if member['member-type'] == 'COMPUTE_INSTANCE_MOVABLE']
        require(members == [instance['id']], 'guest is not the current native movable member')
        source = instance['source-details']
        require(source['source-type'] == 'bootVolume' and
                source['boot-volume-id'] in read(volume_file)['data']['volume-ids'],
                'guest boot is not in the protected current volume group')
        require(instance['compartment-id'] == settings['compartment_id'] and
                instance['availability-domain'] == ad and instance['lifecycle-state'] == 'RUNNING',
                'guest placement or state differs')
        vnics = read(vnic_file)['data']
        require(len(vnics) == 1 and vnics[0]['subnet-id'] == subnet and
                vnics[0]['is-primary'] and vnics[0]['public-ip'] is None and
                not vnics[0].get('ipv6-addresses'), 'guest is not the expected private endpoint')
        command = read(label + '-read-command.json')['data']
        result = read(label + '-read-execution.json')['data']
        require(command['target']['instance-id'] == instance['id'] and
                result['instance-id'] == instance['id'] and
                result['instance-agent-command-id'] == command['id'], 'guest command correlation differs')
        require(result['lifecycle-state'] == 'SUCCEEDED' and result['content']['exit-code'] == 0 and
                result['content']['text'].encode() == (directory / marker_file).read_bytes(),
                'guest marker differs')
    primary_vm = read('returned-instance.json')['data']['id']
    drill_vm = read('stopped-drill-instance.json')['data']['id']
    require(primary_vm != drill_vm and drill_vm not in read('drill-baseline.json'),
            'drill guest is not isolated from baseline')
    for vm in (primary_vm, drill_vm):
        command = read('during-drill-' + vm + '-command.json')['data']
        result = read('during-drill-' + vm + '-execution.json')['data']
        require(command['target']['instance-id'] == vm and result['instance-id'] == vm and
                result['instance-agent-command-id'] == command['id'], 'drill guest correlation differs')
        require(result['lifecycle-state'] == 'SUCCEEDED' and result['content']['exit-code'] == 0 and
                result['content']['text'].encode() == (directory / 'return-written').read_bytes(),
                'simultaneous drill guest marker differs')
    require(any(instance['id'] == drill_vm and instance['availability-domain'] == settings['standby_ad']
                and instance['lifecycle-state'] == 'RUNNING' for instance in read('drill-instances.json')['data']),
            'drill guest was not running in standby AD')
    drill_vnics = read('drill-vnics.json')['data']
    require(len(drill_vnics) == 1 and drill_vnics[0]['subnet-id'] == lab['standby_subnet_id'] and
            drill_vnics[0]['public-ip'] is None, 'drill endpoint is not the expected private subnet')
    replicas = (
        ('reverse-replica.json', 'reverse-volume.json', 'reverse-primary.json', settings['primary_ad'], 'return-write-completed-at'),
        ('postreturn-replica.json', 'postreturn-volume-group.json', 'returned-primary.json', settings['standby_ad'], 'return-write-completed-at'),
        ('final-reverse-replica.json', 'final-reverse-volume.json', 'outward-primary.json', settings['primary_ad'], 'final-write-completed-at'),
        ('final-protection-replica.json', 'final-protection-group.json', 'final-primary.json', settings['standby_ad'], 'final-write-completed-at'),
    )
    for name, volume_file, owner_file, ad, completed_file in replicas:
        data, volume = read(name)['data'], read(volume_file)['data']
        members = [member['member-id'] for member in read(owner_file)['data']['members']
                   if member['member-type'] == 'VOLUME_GROUP']
        require(len(members) == 1 and volume['id'] == members[0] and
                volume['compartment-id'] == settings['compartment_id'], 'replica source is not the owned current member')
        destinations = [item['volume-group-replica-id'] for item in volume['volume-group-replicas']
                        if item['availability-domain'] == ad]
        require(len(destinations) == 1 and
                replica_ready(data, destinations[0], members[0], ad, text(completed_file)),
                'owned replica is not strictly newer than the completed write')
    # Native plan/execution history persists; it is not a temporary drill stack.
    project = lambda identities: [identity for identity in identities if not
        identity.startswith(('ocid1.drplan.', 'ocid1.drplanexecution.'))]
    for projected, full in (('drill-baseline.json', 'drill-baseline-full.json'),
                            ('post-drill-final.json', 'post-drill-final-full.json')):
        require(read(projected) == project(read(full)), 'drill inventory projection differs')
    require(read('drill-baseline.json') == read('post-drill-final.json'), 'Stop Drill did not restore baseline')
    require(read('stopped-drill-instance.json')['data']['lifecycle-state'] == 'TERMINATED', 'drill guest remains')
    require(read('before.json') == read('final.json'), 'final resource inventory differs from baseline')
    require(not [resource for resource in read('final-state.json').get('values', {}).get('root_module', {}).get('resources', [])
                 if resource['mode'] == 'managed'], 'Terraform managed state is not empty')
    for field in ('id', 'compartment-id', 'security-zone-recipe-id', 'security-zone-target-id', 'lifecycle-state'):
        require(read('zone-before.json')['data'][field] == read('zone-after.json')['data'][field], 'inherited zone changed')
    print('PASS: IT-1 crash return, IT-2 drill, IT-3 outward, IT-4 return, exact teardown')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest='operation', required=True)
    pair = sub.add_parser('pair')
    pair.add_argument('primary', type=Path)
    pair.add_argument('standby', type=Path)
    pair.add_argument('scope', type=Path)
    pair.add_argument('--drill', action='store_true')
    execution = sub.add_parser('execution')
    execution.add_argument('response', type=Path)
    execution.add_argument('expected', type=Path)
    journey = sub.add_parser('journey')
    journey.add_argument('directory', type=Path)
    args = parser.parse_args()
    read = lambda path: json.loads(path.read_text())
    try:
        if args.operation == 'pair':
            check_pair(read(args.primary), read(args.standby), read(args.scope), args.drill)
        elif args.operation == 'journey':
            check_journey(args.directory)
        else:
            check_execution(read(args.response), read(args.expected))
    except (ValueError, KeyError, TypeError) as error:
        parser.exit(1, 'Evidence rejected: ' + str(error) + '\n')
    print('PASS: native ' + args.operation + ' evidence')


if __name__ == '__main__':
    main()
