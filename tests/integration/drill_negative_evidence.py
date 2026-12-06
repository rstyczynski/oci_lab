"""Reject six corruptions of private copies of actual accepted drill proofs."""
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile
from drill_evidence import check

source=Path(sys.argv[1] if len(sys.argv)>1 else os.environ['E7_NATIVE_EVIDENCE']).resolve(strict=True)
lab=json.loads((source/'lab.json').read_text());primary=lab['primary_id']
with tempfile.TemporaryDirectory(prefix='oci-drill-negative-') as temporary:
    target=Path(temporary)/'evidence'
    shutil.copytree(source,target,ignore=shutil.ignore_patterns('tf-data','*.tfplan','*.tfstate','*.sh','*.log'))
    body=target/('during-drill-'+primary+'-proof/accepted-body.json');metadata=target/('during-drill-'+primary+'-proof/accepted-object.json')
    cases=[('wrong_identity',body,'instance_id','different'),('wrong_run',body,'run_id','different'),('wrong_ad',body,'availability_domain','different'),('wrong_bytes',body,'marker_base64','d3Jvbmc='),('stale_guest_observation',body,'observed_at','2000-01-01T00:00:00Z'),('stale_bucket_object',metadata,'time-created','2000-01-01T00:00:00Z')]
    results=[]
    for name,file,key,value in cases:
        original=file.read_bytes();data=json.loads(original);data[key]=value;file.write_text(json.dumps(data))
        try:
            try:check(target)
            except ValueError:results.append({'case':name,'result':'REJECTED'})
            else:raise AssertionError('Corruption accepted: '+name)
        finally:file.write_bytes(original)
    print(json.dumps({'actual_evidence_corruptions':results,'count':len(results),'original_evidence_modified':False},indent=2))
