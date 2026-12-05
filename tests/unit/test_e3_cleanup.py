"""Synthetic teardown-plan identity checks; no native operations."""
import copy
from pathlib import Path
import sys
import unittest
from unittest.mock import patch
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'integration'))
import e3_guard
class CleanupTests(unittest.TestCase):
    def setUp(self):
        self.expected={'lab':{'compartment_id':'child','run_id':'run'},'enable_recovery':True,'enable_volume_replication':True}
        self.state={a:'id-'+str(i) for i,a in enumerate(sorted(e3_guard.RECOVERY))}
        self.plan={'variables':{k:{'value':v} for k,v in self.expected.items()},'resource_changes':[]}
        for a in e3_guard.RECOVERY:
            before={'id':self.state[a],'compartment_id':'child','freeform_tags':{'oci-lab-e1-run':'run'},'dr_protection_group_id':self.state[e3_guard.STANDBY]}
            self.plan['resource_changes'].append({'address':a,'mode':'managed','change':{'actions':['delete'],'before':before}})
    def test_exact_owned_destroy_delegates_base_resources(self):
        with patch('e3_guard.e2_guard.check_plan') as check:
            e3_guard.check_cleanup_plan(self.plan,self.expected,'destroy',self.state)
            self.assertEqual(check.call_args.args[0]['resource_changes'],[])
            self.assertFalse(check.call_args.args[0]['variables']['enable_recovery']['value'])
    def test_rejects_foreign_identity_tag_scope_action_or_plan_group(self):
        for field,value in [('id','foreign'),('compartment_id','parent'),('freeform_tags',{}),('dr_protection_group_id','foreign')]:
            plan=copy.deepcopy(self.plan)
            a=e3_guard.PLAN if field=='dr_protection_group_id' else e3_guard.PRIMARY
            next(r for r in plan['resource_changes'] if r['address']==a)['change']['before'][field]=value
            with self.subTest(field=field),self.assertRaises(ValueError):
                e3_guard.check_cleanup_plan(plan,self.expected,'destroy',self.state)
        plan=copy.deepcopy(self.plan);plan['resource_changes'][0]['change']['actions']=['delete','create']
        with self.assertRaises(ValueError): e3_guard.check_cleanup_plan(plan,self.expected,'destroy',self.state)
    def test_disable_replication_cannot_mutate_fsdr(self):
        with self.assertRaises(ValueError): e3_guard.check_cleanup_plan(self.plan,self.expected,'disable-replication',self.state)
if __name__=='__main__': unittest.main()
