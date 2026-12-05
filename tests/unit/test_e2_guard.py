"""Synthetic native-API evidence checks; no OCI calls."""
import copy
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "integration"))
import e2_guard


class EvidenceTests(unittest.TestCase):
    def test_strict_subsecond_freshness_and_replica_identity(self):
        replica = {"id": "replica", "volume-group-id": "source",
                   "availability-domain": "AD-2", "lifecycle-state": "AVAILABLE",
                   "time-last-synced": "2026-12-05T12:00:00.500Z"}
        def ready(value, marker="2026-12-05T12:00:00.400Z"):
            return e2_guard.replica_ready(value, "replica", "source", "AD-2", marker)
        self.assertTrue(ready(replica))
        self.assertFalse(ready(replica, "2026-12-05T12:00:00.500Z"))
        self.assertFalse(ready(replica, "2026-12-05T12:00:00.600Z"))
        for field, value in (("id", "foreign"), ("volume-group-id", "foreign"),
                             ("availability-domain", "AD-1"),
                             ("lifecycle-state", "PROVISIONING"),
                             ("time-last-synced", None),
                             ("time-last-synced", "2026-12-05T12:00:01")):
            self.assertFalse(ready({**replica, field: value}), field)

    def test_activation_lineage_and_unique_boot_member(self):
        group = {"id": "activated", "compartment-id": "child",
                 "availability-domain": "AD-2", "lifecycle-state": "AVAILABLE",
                 "source-details": {"type": "volumeGroupReplicaId",
                                    "volume-group-replica-id": "replica"},
                 "volume-ids": ["boot"]}
        boot = {"id": "boot", "compartment-id": "child",
                "availability-domain": "AD-2", "lifecycle-state": "AVAILABLE",
                "volume-group-id": "activated"}
        def identify(value, members):
            return e2_guard.activated_boot(value, members, "replica", "child", "AD-2")
        self.assertEqual(identify(group, [boot]), "boot")
        for field, value in (("compartment-id", "other"),
                             ("availability-domain", "AD-1"),
                             ("lifecycle-state", "FAULTY"),
                             ("source-details", {"type": "volumeGroupId"}),
                             ("volume-ids", ["boot", "unexpected"])):
            with self.subTest(field=field), self.assertRaises(ValueError):
                identify({**group, field: value}, [boot])
        for members in ([], [boot, copy.deepcopy(boot)],
                        [{**boot, "volume-group-id": "foreign"}],
                        [{**boot, "id": "foreign"}],
                        [{**boot, "compartment-id": "foreign"}]):
            with self.assertRaises(ValueError):
                identify(group, members)


if __name__ == "__main__":
    unittest.main()
