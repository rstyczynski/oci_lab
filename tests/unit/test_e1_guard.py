import copy
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "integration"))
import e1_guard


class ReplicaTests(unittest.TestCase):
    def test_requires_available_replica_in_expected_ad_synced_after_marker(self):
        replica = {
            "lifecycle-state": "AVAILABLE",
            "volume-group-id": "source",
            "availability-domain": "standby-ad",
            "time-last-synced": "2026-12-04T12:00:01.000Z",
        }
        marker_time = 1796385600
        self.assertTrue(e1_guard.replica_ready(replica, "source", "standby-ad", marker_time))
        self.assertFalse(e1_guard.replica_ready(replica, "source", "standby-ad", marker_time + 1))
        self.assertFalse(e1_guard.replica_ready(replica, "other-source", "standby-ad", marker_time))
        self.assertFalse(e1_guard.replica_ready(replica, "source", "other-ad", marker_time))


class GuestIdentityTests(unittest.TestCase):
    def test_recovery_requires_unique_standby_inventory_and_membership(self):
        child, ad = "child", "AD-2"
        guest = {"id": "recovered", "compartment-id": child, "availability-domain": ad,
                 "lifecycle-state": "RUNNING"}
        group = {"members": [{"member-id": "recovered", "member-type": "COMPUTE_INSTANCE_MOVABLE"}]}
        self.assertEqual(e1_guard.recovered_id([guest], group, set(), child, ad), "recovered")
        for baseline, compartment, standby in (({"recovered"}, child, ad), (set(), "elsewhere", ad),
                                                (set(), child, "AD-3")):
            with self.assertRaisesRegex(ValueError, "one VM"):
                e1_guard.recovered_id([guest], group, baseline, compartment, standby)
        clone = {**guest, "id": "unexpected"}
        group["members"].append({"member-id": "unexpected", "member-type": "COMPUTE_INSTANCE_MOVABLE"})
        with self.assertRaisesRegex(ValueError, "one VM"):
            e1_guard.recovered_id([guest, clone], group, set(), child, ad)


class DestroyPlanTests(unittest.TestCase):
    def setUp(self):
        self.address = "oci_core_instance.primary"
        self.lab = {"compartment_id": "child", "run_id": "run-one"}
        self.variables = {"lab": self.lab, "oci_profile": "test-profile", "public_workload": False,
                          "enable_recovery": False, "create_security_zone": False}
        self.state = {self.address: "primary-id"}
        self.plan = {
            "resource_changes": [{
                "address": self.address, "mode": "managed", "change": {
                    "actions": ["delete"],
                    "before": {"id": "primary-id", "compartment_id": "child",
                               "freeform_tags": {"oci-lab-e1-run": "run-one"}},
                },
            }],
            "variables": {key: {"value": value} for key, value in self.variables.items()},
            "configuration": {
                "provider_config": {
                    key: {"expressions": {
                        "region": {"references": ["var.lab." + region]},
                        "auth": {"constant_value": "APIKey"},
                        "config_file_profile": {"references": ["var.oci_profile"]},
                    }}
                    for key, region in (("oci", "region"), ("oci.cloud_guard", "reporting_region"))
                },
                "root_module": {"resources": [{"address": self.address, "provider_config_key": "oci"}]},
            },
        }

    def check(self, plan):
        e1_guard.check_plan(plan, self.variables, "destroy", self.state)

    def test_valid_cleanup(self):
        self.check(self.plan)

    def test_rejects_mismatched_target_scope_and_action(self):
        for field, value, message in (
            ("id", "unrelated", "unverified state identity"),
            ("compartment_id", "parent", "wrong destroy compartment"),
            ("freeform_tags", {}, "missing run tag"),
        ):
            with self.subTest(field=field):
                plan = copy.deepcopy(self.plan)
                plan["resource_changes"][0]["change"]["before"][field] = value
                with self.assertRaisesRegex(ValueError, message):
                    self.check(plan)
        plan = copy.deepcopy(self.plan)
        plan["resource_changes"][0]["change"]["actions"] = ["delete", "create"]
        with self.assertRaisesRegex(ValueError, "unexpected destroy action"):
            self.check(plan)
        plan = copy.deepcopy(self.plan)
        plan["configuration"]["provider_config"]["oci"]["expressions"]["region"]["references"] = ["var.lab.other_region"]
        with self.assertRaisesRegex(ValueError, "unexpected provider region"):
            self.check(plan)


if __name__ == "__main__":
    unittest.main()
