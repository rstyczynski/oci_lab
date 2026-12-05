"""Synthetic FSDR saved-plan boundary tests, without OCI operations."""
import copy
from pathlib import Path
import sys
import unittest
from unittest.mock import patch
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'integration'))
import e3_guard

class RecoveryPlanTests(unittest.TestCase):
    def setUp(self):
        self.lab = dict(compartment_id='child', run_id='run', region='region',
                        primary_ad='AD-1', standby_ad='AD-2', namespace='namespace')
        self.expected = dict(lab=self.lab, enable_recovery=True, enable_volume_replication=True)
        self.plan = {'variables': {k: {'value': v} for k, v in self.expected.items()},
                     'resource_changes': [], 'configuration': {'root_module': {'resources': []}}}
        self.changes = {}
        self.configs = {}
        for address in e3_guard.RECOVERY:
            base = address.removesuffix('[0]')
            value = dict(compartment_id='child', freeform_tags={'oci-lab-e1-run':'run'})
            config = dict(address=base, provider_config_key='oci', expressions={})
            self.plan['resource_changes'].append(dict(address=address,mode='managed',
                change=dict(actions=['create'],after=value)))
            self.plan['configuration']['root_module']['resources'].append(config)
            self.changes[address] = value
            self.configs[address] = config['expressions']
        self.changes[e3_guard.BUCKET].update(access_type='NoPublicAccess',namespace='namespace',name='run-logs')
        for group in (e3_guard.PRIMARY, e3_guard.STANDBY):
            self.configs[group]['log_location'] = [dict(bucket={'references':['oci_objectstorage_bucket.logs[0].name']},namespace={'references':['oci_objectstorage_bucket.logs[0].namespace']})]
        self.changes[e3_guard.PRIMARY]['association'] = [dict(role='PRIMARY',peer_region='region')]
        self.configs[e3_guard.PRIMARY]['association'] = [dict(peer_id={'references':['oci_disaster_recovery_dr_protection_group.standby[0].id']})]
        self.changes[e3_guard.PRIMARY]['members'] = [dict(member_type='VOLUME_GROUP'),dict(member_type='COMPUTE_INSTANCE_MOVABLE',destination_compartment_id='child',destination_availability_domain='AD-2',vnic_mappings=[{}])]
        self.configs[e3_guard.PRIMARY]['members'] = [dict(member_id={'references':['oci_core_volume_group.boot[0].id']}),dict(member_id={'references':['oci_core_instance.primary.id']},vnic_mappings=[dict(source_vnic_id={'references':['data.oci_core_vnic_attachments.primary[0].vnic_attachments']},destination_subnet_id={'references':['oci_core_subnet.standby.id']})])]
        self.changes[e3_guard.PLAN]['type'] = 'FAILOVER'
        self.configs[e3_guard.PLAN]['dr_protection_group_id'] = dict(references=['oci_disaster_recovery_dr_protection_group.standby[0].id'])

    def check(self, plan=None):
        with patch('e3_guard.e2_guard.check_plan') as delegated:
            e3_guard.check_plan(plan or self.plan,self.expected)
            return delegated.call_args.args

    def test_exact_additions_delegate_base_scope(self):
        delegated, expected, mode, state = self.check()
        self.assertEqual(delegated['resource_changes'],[])
        self.assertFalse(delegated['variables']['enable_recovery']['value'])
        self.assertFalse(expected['enable_recovery'])
        self.assertTrue(expected['enable_volume_replication'])
        self.assertTrue(self.expected['enable_recovery'])

    def test_rejects_bad_scope_placement_type_and_logs(self):
        for address,field,value in [(e3_guard.BUCKET,'access_type','ObjectRead'),(e3_guard.BUCKET,'compartment_id','parent'),(e3_guard.PRIMARY,'freeform_tags',{}),(e3_guard.PLAN,'type','SWITCHOVER'),(e3_guard.STANDBY,'compartment_id','foreign')]:
            bad=copy.deepcopy(self.plan)
            change=next(r for r in bad['resource_changes'] if r['address']==address)
            change['change']['after'][field]=value
            with self.subTest(field=field),self.assertRaises(ValueError): self.check(bad)

    def test_rejects_unreviewed_mutations_and_providers(self):
        for mutation in ('extra','missing','action','provider','switch'):
            bad=copy.deepcopy(self.plan)
            if mutation=='extra': bad['resource_changes'].append(dict(address='oci_identity_policy.foreign',mode='managed',change={}))
            elif mutation=='missing': bad['resource_changes'].pop()
            elif mutation=='action': bad['resource_changes'][0]['change']['actions']=['delete','create']
            elif mutation=='provider': bad['configuration']['root_module']['resources'][0]['provider_config_key']='oci.foreign'
            else: bad['variables']['enable_recovery']['value']=False
            with self.subTest(mutation=mutation),self.assertRaises(ValueError): self.check(bad)

    def test_rejects_wrong_compute_mapping_and_peer(self):
        for mutation in ('ad','region','vnic','subnet','peer','member','public'):
            bad=copy.deepcopy(self.plan)
            value=next(r for r in bad['resource_changes'] if r['address']==e3_guard.PRIMARY)['change']['after']
            expressions=next(r for r in bad['configuration']['root_module']['resources'] if r['address']==e3_guard.PRIMARY.removesuffix('[0]'))['expressions']
            if mutation=='ad': value['members'][1]['destination_availability_domain']='AD-3'
            elif mutation=='region': value['association'][0]['peer_region']='elsewhere'
            elif mutation=='peer': expressions['association'][0]['peer_id']['references']=['var.foreign']
            elif mutation=='member': expressions['members'][0]['member_id']['references']=['var.foreign']
            elif mutation=='public': value['members'][1]['vnic_mappings'][0]['destination_reserved_public_ip_id']='public'
            else: expressions['members'][1]['vnic_mappings'][0]['source_vnic_id' if mutation=='vnic' else 'destination_subnet_id']['references']=['var.foreign']
            with self.subTest(mutation=mutation),self.assertRaises(ValueError): self.check(bad)

if __name__=='__main__': unittest.main()
