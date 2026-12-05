"""Check the E.3 FSDR create plan. No mutation or destroy mode is implemented."""
import copy
import json
import sys
import e2_guard
from e1_guard import require, read, fixture, WORKLOAD, CLOUD_GUARD

BUCKET = 'oci_objectstorage_bucket.logs[0]'
PRIMARY = 'oci_disaster_recovery_dr_protection_group.primary[0]'
STANDBY = 'oci_disaster_recovery_dr_protection_group.standby[0]'
PLAN = 'oci_disaster_recovery_dr_plan.failover[0]'
RECOVERY = {BUCKET, PRIMARY, STANDBY, PLAN}


def reference(expression, target):
    refs = expression.get('references', [])
    require(target in refs and all(ref == target or target.startswith(ref + '.')
            or target.startswith(ref + '[') for ref in refs),
            'unreviewed FSDR resource reference')


def check_plan(plan, expected):
    lab = expected['lab']
    for key in ('enable_recovery', 'enable_volume_replication'):
        require(expected[key] is True and plan['variables'][key]['value'] is True,
                'FSDR and replication must be explicitly enabled')
    changes = {r['address']: r['change'] for r in plan['resource_changes'] if r['mode']=='managed'}
    allowed = WORKLOAD | CLOUD_GUARD | RECOVERY | {'oci_core_volume_group.boot[0]'}
    require(set(changes) <= allowed and RECOVERY <= changes.keys(),
            'missing or unreviewed FSDR resource')
    configs = {r['address']:r for r in plan['configuration']['root_module']['resources']}
    values, expressions = {}, {}
    for address in RECOVERY:
        change = changes[address]
        require(change['actions']==['create'], 'FSDR readiness permits creates only')
        value = change['after']; values[address] = value
        require(value['freeform_tags'].get('oci-lab-e1-run')==lab['run_id'], 'unexpected FSDR ownership')
        if address != PLAN:
            require(value['compartment_id']==lab['compartment_id'], 'unexpected FSDR compartment')
        config = configs[address.removesuffix('[0]')]
        require(config['provider_config_key']=='oci', 'unexpected FSDR provider')
        expressions[address] = config['expressions']
    bucket = values[BUCKET]
    require(bucket['access_type']=='NoPublicAccess' and bucket['namespace']==lab['namespace']
            and bucket['name']==lab['run_id']+'-logs', 'unexpected log bucket privacy or identity')
    for group in (PRIMARY,STANDBY):
        log = expressions[group]['log_location']
        require(len(log)==1, 'expected one log location')
        reference(log[0]['bucket'], 'oci_objectstorage_bucket.logs[0].name')
        reference(log[0]['namespace'], 'oci_objectstorage_bucket.logs[0].namespace')
    association = values[PRIMARY]['association']
    require(len(association)==1 and association[0]['role']=='PRIMARY'
            and association[0]['peer_region']==lab['region'], 'unexpected peer region or role')
    reference(expressions[PRIMARY]['association'][0]['peer_id'],
              'oci_disaster_recovery_dr_protection_group.standby[0].id')
    require(not values[STANDBY].get('members') and not values[STANDBY].get('association'),
            'standby must start without members or a competing association')
    members = values[PRIMARY]['members']; member_config = expressions[PRIMARY]['members']
    require(len(members)==len(member_config)==2, 'expected exactly two primary members')
    require({m['member_type'] for m in members}=={'VOLUME_GROUP','COMPUTE_INSTANCE_MOVABLE'},
            'unexpected primary members')
    for member, config in zip(members,member_config):
        if member['member_type']=='VOLUME_GROUP':
            reference(config['member_id'], 'oci_core_volume_group.boot[0].id')
            continue
        reference(config['member_id'], 'oci_core_instance.primary.id')
        require(member['destination_compartment_id']==lab['compartment_id']
                and member['destination_availability_domain']==lab['standby_ad'],
                'unexpected compute destination')
        mappings = member['vnic_mappings']
        require(len(mappings)==1 and len(config['vnic_mappings'])==1
                and not mappings[0].get('destination_reserved_public_ip_id'),
                'unexpected or public compute VNIC mapping')
        mapping = config['vnic_mappings'][0]
        reference(mapping['destination_subnet_id'], 'oci_core_subnet.standby.id')
        reference(mapping['source_vnic_id'], 'data.oci_core_vnic_attachments.primary[0].vnic_attachments')
    require(values[PLAN]['type']=='FAILOVER', 'expected a Failover plan')
    reference(expressions[PLAN]['dr_protection_group_id'],
              'oci_disaster_recovery_dr_protection_group.standby[0].id')
    delegated = copy.deepcopy(plan); delegated_expected = copy.deepcopy(expected)
    delegated['resource_changes'] = [r for r in delegated['resource_changes'] if r['address'] not in RECOVERY]
    delegated['variables']['enable_recovery']['value'] = False
    delegated_expected['enable_recovery'] = False
    e2_guard.check_plan(delegated, delegated_expected, 'create', None)


def check_cleanup_plan(plan, expected, mode, state):
    require(mode in ('destroy','disable-replication'), 'unsupported cleanup mode')
    lab = expected['lab']
    require(plan['variables']['enable_recovery']['value'] is True
            and expected['enable_recovery'] is True, 'cleanup must retain FSDR inputs')
    for resource in plan['resource_changes']:
        if resource['mode']!='managed' or resource['address'] not in RECOVERY:
            continue
        address=resource['address']; change=resource['change']
        require(change['actions'] in ([['delete'],['no-op']] if mode=='destroy' else [['no-op']]),
                'unreviewed FSDR cleanup mutation')
        if change['actions']==['no-op']: continue
        value=change['before']
        require(value['id']==state.get(address)
                and value['freeform_tags'].get('oci-lab-e1-run')==lab['run_id'],
                'unverified FSDR cleanup identity or tag')
        if address==PLAN:
            require(value['dr_protection_group_id']==state.get(STANDBY),
                    'unverified plan protection group')
        else:
            require(value['compartment_id']==lab['compartment_id'], 'unverified cleanup compartment')
    delegated=copy.deepcopy(plan); settings=copy.deepcopy(expected)
    delegated['resource_changes']=[r for r in delegated['resource_changes'] if r['address'] not in RECOVERY]
    delegated['variables']['enable_recovery']['value']=False
    settings['enable_recovery']=False
    e2_guard.check_plan(delegated,settings,mode,state)


def main(command, *args):
    if command=='fixture': print(json.dumps(fixture(*args)))
    elif command=='plan':
        mode, plan, expected, state = args
        if mode=='create': check_plan(read(plan),read(expected))
        else: check_cleanup_plan(read(plan),read(expected),mode,read(state))
    elif command in ('replica','activation'): return e2_guard.main(command,*args)
    elif command=='recovered': return e2_guard.e1_guard.main(command,*args)
    else: raise ValueError('unsupported E.3 operation')

if __name__=='__main__':
    try: sys.exit(main(*sys.argv[1:]))
    except (ValueError, KeyError, TypeError, OSError, StopIteration, IndexError) as error:
        print(f'E.3 readiness check failed: {error}',file=sys.stderr)
        sys.exit(1)
