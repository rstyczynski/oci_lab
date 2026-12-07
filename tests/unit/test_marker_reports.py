import base64
import importlib.util
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

spec=importlib.util.spec_from_file_location('marker',Path(__file__).parents[2]/'infra/lab/marker_publisher.py')
marker=importlib.util.module_from_spec(spec)
spec.loader.exec_module(marker)

class Reports(unittest.TestCase):
    def test_seed_only_original_ad(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'marker'
            with self.assertRaises(FileNotFoundError): marker.local_marker(p,'standby','primary',b'exact')
            self.assertEqual(marker.local_marker(p,'primary','primary',b'exact'),b'exact')
            self.assertEqual(marker.local_marker(p,'standby','primary',b'wrong'),b'exact')
    def test_report_boundaries(self):
        body={'run_id':'run','instance_id':'vm','availability_domain':'ad','marker_base64':base64.b64encode(b'exact').decode(),'observed_at':'2026-12-06T10:00:01Z'}
        args=('run','vm','ad',b'exact','2026-12-06T10:00:00Z','2026-12-06T10:00:02Z')
        marker.validate_report(body,*args)
        for field,value in [('run_id','other'),('instance_id','other'),('availability_domain','other'),('marker_base64',base64.b64encode(b'wrong').decode()),('observed_at','2026-12-06T09:00:00Z')]:
            with self.subTest(field=field),self.assertRaises(ValueError): marker.validate_report(dict(body,**{field:value}),*args)
        with self.assertRaises(ValueError): marker.validate_report(body,*args[:-1],'2026-12-06T09:59:59Z')

class Checkpoints(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.p = Path(self.tmp.name)
        self.repo = Path(__file__).parents[2]
        spec = importlib.util.spec_from_file_location('checkpoint', self.repo/'infra/lab/marker_checkpoint.py')
        self.checkpoint = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(self.checkpoint)
        (self.p/'source-proof').mkdir()
        (self.p/'live-started-at').write_text('2026-12-07T07:19:00Z\n')
        (self.p/'lab.json').write_text(json.dumps({'primary_id':'vm'}))
        (self.p/'lab.tfvars.json').write_text(json.dumps({'lab':{'run_id':'run','primary_ad':'primary'}}))
        self.expected = marker.local_marker(self.p/'local-marker','primary','primary',b'run-e7-marker')
        self.mtime = (self.p/'local-marker').stat().st_mtime_ns
        (self.p/'marker-expected').write_bytes(self.expected)
        self.report('2026-12-07T07:20:00Z')

    def report(self, created):
        self.body = {'run_id':'run','instance_id':'vm','availability_domain':'primary',
                     'marker_base64':base64.b64encode(self.expected).decode(),
                     'observed_at':created}
        self.meta = {'name':'proofs/run/vm/'+created+'.json','time-created':created,'size':300}
        self.save_report()

    def save_report(self):
        (self.p/'source-proof/accepted-body.json').write_text(json.dumps(self.body))
        (self.p/'source-proof/accepted-object.json').write_text(json.dumps(self.meta))

    def test_single_write_later_reports_and_intermediate_sync(self):
        first = self.checkpoint.retain(self.p)
        snapshot = (self.p/'first-source-proof.json').read_bytes()
        for at in ['2026-12-07T07:22:00Z','2026-12-07T07:23:00Z']:
            self.report(at)
            self.assertEqual(self.checkpoint.retain(self.p), first)
        self.assertEqual(first, '2026-12-07T07:20:00Z')
        sys.path.insert(0,str(self.repo/'tests/integration'))
        from e2_guard import replica_ready
        replica = {'id':'replica','volume-group-id':'group','availability-domain':'standby',
                   'lifecycle-state':'AVAILABLE','time-last-synced':'2026-12-07T07:21:00Z'}
        self.assertTrue(replica_ready(replica,'replica','group','standby',first))
        self.assertFalse(replica_ready(replica,'replica','group','standby','2026-12-07T07:22:00Z'))
        self.assertFalse(replica_ready(dict(replica, **{'time-last-synced':first}),'replica','group','standby',first))
        self.assertEqual((self.p/'first-source-proof.json').read_bytes(),snapshot)
        self.assertEqual((self.p/'local-marker').stat().st_mtime_ns,self.mtime)
        self.assertEqual((self.p/'marker-written').read_bytes(),self.expected)

    def test_resume_and_changed_context_fail_closed(self):
        self.checkpoint.retain(self.p)
        self.report('2026-12-07T07:22:00Z')
        result = subprocess.run([sys.executable,'-B',str(self.repo/'infra/lab/marker_checkpoint.py'),str(self.p)],capture_output=True,text=True)
        self.assertEqual(result.returncode,0,result.stderr)
        self.assertIn('07:20:00Z', result.stdout)
        for name,value in [('live-started-at',b'2026-12-07T07:21:30Z'),('marker-expected',b'wrong'),
                           ('lab.json',b'{"primary_id":"other"}'),
                           ('lab.tfvars.json',b'{"lab":{"run_id":"other","primary_ad":"primary"}}'),
                           ('lab.tfvars.json',b'{"lab":{"run_id":"run","primary_ad":"other"}}')]:
            path = self.p/name; original = path.read_bytes(); path.write_bytes(value)
            with self.subTest(name=name,value=value),self.assertRaises(ValueError):
                self.checkpoint.retain(self.p)
            path.write_bytes(original)

    def test_missing_corrupt_original_or_derived_proof_fails_closed(self):
        self.checkpoint.retain(self.p)
        snapshot = (self.p/'first-source-proof.json').read_bytes()
        (self.p/'first-source-proof.json').unlink()
        self.report('2026-12-07T07:22:00Z')
        with self.assertRaises(ValueError): self.checkpoint.retain(self.p)
        (self.p/'first-source-proof.json').write_bytes(snapshot)
        (self.p/'marker-completed-at').write_text('2026-12-07T07:22:00Z\n')
        with self.assertRaises(ValueError): self.checkpoint.retain(self.p)
        (self.p/'marker-completed-at').write_text('2026-12-07T07:20:00Z\n')
        original = json.loads(snapshot); original['body']['instance_id']='other'
        (self.p/'first-source-proof.json').write_text(json.dumps(original))
        with self.assertRaises(ValueError): self.checkpoint.retain(self.p)

    def test_initial_and_recovered_report_boundaries(self):
        for field,value in [('run_id','other'),('instance_id','other'),('availability_domain','other'),
                            ('marker_base64',base64.b64encode(b'wrong').decode()),
                            ('observed_at','2026-12-07T07:18:00Z')]:
            original = self.body.copy(); self.body[field]=value; self.save_report()
            with self.subTest(field=field),self.assertRaises(ValueError): self.checkpoint.retain(self.p)
            self.assertFalse((self.p/'first-source-proof.json').exists())
            self.body=original; self.save_report()
        self.meta['name']='proofs/other/vm/file.json'; self.save_report()
        with self.assertRaises(ValueError): self.checkpoint.retain(self.p)
        # Source evidence never substitutes for a fresh observation from the drill guest.
        Reports().test_report_boundaries()
        with self.assertRaises(ValueError):
            marker.validate_report(self.body,'run','drill','standby',self.expected,
                                   '2026-12-07T07:21:00Z','2026-12-07T07:22:00Z')

    def test_runner_uses_current_six_stages_without_boundary_reset(self):
        runner = (self.repo/'infra/lab/unattended-drill.sh').read_text()
        self.assertIn('progress/E.7.2/sprint_E.7.2_increment_demo.md',runner)
        self.assertNotIn('> "$demo/live-started-at"',runner)
        walk = (self.repo/'progress/E.7.2/sprint_E.7.2_increment_demo.md').read_text()
        self.assertIn('marker_checkpoint.py "$demo"',walk)
        self.assertIn('first-source-proof.json',walk)
        result = subprocess.run(['bash','infra/lab/unattended-drill.sh','--check'],cwd=self.repo,capture_output=True,text=True)
        self.assertEqual(result.returncode,0,result.stderr)
        self.assertIn('6 native stages',result.stdout)


if __name__=='__main__': unittest.main()
