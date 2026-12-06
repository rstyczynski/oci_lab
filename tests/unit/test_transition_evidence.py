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
