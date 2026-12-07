#!/usr/bin/env bash
# Execute the published E.7 native sequence without operator input.
set -euo pipefail
umask 077
runner_repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
cd "$runner_repo"
runner_action=${1:---check}
[[ $# -le 1 && ( $runner_action == --check || $runner_action == --execute ) ]]
runner_session=$(mktemp -d "${TMPDIR:-/tmp}/oci-e7-native.XXXXXXXX")
python3 - "$runner_session" <<'PY'
from pathlib import Path
import hashlib, json, re, subprocess, sys
source=Path('progress/E.7/sprint_E.7_increment_demo.md'); raw=source.read_bytes()
stages=list(re.finditer(r'^## Stage (\d+)\. (.+?)\n(.*?)(?=^## |\Z)',raw.decode(),re.M|re.S))
assert [int(m[1]) for m in stages]==list(range(1,17))
for m in stages:
    code=re.search(r'^```bash\n(.*?)^```$',m[3],re.M|re.S)[1]
    assert not re.search(r'^read ',code,re.M), 'Interactive input in unattended path'
    target=Path(sys.argv[1])/f'block-{int(m[1]):02}.sh';target.write_text(code)
    subprocess.run(['bash','-n',str(target)],check=True)
(Path(sys.argv[1])/'provenance.json').write_text(json.dumps({'source':str(source),'sha256':hashlib.sha256(raw).hexdigest(),'stages':16},indent=2)+'\n')
PY
printf 'Syntax checked all 16 native stages. Protected runner: %s\n' "$runner_session"
[[ $runner_action == --execute ]] || exit 0
: "${OCI_CLI_PROFILE:?Set approved API-key profile}"
: "${OCI_LAB_SERVICE_NAME:?Set regional All Services service name}"
: "${OCI_LAB_FIXTURE:?Set approved protected fixture}"
python3 - "$OCI_LAB_FIXTURE" <<'PY'
from pathlib import Path
import json, os, sys
p=Path(sys.argv[1]).resolve(strict=True);repo=Path.cwd();f=json.loads(p.read_text());e=Path(f['evidence_directory']).resolve(strict=True)
assert repo not in (p,*p.parents,e,*e.parents)
assert p.stat().st_uid==os.getuid() and p.stat().st_mode & 0o077==0
assert e.is_dir() and e.stat().st_uid==os.getuid() and e.stat().st_mode & 0o077==0
assert f['primary_ad']!=f['standby_ad'] and f['e4_estimate_confirmed'] is True
assert f['estimated_run_cost']>0 and f['cost_currency'] in ('EUR','USD')
assert isinstance(f['guest_timeout'],int) and 0<f['guest_timeout']<=14400
PY
runner_checkpoint() {
    # Save only scalars and functions introduced by the native stages.
    # Credentials themselves are never loaded into the process by this runner.
    local name
    {
        if [[ -f "${demo:-}/session-before-apply.sh" ]]; then
            printf 'source %q\n' "$demo/session-before-apply.sh"
        fi
        while IFS= read -r name; do
            case "$name" in BASH*|EUID|PPID|SHELLOPTS|UID|FUNCNAME|GROUPS|DIRSTACK|PIPESTATUS|RANDOM|SECONDS|LINENO|_|runner_*|name) continue ;; esac
            if ! grep -Fxq "$name" "$runner_session/initial-vars"; then declare -p "$name"; fi
        done < <(compgen -v)
        declare -p OCI_CLI_PROFILE OCI_LAB_SERVICE_NAME OCI_LAB_FIXTURE
        declare -f wait_for_bucket_proof oci terraform inventory wait_for_guest wait_for_fsdr wait_for_transition wait_for_pair wait_for_active_plan 2>/dev/null || true
    } > "$runner_session/context-after-$runner_step.sh"
    chmod 600 "$runner_session/context-after-$runner_step.sh"
}
compgen -v > "$runner_session/initial-vars"
printf '%s\n' "$runner_session" > "${TMPDIR:-/tmp}/oci-e7-native.path"
trap 'runner_rc=$?; printf "%s\n" "$runner_rc" > "$runner_session/session.exit"; printf "%s stage=%s exit=%s\n" "$(date -u +%FT%TZ)" "${runner_step:-00}" "$runner_rc" >> "$runner_session/progress.log"' EXIT
for runner_index in {1..16}; do
    printf -v runner_step '%02d' "$runner_index"
    printf '%s stage=%s started\n' "$(date -u +%FT%TZ)" "$runner_step" >> "$runner_session/progress.log"
    printf '%s\n' "$runner_step" > "$runner_session/active-stage"
    source "$runner_session/block-$runner_step.sh" > "$runner_session/block-$runner_step.log" 2>&1
    runner_checkpoint
    if [[ $runner_step == 01 ]]; then
        printf '%s\n' "$demo" > "$runner_session/demo.path"
        date -u +%FT%TZ > "$demo/live-started-at"
    fi
    printf '%s stage=%s passed\n' "$(date -u +%FT%TZ)" "$runner_step" >> "$runner_session/progress.log"
done
printf 'Native journey and exact teardown completed.\n'
