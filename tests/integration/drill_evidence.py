"""Read-only qualification of E.7 native receipts, never a cloud runner."""
import base64
import importlib.util
import json
from pathlib import Path
import sys
from transition_evidence import check_pair,check_execution,require
from e2_guard import replica_ready
spec=importlib.util.spec_from_file_location('marker',Path(__file__).parents[2]/'infra/lab/marker_publisher.py')
marker=importlib.util.module_from_spec(spec);spec.loader.exec_module(marker)

def check(directory):
    p=Path(directory).resolve(strict=True)
    read=lambda n:json.loads((p/n).read_text())
    stamp=lambda n:(p/n).read_text().strip()
    lab=read('lab.json');settings=read('lab.tfvars.json')['lab'];a=lab['primary_group_id'];b=lab['standby_group_id'];run=settings['run_id'];child=settings['compartment_id']
    scope={'primary':a,'standby':b,'run':run,'compartment':child}
    bucket=read('bucket-verification.json')['data']
    require(bucket['name']==lab['bucket_name'] and bucket['compartment-id']==child and bucket['public-access-type']=='NoPublicAccess','Proof bucket is not the expected private bucket')
    for first,second,drill in [('initial-primary.json','initial-standby.json',False),('drill-primary.json','drill-standby.json',True),('stopped-drill-primary.json','stopped-drill-standby.json',False)]:check_pair(read(first),read(second),scope,drill)
    for label,plan_file,kind in [('initial-outward-precheck','outward-plan.json','SWITCHOVER_PRECHECK'),('start-drill-precheck','start-drill-plan.json','START_DRILL_PRECHECK'),('start-drill','start-drill-plan.json','START_DRILL'),('stop-drill-precheck','stop-drill-plan.json','STOP_DRILL_PRECHECK'),('stop-drill','stop-drill-plan.json','STOP_DRILL'),('postdrill-precheck','outward-plan.json','SWITCHOVER_PRECHECK')]:
        plan=read(plan_file)['data']
        require(plan['dr-protection-group-id']==b and plan['compartment-id']==child and plan['freeform-tags']['oci-lab-e1-run']==run and plan['type']==kind.removesuffix('_PRECHECK') and plan['lifecycle-state']=='ACTIVE','Plan identity/type/readiness differs')
        execution=read(label+('-execution.json' if label in ('start-drill','stop-drill') else '.json'))
        check_execution(execution,{'id':read(label+'-submit.json')['data']['id'],'plan-id':plan['id'],'dr-protection-group-id':b,'plan-execution-type':kind})
    original=lab['primary_id'];drill=read('stopped-drill-instance.json')['data']['id'];require(original!=drill and drill not in read('drill-baseline.json'),'Drill guest not isolated')
    for group_file in ['initial-primary.json','stopped-drill-primary.json']:
        members=read(group_file)['data']['members']
        require([m['member-id'] for m in members if m['member-type']=='COMPUTE_INSTANCE_MOVABLE']==[original] and [m['member-id'] for m in members if m['member-type']=='VOLUME_GROUP']==[lab['volume_group_id']],'Original protected membership differs')
    expected=(p/'marker-expected').read_bytes();require(expected==(run+'-e7-marker').encode(),'Unexpected source marker')
    require((p/'marker-written').read_bytes()==expected,'Seed differs')
    native_start=read('start-drill-execution.json')['data']['time-started']
    for directory,vm,ad,after in [('source-proof',original,settings['primary_ad'],stamp('live-started-at')),('primary-concurrent-proof',original,settings['primary_ad'],stamp('during-drill-'+drill+'-proof/verified-at')),*[('during-drill-'+vm+'-proof',vm,ad,native_start) for vm,ad in [(original,settings['primary_ad']),(drill,settings['standby_ad'])]]]:
        meta=read(directory+'/accepted-object.json');body=read(directory+'/accepted-body.json')
        require(meta['name'].startswith('proofs/'+run+'/'+vm+'/'),'Proof object prefix differs')
        marker.validate_report(body,run,vm,ad,expected,after,meta['time-created'])
        require(marker.instant(meta['time-created'])<=marker.instant(stamp(directory+'/verified-at'))<marker.instant(read('stop-drill-execution.json')['data']['time-started']),'Proof was not accepted during the live drill')
        archived=read('proof-archive/objects.json')['data'];archived=archived if isinstance(archived,list) else archived['objects']
        matches=[i for i,item in enumerate(archived) if item['name']==meta['name'] and item['size']==meta['size']]
        require(len(matches)==1 and read('proof-archive/proof-'+str(matches[0]))==body,'Accepted proof does not match archived original bytes')
        require(marker.instant(stamp(directory+'/verified-at'))>=marker.instant(meta['time-created']),'Verification precedes creation')
    require(replica_ready(read('replica.json')['data'],lab['replica_id'],lab['volume_group_id'],settings['standby_ad'],stamp('marker-completed-at')),'Seed replica not fresh')
    for vm,ad in [(original,settings['primary_ad']),(drill,settings['standby_ad'])]:
        instances=read('inventory-drill-running/instances.json')['data']
        require(any(i['id']==vm and i['compartment-id']==child and i['availability-domain']==ad and i['lifecycle-state']=='RUNNING' for i in instances),'Guest was not running in expected scope during drill')
    source_vnics=read('source-vnics.json')['data']
    require(len(source_vnics)==1 and source_vnics[0]['is-primary'] and source_vnics[0]['subnet-id']==lab['primary_subnet_id'] and source_vnics[0]['public-ip'] is None and not source_vnics[0].get('ipv6-addresses'),'Source guest not private')
    vnics=read('drill-vnics.json')['data']
    require(len(vnics)==1 and vnics[0]['is-primary'] and vnics[0]['subnet-id']==lab['standby_subnet_id'] and vnics[0]['public-ip'] is None and not vnics[0].get('ipv6-addresses'),'Drill guest not private')
    project=lambda values:[i for i in values if not i.startswith(('ocid1.drplan.','ocid1.drplanexecution.'))]
    for short,full in [('drill-baseline.json','drill-baseline-full.json'),('post-drill-final.json','post-drill-final-full.json')]:require(read(short)==project(read(full)),'Inventory projection differs')
    require(read('drill-baseline.json')==read('post-drill-final.json'),'Stop Drill resource baseline differs')
    require(read('stopped-drill-instance.json')['data']['lifecycle-state']=='TERMINATED','Temporary guest remains')
    require(replica_ready(read('postdrill-replica.json')['data'],lab['replica_id'],lab['volume_group_id'],settings['standby_ad'],stamp('marker-completed-at')),'Protection replica differs or lacks the protected marker')
    require(read('before.json')==read('final.json')==[],'Original empty baseline not restored')
    require(not [r for r in read('final-state.json').get('values',{}).get('root_module',{}).get('resources',[]) if r['mode']=='managed'],'Managed state remains')
    require(read('zone-before-summary.json')==read('zone-after-summary.json'),'Inherited zone changed')
    require(not (p.parent/('.e1-'+child)).exists(),'Child lock remains')
    for listing,prefix in [('fsdr-archive/log-objects.json','fsdr-archive/log-'),('proof-archive/objects.json','proof-archive/proof-')]:
        objects=read(listing)['data'];objects=objects if isinstance(objects,list) else objects['objects'];require(objects,'Archive empty')
        for index,obj in enumerate(objects):require((p/(prefix+str(index))).stat().st_size==obj['size'],'Archive byte count differs')
    require(marker.instant(stamp('cleanup-verified-at'))>marker.instant(stamp('drill-verified-at'))>marker.instant(stamp('drill-resources-removed-at'))>marker.instant(stamp('drill-guests-verified-at')),'Checkpoint order differs')
    print('PASS: fresh exact private primary/drill proofs, native Start/Stop Drill, restored protection, archives and exact teardown')

if __name__=='__main__':check(sys.argv[1])
