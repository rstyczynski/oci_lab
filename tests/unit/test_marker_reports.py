import base64
import importlib.util
from pathlib import Path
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

if __name__=='__main__': unittest.main()
