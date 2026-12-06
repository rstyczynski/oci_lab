"""Calculate E.7 measurements from retained native UTC receipts."""
from datetime import datetime
import json
from pathlib import Path
import sys

def instant(x):return datetime.fromisoformat(x.replace('Z','+00:00'))
def seconds(a,b):return round((instant(b)-instant(a)).total_seconds(),6)

def calculate(directory):
    p=Path(directory);read=lambda n:json.loads((p/n).read_text());stamp=lambda n:(p/n).read_text().strip()
    result={'units':'seconds','local_checkpoint_precision':'one second except accepted proof verified-at, which retains Python UTC precision','scope':'one fresh E.7 lab, resumed after an observation parser repair','cause_of_native_gaps':'not established by receipts'}
    for key,label,submitted in [('start','start-drill','drill-started-at'),('stop','stop-drill','drill-stop-started-at')]:
        x=read(label+'-execution.json')['data'];start=x['time-started'];end=x['time-ended'];previous=start;groups=[]
        for g in x['group-executions']:
            if not g['time-started'] or not g['time-ended']:continue
            groups.append({'name':g['display-name'],'status':g['status'],'started_at':g['time-started'],'ended_at':g['time-ended'],'service_reported_seconds':g['execution-duration-in-sec'],'timestamp_seconds':seconds(g['time-started'],g['time-ended']),'gap_from_previous_end_seconds':seconds(previous,g['time-started'])})
            previous=g['time-ended']
        result[key]={'submitted_local_at':stamp(submitted),'native_created_at':x['time-created'],'native_started_at':start,'native_ended_at':end,'service_reported_seconds':x['execution-duration-in-sec'],'timestamp_seconds':seconds(start,end),'local_submission_to_native_start_seconds':seconds(stamp(submitted),start),'native_creation_to_start_seconds':seconds(x['time-created'],start),'groups':groups,'gap_after_last_group_seconds':seconds(previous,end),'sum_inter_group_and_edge_gaps_seconds':round(sum(g['gap_from_previous_end_seconds'] for g in groups)+seconds(previous,end),6)}
    start=result['start']['native_started_at'];submitted=result['start']['submitted_local_at'];lab=read('lab.json');primary=lab['primary_id'];drill=read('stopped-drill-instance.json')['data']['id'];proofs={}
    concurrent=read('primary-concurrent-proof/accepted-object.json')
    result['primary_concurrent_proof']={'object_created_at':concurrent['time-created'],'verifier_accepted_at':stamp('primary-concurrent-proof/verified-at'),'meaning':'Fresh exact source proof published after the drill guest exact-data comparison, while drill remained active'}
    for label,vm in [('primary',primary),('drill',drill)]:
        d='during-drill-'+vm+'-proof/';body=read(d+'accepted-body.json');meta=read(d+'accepted-object.json');verified=stamp(d+'verified-at')
        proofs[label]={'guest_observed_at':body['observed_at'],'object_created_at':meta['time-created'],'verifier_accepted_at':verified,'native_start_to_object_seconds':seconds(start,meta['time-created']),'native_start_to_verifier_seconds':seconds(start,verified),'guest_observation_to_object_seconds':seconds(body['observed_at'],meta['time-created']),'object_to_verifier_seconds':seconds(meta['time-created'],verified)}
    both=max(v['verifier_accepted_at'] for v in proofs.values());result['proofs']=proofs;result['both_exact_at']=both;result['native_start_to_both_exact_seconds']=seconds(start,both);result['local_submission_to_both_exact_seconds']=seconds(submitted,both);result['stage_comparison_checkpoint_at']=stamp('drill-guests-verified-at')
    launch=[g for g in result['start']['groups'] if 'launch' in g['name'].lower() and ('compute' in g['name'].lower() or 'instance' in g['name'].lower())]
    result['launch_groups']=launch
    if launch:
        last=launch[-1];result['native_start_to_launch_completion_seconds']=seconds(start,last['ended_at']);index=result['start']['groups'].index(last);result['sum_gaps_through_launch_seconds']=round(sum(g['gap_from_previous_end_seconds'] for g in result['start']['groups'][:index+1]),6)
    for label,name in [('temporary_resource_removal','drill-resources-removed-at'),('normal_protection_readiness','drill-verified-at')]:result[label]={'observed_at':stamp(name),'native_stop_start_to_observation_seconds':seconds(result['stop']['native_started_at'],stamp(name))}
    result['final_teardown_verified_at']=stamp('cleanup-verified-at');result['whole_journey_seconds']=seconds(stamp('live-started-at'),stamp('cleanup-verified-at'))
    result['final_teardown_after_readiness_seconds']=seconds(stamp('drill-verified-at'),stamp('cleanup-verified-at'))
    return result

if __name__=='__main__':print(json.dumps(calculate(sys.argv[1]),indent=2))
