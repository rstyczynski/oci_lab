"""E.2 saved-plan boundary checks using synthetic Terraform data."""
import copy
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'integration'))
import e2_guard


class StoragePlanTests(unittest.TestCase):
    def setUp(self):
        self.lab = {'compartment_id': 'child', 'run_id': 'run',
                    'primary_ad': 'AD-1', 'standby_ad': 'AD-2'}
        self.expected = {'lab': self.lab, 'enable_volume_replication': True,
                         'enable_recovery': False}
        self.value = {'compartment_id': 'child', 'availability_domain': 'AD-1',
                      'freeform_tags': {'oci-lab-e1-run': 'run'},
                      'source_details': [{'type': 'volumeIds'}],
                      'volume_group_replicas': [{'availability_domain': 'AD-2'}]}
        self.config = {'address': 'oci_core_volume_group.boot', 'provider_config_key': 'oci',
                       'expressions': {'source_details': [{'volume_ids': {
                           'references': ['oci_core_instance.primary.boot_volume_id',
                                          'oci_core_instance.primary']}}]}}
        self.plan = {'variables': {key: {'value': value} for key, value in self.expected.items()},
                     'resource_changes': [{'address': 'oci_core_volume_group.boot[0]',
                                           'mode': 'managed',
                                           'change': {'actions': ['create'], 'after': self.value}}],
                     'configuration': {'root_module': {'resources': [self.config]}}}

    def test_storage_addition_delegates_unchanged_boundary(self):
        with patch('e2_guard.e1_guard.check_plan') as check:
            e2_guard.check_plan(self.plan, self.expected, 'create', None)
            delegated = check.call_args.args[0]
            self.assertEqual(delegated['resource_changes'], [])
            self.assertFalse(delegated['variables']['enable_volume_replication']['value'])

    def test_rejects_foreign_storage_scope_source_and_actions(self):
        for field, value in [('compartment_id', 'parent'), ('availability_domain', 'AD-3'),
                             ('freeform_tags', {}),
                             ('volume_group_replicas', [{'availability_domain': 'AD-1'}])]:
            plan = copy.deepcopy(self.plan)
            plan['resource_changes'][0]['change']['after'][field] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                e2_guard.check_plan(plan, self.expected, 'create', None)
        for mutate in ('action', 'source', 'fsdr'):
            plan = copy.deepcopy(self.plan)
            if mutate == 'action':
                plan['resource_changes'][0]['change']['actions'] = ['delete', 'create']
            elif mutate == 'source':
                plan['configuration']['root_module']['resources'][0]['expressions'][
                    'source_details'][0]['volume_ids']['references'] = ['var.unrelated']
            else:
                plan['resource_changes'].append({'mode': 'managed', 'address': 'oci_disaster_recovery_dr_plan.failover[0]'})
            with self.subTest(mutate=mutate), self.assertRaises(ValueError):
                e2_guard.check_plan(plan, self.expected, 'create', None)

    def test_destroy_requires_exact_state_and_tag(self):
        plan = copy.deepcopy(self.plan)
        change = plan['resource_changes'][0]['change']
        change.update(actions=['delete'], before={**self.value, 'id': 'group'})
        state = {'oci_core_volume_group.boot[0]': 'group'}
        with patch('e2_guard.e1_guard.check_plan'):
            e2_guard.check_plan(plan, self.expected, 'destroy', state)
        with self.assertRaises(ValueError):
            e2_guard.check_plan(plan, self.expected, 'destroy', {**state, 'oci_core_volume_group.boot[0]': 'other'})

    def test_replication_disable_is_scoped_in_place_update(self):
        plan = copy.deepcopy(self.plan)
        plan['variables']['disable_volume_group_replication'] = {'value': True}
        before = {**copy.deepcopy(self.value), 'id': 'group', 'volume_ids': ['boot'],
                  'preserve_volume_replica': False, 'volume_group_replicas_deletion': False}
        after = {**copy.deepcopy(before), 'volume_group_replicas': [],
                 'volume_group_replicas_deletion': True}
        plan['resource_changes'][0]['change'] = {'actions': ['update'], 'before': before, 'after': after}
        state = {'oci_core_volume_group.boot[0]': 'group'}
        expected = {**self.expected, 'disable_volume_group_replication': True}
        with patch('e2_guard.e1_guard.check_plan'):
            e2_guard.check_plan(plan, expected, 'disable-replication', state)
        for mutate in ('identity', 'member', 'tag', 'compartment', 'action', 'foreign_update', 'preserve'):
            bad = copy.deepcopy(plan); change = bad['resource_changes'][0]['change']
            if mutate == 'identity': change['before']['id'] = 'foreign'
            elif mutate == 'member': change['after']['volume_ids'] = ['foreign']
            elif mutate == 'tag': change['after']['freeform_tags'] = {}
            elif mutate == 'compartment': change['after']['compartment_id'] = 'parent'
            elif mutate == 'action': change['actions'] = ['delete', 'create']
            elif mutate == 'preserve': change['after']['preserve_volume_replica'] = True
            else: bad['resource_changes'].append({'mode': 'managed', 'address': 'oci_core_instance.primary',
                                                   'change': {'actions': ['update']}})
            with self.subTest(mutate=mutate), self.assertRaises(ValueError):
                e2_guard.check_plan(bad, expected, 'disable-replication', state)


if __name__ == '__main__':
    unittest.main()
