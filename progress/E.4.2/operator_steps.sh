#!/usr/bin/env bash
# Present the published native operations one at a time in the operator's Terminal.
set -euo pipefail
umask 077

e42_repo=$(git -C "$(dirname "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)
cd "$e42_repo"
e42_walkthrough="$e42_repo/progress/E.4/sprint_E.4_increment_demo.md"
e42_check=false
e42_step=00
e42_event() {
    printf '%s step=%s %s\n' "$(date -u '+%Y-%m-%dT%H:%M:%SZ')" "$e42_step" "$1" |
        tee -a "$e42_session/events.log"
}

case "${1:-}" in
    --check)
        [[ $# == 1 ]]
        e42_check=true
        e42_blocks=$(mktemp -d)
        trap 'rm -rf -- "$e42_blocks"' EXIT
        ;;
    *)
        [[ $# == 0 && -t 0 ]] || { printf 'Run from the operator Terminal.\n' >&2; exit 2; }
        read -r -p 'Absolute path to the coordinator session directory: ' e42_session
        python3 - "$e42_repo" "$e42_session" <<'PY'
import os
from pathlib import Path
import sys

repo, entered = map(Path, sys.argv[1:])
session = entered.resolve(strict=True)
mode = session.stat()
if (not entered.is_absolute() or not session.is_dir()
        or repo in (session, *session.parents)
        or mode.st_uid != os.getuid() or mode.st_mode & 0o077):
    raise SystemExit("Use a private session directory owned by this account, outside the checkout.")
PY
        e42_session=$(cd "$e42_session" && pwd -P)
        e42_blocks="$e42_session/blocks"
        mkdir "$e42_blocks"
        trap 'e42_exit=$?; e42_event "terminal_exit status=$e42_exit"' EXIT
        trap 'exit 130' INT
        trap 'exit 143' TERM
        trap 'exit 129' HUP
        ;;
esac

# Snapshot only the first Bash block of each numbered stage. Later blocks in
# the source are conditional diagnostics or recovery examples.
python3 - "$e42_walkthrough" "$e42_blocks" <<'PY'
import hashlib
from pathlib import Path
import re
import sys

source, destination = map(Path, sys.argv[1:])
original = source.read_bytes()
stages = {}
for match in re.finditer(r"^## Stage (\d+)\. (.+?)\n(.*?)(?=^## |\Z)", original.decode(),
                         flags=re.MULTILINE | re.DOTALL):
    number, title, body = match.groups()
    step = int(number)
    if step in stages or not (block := re.search(r"^\x60\x60\x60bash\n(.*?)^\x60\x60\x60$", body,
                                                 flags=re.MULTILINE | re.DOTALL)):
        raise SystemExit(f"Duplicate stage or missing Bash block for stage {step}")
    stages[step] = title, block[1]
if list(stages) != list(range(1, 28)):
    raise SystemExit("Expected stages 1–27 in order")
for step, (title, block) in stages.items():
    (destination / f"{step:02d}.sh").write_text(f"# {title}\n{block}")
(destination / "source.sha256").write_text(hashlib.sha256(original).hexdigest() + "\n")
PY

for e42_block in "$e42_blocks/"*.sh; do
    bash -n "$e42_block"
done
if "$e42_check"; then
    printf 'All 27 numbered native blocks extracted and passed bash -n.\n'
    exit 0
fi

e42_event ready

for (( e42_index=1; e42_index<=28; e42_index++ )); do
    printf -v e42_step '%02d' "$e42_index"
    printf 'Waiting for coordinator to release step %s.\n' "$e42_step"
    while [[ ! -f "$e42_session/next-step" ]] ||
          [[ $(<"$e42_session/next-step") != "$e42_step" ]]; do
        sleep 2
    done
    while :; do
        read -r -p "Paste the command from runbook step $e42_step: " e42_command
        [[ $e42_command == "step $e42_step" ]] && break
        printf 'Expected step %s. No commands were run.\n' "$e42_step"
    done

    e42_event started
    if [[ $e42_step == 28 ]]; then
        E4_NATIVE_EVIDENCE="$demo" bash tests/integration/check-transitions.sh
    else
        # Source in this process so variables, functions and native state carry
        # forward. A failed assertion terminates this worker before later steps.
        source "$e42_blocks/$e42_step.sh"
    fi

    case "$e42_step" in
        01) printf '%s\n' "$demo" > "$e42_session/evidence-path" ;;
        04)
            terraform -chdir=infra/lab show -json "$demo/create.tfplan" > "$demo/create-plan.json"
            jq -e '[.resource_changes[] | select(.mode == "managed")]
              | length == 13 and all(.[]; .change.actions == ["create"])' "$demo/create-plan.json"
            ;;
    esac

    case "$e42_step" in
        04|24|26)
            read -r -p 'Review the exact plan or ledger as described. Type reviewed or hold: ' e42_review
            if [[ $e42_review != reviewed ]]; then
                e42_event held
                exit 3
            fi
            ;;
    esac
    e42_event completed
done
