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
