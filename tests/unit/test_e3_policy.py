"""Pure effective-recipe validation, including the observed live mismatch."""
from pathlib import Path
import sys
import unittest
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'integration'))
import e3_policy
class PolicyTests(unittest.TestCase):
    def setUp(self):
        self.required={name:name for name in ('deny_db_instance_public_access','deny_public_exposure_of_security_zone_instances','deny_public_load_balancer','deny_public_subnets')}
    def test_active_recipe_covers_public_network_denial(self):
        e3_policy.check({'lifecycle-state':'ACTIVE','security-policies':['deny_public_subnets']},self.required)
    def test_rejects_observed_weak_ssl_only_recipe_and_partial_inactive_missing(self):
        for recipe,required in [({'lifecycle-state':'ACTIVE','security-policies':['weak_ssl']},self.required),({'lifecycle-state':'ACTIVE','security-policies':['deny_public_load_balancer']},self.required),({'lifecycle-state':'INACTIVE','security-policies':list(self.required.values())},self.required),({'lifecycle-state':'ACTIVE','security-policies':list(self.required.values())},{})]:
            with self.subTest(recipe=recipe),self.assertRaises(ValueError): e3_policy.check(recipe,required)
if __name__=='__main__': unittest.main()
