"""Peer and execution trust-boundary tests use synthetic native responses."""
import copy
import sys
import unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'integration'))
from transition_evidence import check_pair, check_execution


class EvidenceTests(unittest.TestCase):
    def setUp(self):
        self.scope = dict(primary='a', standby='b', compartment='child', run='owned')
        self.a = {'data': {'id': 'a', 'peer-id': 'b', 'role': 'PRIMARY',
                          'compartment-id': 'child', 'lifecycle-state': 'ACTIVE',
                          'freeform-tags': {'oci-lab-e1-run': 'owned'}}}
        self.b = copy.deepcopy(self.a)
        self.b['data'].update(id='b', **{'peer-id': 'a', 'role': 'STANDBY'})
        self.expected = {'id': 'execution', 'plan-id': 'plan',
                         'dr-protection-group-id': 'b', 'plan-execution-type': 'SWITCHOVER'}
        self.execution = {'data': self.expected | {'lifecycle-state': 'SUCCEEDED'}}

    def test_ready_pair(self):
        check_pair(self.a, self.b, self.scope)

    def test_pair_rejects_wrong_scope_role_peer_and_state(self):
        for side in ('a', 'b'):
            for key, value in (('id', 'foreign'), ('peer-id', 'foreign'),
                               ('role', 'UNKNOWN'), ('compartment-id', 'foreign'),
                               ('lifecycle-state', 'NEEDS_ATTENTION'),
                               ('lifecycle-state', 'UPDATING'),
                               ('lifecycle-sub-state', 'DR_DRILL_IN_PROGRESS'),
                               ('freeform-tags', {'oci-lab-e1-run': 'foreign'})):
                with self.subTest(side=side, key=key):
                    a, b = copy.deepcopy(self.a), copy.deepcopy(self.b)
                    (a if side == 'a' else b)['data'][key] = value
                    with self.assertRaises((ValueError, KeyError, TypeError)):
                        check_pair(a, b, self.scope)
        with self.assertRaises(ValueError):
            check_pair(self.a, self.b, self.scope | {'standby': 'a'})

    def test_drill_requires_native_state_and_preserved_roles(self):
        with self.assertRaises(ValueError):
            check_pair(self.a, self.b, self.scope, drill=True)
        for group in (self.a, self.b):
            group['data'].update(**{'lifecycle-state': 'INACTIVE',
                                   'lifecycle-sub-state': 'DR_DRILL_IN_PROGRESS'})
        check_pair(self.a, self.b, self.scope, drill=True)
        self.b['data']['role'] = 'PRIMARY'
        with self.assertRaises(ValueError):
            check_pair(self.a, self.b, self.scope, drill=True)

    def test_saved_create_plan_private_boundary(self):
        """Use native jq against synthetic plans, including provider string booleans."""
        import json
        import os
        import re
        import subprocess
        import tempfile
        repo=Path(__file__).resolve().parents[2]
        text=(repo/'progress/E.5/sprint_E.5_increment_demo.md').read_text()
        stage=re.search(r'^## Stage 4\..*?(?=^## Stage 5\.)',text,re.M|re.S)[0]
        code=re.search(r'^```bash\n(.*?)^```$',stage,re.M|re.S)[1]
        guard=code[code.index('    terraform -chdir=infra/lab show -json'):]
        addresses=['oci_core_instance.primary','oci_core_route_table.private',
                   'oci_core_security_list.agent','oci_core_service_gateway.lab',
                   'oci_core_subnet.primary','oci_core_subnet.standby','oci_core_vcn.lab',
                   'oci_core_volume_group.boot[0]','oci_disaster_recovery_dr_plan.failover[0]',
                   'oci_disaster_recovery_dr_protection_group.primary[0]',
                   'oci_disaster_recovery_dr_protection_group.standby[0]',
                   'oci_identity_policy.agent','oci_objectstorage_bucket.logs[0]']
        plan={'resource_changes':[{'address':a,'type':a.split('.')[0],'mode':'managed',
              'change':{'actions':['create'],'after':{'compartment_id':'child',
              'freeform_tags':{'oci-lab-e1-run':'owned'},'prohibit_public_ip_on_vnic':True,
              'create_vnic_details':[{'assign_public_ip':'false'}],'access_type':'NoPublicAccess'}}}
              for a in addresses]}
        with tempfile.TemporaryDirectory() as directory:
            def run(candidate):
                env=os.environ | {'demo':directory,'child':'child','run_id':'owned',
                                  'test_plan':json.dumps(candidate)}
                result=subprocess.run(['bash','-ec','terraform() { printf "%s" "$test_plan"; };\n'+guard],
                                      env=env,capture_output=True,text=True)
                return result.returncode
            self.assertEqual(run(plan),0)
            boolean=copy.deepcopy(plan)
            boolean['resource_changes'][0]['change']['after']['create_vnic_details'][0]['assign_public_ip']=False
            self.assertEqual(run(boolean),0)
            for field,value in [('public',True),('public','true'),('owner','foreign'),
                                ('scope','foreign'),('action',['update']),('subnet',False),
                                ('bucket','ObjectRead'),('extra',None)]:
                candidate=copy.deepcopy(plan);changes=candidate['resource_changes']
                if field=='public': changes[0]['change']['after']['create_vnic_details'][0]['assign_public_ip']=value
                elif field=='owner': changes[0]['change']['after']['freeform_tags']['oci-lab-e1-run']=value
                elif field=='scope': changes[0]['change']['after']['compartment_id']=value
                elif field=='action': changes[0]['change']['actions']=value
                elif field=='subnet': changes[4]['change']['after']['prohibit_public_ip_on_vnic']=value
                elif field=='bucket': changes[-1]['change']['after']['access_type']=value
                else: changes.append(copy.deepcopy(changes[0]))
                with self.subTest(field=field,value=value): self.assertNotEqual(run(candidate),0)

    def test_planned_only_dispatch(self):
        import contextlib
        import io
        from unittest.mock import patch
        import transition_evidence as evidence
        with patch.object(evidence, 'check_planned_journey') as planned:
            evidence.check_journey(Path('/unused'), planned_only=True)
            planned.assert_called_once_with(Path('/unused'))
        with contextlib.redirect_stderr(io.StringIO()), patch.object(sys, 'argv',
                ['checker', 'journey', '/unused', '--crash-only', '--planned-only']):
            with self.assertRaises(SystemExit) as rejected:
                evidence.main()
            self.assertEqual(rejected.exception.code, 2)

    def test_planned_journey_native_proof_and_corruptions(self):
        import contextlib
        import io
        import json
        import tempfile
        from transition_evidence import check_planned_journey
        records = {}
        def native(name, data):
            records[name] = {'data': data}
        records['lab.json'] = dict(primary_id='vm-a', primary_group_id='a', standby_group_id='b',
            primary_subnet_id='sub-a', standby_subnet_id='sub-b', replica_id='r0', volume_group_id='vg0')
        records['lab.tfvars.json'] = {'lab': dict(compartment_id='child', run_id='owned', primary_ad='A', standby_ad='B')}
        for prefix, vm, group, reverse in (('initial','vm-a','vg0',False),
                                          ('outward','vm-b','vg1',True), ('final','vm-final','vg2',False)):
            a, b = copy.deepcopy(self.a), copy.deepcopy(self.b)
            if reverse:
                a['data']['role'], b['data']['role'] = 'STANDBY', 'PRIMARY'
                a, b = b, a
            a['data']['members'] = [{'member-type':'COMPUTE_INSTANCE_MOVABLE','member-id':vm},
                                    {'member-type':'VOLUME_GROUP','member-id':group}]
            records[prefix+'-primary.json'], records[prefix+'-standby.json'] = a, b
        for label, plan_name, group, kind in (
            ('initial-outward-precheck','outward-plan.json','b','SWITCHOVER_PRECHECK'),
            ('outward','outward-plan.json','b','SWITCHOVER'),
            ('final-return-precheck','final-return-plan.json','a','SWITCHOVER_PRECHECK'),
            ('final-return','final-return-plan.json','a','SWITCHOVER'),
            ('final-protection-precheck','final-protection-plan.json','b','SWITCHOVER_PRECHECK'),
            ('final-failover-precheck','final-failover-plan.json','b','FAILOVER_PRECHECK')):
            plan_id = plan_name
            native(plan_name, {'id':plan_id,'dr-protection-group-id':group,'lifecycle-state':'ACTIVE',
                'compartment-id':'child','freeform-tags':{'oci-lab-e1-run':'owned'},'type':kind.removesuffix('_PRECHECK')})
            native(label+'-submit.json', {'id':label})
            native(label+('-execution.json' if label in ('outward','final-return') else '.json'),
                {'id':label,'plan-id':plan_id,'dr-protection-group-id':group,
                 'plan-execution-type':kind,'lifecycle-state':'SUCCEEDED'})
        for label, vm, marker in (('marker','vm-a','first'),('outward-read','vm-b','first'),
                                  ('final-write','vm-b','newest'),('final-return-read','vm-final','newest')):
            native(label+'-command.json', {'id':label,'target':{'instance-id':vm}})
            native(label+'-execution.json', {'instance-id':vm,'instance-agent-command-id':label,
                'lifecycle-state':'SUCCEEDED','content':{'exit-code':0,'output-type':'TEXT','text':marker}})
        for label, vm, ad, subnet in (('outward','vm-b','B','sub-b'),('final-return','vm-final','A','sub-a')):
            native(label+'-instance.json', {'id':vm,'compartment-id':'child','availability-domain':ad,
                'lifecycle-state':'RUNNING','source-details':{'source-type':'bootVolume','boot-volume-id':'boot-'+vm}})
            native(label+'-vnics.json', [{'is-primary':True,'subnet-id':subnet,'public-ip':None}])
        for replica, volume, group, ad, boot in (
            ('replica.json',None,'vg0','B','unused'),
            ('final-reverse-replica.json','final-reverse-volume.json','vg1','A','boot-vm-b'),
            ('final-protection-replica.json','final-protection-group.json','vg2','B','boot-vm-final')):
            rid = {'vg0':'r0','vg1':'r1','vg2':'r2'}[group]
            native(replica, {'id':rid,'volume-group-id':group,'availability-domain':ad,
                'lifecycle-state':'AVAILABLE','time-last-synced':'2026-12-06T20:03:00Z'})
            if volume:
                native(volume, {'id':group,'compartment-id':'child','volume-ids':[boot],
                    'volume-group-replicas':[{'availability-domain':ad,'volume-group-replica-id':rid}]})
        for name in ('before.json','final.json'): records[name] = []
        records['final-state.json'] = {}
        for name in ('zone-before.json','zone-after.json'):
            native(name, dict(id='zone', **{'compartment-id':'parent','security-zone-recipe-id':'recipe',
                'security-zone-target-id':'target','lifecycle-state':'ACTIVE'}))
        native('fsdr-archive/log-objects.json', [{'name':'native-log','size':3}])
        plain = {name:b'first' for name in ('before-final-marker-expected','marker-written','outward-marker')}
        plain.update({name:b'newest' for name in ('final-write-output','final-return-marker','marker-expected')})
        plain.update({name:b'2026-12-06T20:02:00Z' for name in ('marker-completed-at','final-write-completed-at')})
        plain.update({name:b'2026-12-06T20:04:00Z' for name in ('live-started-at','planned-outward-started-at',
            'planned-outward-verified-at','planned-return-started-at','planned-return-guest-verified-at',
            'planned-return-verified-at','cleanup-verified-at')})
        plain['fsdr-archive/log-0'] = b'log'
        with tempfile.TemporaryDirectory() as temporary, contextlib.redirect_stdout(io.StringIO()):
            directory = Path(temporary)
            def write(candidate):
                for name, value in candidate.items():
                    p=directory/name; p.parent.mkdir(parents=True,exist_ok=True); p.write_text(json.dumps(value))
                for name, value in plain.items(): (directory/name).write_bytes(value)
            write(records)
            check_planned_journey(directory)
            changes = [
                ('outward-execution.json', lambda d:d['data'].update({'plan-id':'foreign'})),
                ('marker-execution.json', lambda d:d['data']['content'].update(text='wrong')),
                ('outward-vnics.json', lambda d:d['data'][0].update({'public-ip':'public'})),
                ('final-return-instance.json', lambda d:d['data']['source-details'].update({'boot-volume-id':'foreign'})),
                ('final-reverse-replica.json', lambda d:d['data'].update({'time-last-synced':'2026-12-06T20:02:00Z'})),
                ('final.json', lambda d:d.append('residual')),
                ('final-state.json', lambda d:d.update(values={'root_module':{'resources':[{'mode':'managed'}]}})),
                ('fsdr-archive/log-objects.json', lambda d:d['data'][0].update(size=4)),
            ]
            for name, corrupt in changes:
                with self.subTest(corruption=name):
                    candidate=copy.deepcopy(records); corrupt(candidate[name]); write(candidate)
                    with self.assertRaises((ValueError,KeyError,TypeError)):
                        check_planned_journey(directory)

    def test_execution_success(self):
        check_execution(self.execution, self.expected)

    def test_execution_rejects_mismatch_and_nonterminal_states(self):
        for key in self.expected:
            with self.subTest(key=key):
                invalid = copy.deepcopy(self.execution)
                invalid['data'][key] = 'foreign'
                with self.assertRaises(ValueError):
                    check_execution(invalid, self.expected)
                del invalid['data'][key]
                with self.assertRaises(KeyError):
                    check_execution(invalid, self.expected)
        for state in ('FAILED', 'WAITING', 'IN_PROGRESS', 'CANCELED'):
            with self.assertRaises(ValueError):
                check_execution({'data': self.expected | {'lifecycle-state': state}}, self.expected)


if __name__ == '__main__':
    unittest.main()
