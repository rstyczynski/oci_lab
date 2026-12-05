#!/usr/bin/env bash
set -euo pipefail
repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
source "$repo/tests/integration/run-e3.sh"
run_dir=$(mktemp -d "${TMPDIR:-/tmp}/oci-lab-e3-flow.XXXXXXXX")
trap 'rm -rf -- "$run_dir"' EXIT
# Exercise the actual E.3 landing-zone hook without any Security Zone API/probe.
(
    run_id=e1-synthetic primary_ad=AD-1 standby_ad=AD-2 child=child
    output_id() { printf '%s' "$1"; }
    mode=success
    set_stage() { printf '%s\n' "$1" >> "$run_dir/private-trace"; }
    guard_region() { die 'unexpected Security Zone API'; }
    policy_probe() { die 'unexpected public-subnet probe'; }
    require_private_network() { [[ "$mode" != public-subnet ]] || die 'public subnet'; }
    check_vnic() { printf '{"data":{"freeform-tags":{"oci-lab-e1-run":"e1-synthetic"}}}' > "$run_dir/primary-instance.json"; }
    run_guest_command() {
        printf guest >> "$run_dir/private-trace"
        if [[ "$mode" == wrong-smoke ]]; then printf wrong > "$run_dir/smoke-output"
        else printf '%s' "$run_id-smoke" > "$run_dir/smoke-output"; fi
    }
    verify_landing_zone
    for mode in wrong-smoke public-subnet; do
        : > "$run_dir/private-trace"
        if (verify_landing_zone) > "$run_dir/private-$mode.log" 2>&1; then
            printf 'FAIL: accepted %s\n' "$mode" >&2; exit 1
        fi
        if [[ "$mode" == public-subnet ]]; then ! grep -q guest "$run_dir/private-trace"; fi
    done
)
run_id=e1-synthetic primary_id=source primary_subnet=private1 standby_subnet=private2
primary_ad=AD-1 standby_ad=AD-2 child=child guest_timeout=2
mode=success
printf '[]' > "$run_dir/initial.json"
output_id() { printf '%s' "$1"; }
set_stage() { printf '%s\n' "$1" >> "$run_dir/trace"; }
run_guest_command() {
    if [[ "$2" == recovered-marker ]]; then
        if [[ "$mode" == mismatch ]]; then printf wrong > "$run_dir/recovered-marker-output"
        else cp "$run_dir/marker-expected" "$run_dir/recovered-marker-output"; fi
    fi
}
guard() { if [[ "$1" == recovered ]]; then printf recovered; fi; }
check_vnic() { printf '%s\n' "$4" >> "$run_dir/trace"; }
e3_execute_plan() {
    printf '%s\n' "$2" >> "$run_dir/trace"
    [[ "$mode" != precheck-failed || "$2" != precheck ]] || die 'synthetic precheck failed'
}
cloud_list() { printf '{"data":[]}'; }
cloud() {
    case "$1 $2 $3" in
        'compute instance action') printf 'STOP\n' >> "$run_dir/trace"; printf '{"data":{}}' ;;
        'compute instance get')
            local state=STOPPED
            [[ "$mode" != wrong-stop ]] || state=RUNNING
            printf '{"data":{"id":"source","compartment-id":"child","availability-domain":"AD-1","freeform-tags":{"oci-lab-e1-run":"e1-synthetic"},"lifecycle-state":"%s"}}' "$state" ;;
        *) printf '{"data":{}}' ;;
    esac
}
e2_verify
python3 - "$run_dir/trace" <<'PY'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text().splitlines()
assert s.index('precheck') < s.index('before-crash') < s.index('STOP') < s.index('failover') < s.index('recovered') < s.index('e3-marker-verified')
PY
for mode in mismatch wrong-stop precheck-failed; do
    : > "$run_dir/trace"
    if (e2_verify) > "$run_dir/$mode.log" 2>&1; then
        printf 'FAIL: accepted %s\n' "$mode" >&2; exit 1
    fi
    if [[ "$mode" == precheck-failed ]]; then ! grep -q '^STOP$' "$run_dir/trace"; fi
    if [[ "$mode" == wrong-stop ]]; then ! grep -q '^failover$' "$run_dir/trace"; fi
done
# Test cleanup operation order without replacing the outer cleanup hook.
state_ids() { printf '{}'; }
terraform_at() { if [[ "$1" == show ]]; then printf '{"values":{"root_module":{"resources":[]}}}'; fi; }
e3_archive_and_disassociate() { printf 'archive-disassociate\n' >> "$run_dir/cleanup-trace"; printf '{}' > "$run_dir/state.json"; }
e3_recovered_cleanup() { printf 'recovered-cleanup\n' >> "$run_dir/cleanup-trace"; }
e3_delete_archived_logs() { printf 'logs-cleanup\n' >> "$run_dir/cleanup-trace"; }
printf '{}' > "$run_dir/terraform.tfstate"
e2_cleanup
[[ $(cat "$run_dir/cleanup-trace") == $'archive-disassociate\nrecovered-cleanup\nlogs-cleanup' ]]
printf '%s\n' 'PASS: crash sequence, failed precheck/STOP/marker checks and cleanup-hook ordering'
