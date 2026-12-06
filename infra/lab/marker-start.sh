#!/bin/bash
set -eu
# Oracle Linux provides the native OCI SDK and dependencies.
for candidate in /usr/bin/python3 /usr/libexec/platform-python /usr/lib/oracle-cloud-agent/plugins/runcommand/venv/bin/python3; do
    if [[ -x "$candidate" ]] && "$candidate" -c 'import oci' 2>/dev/null; then
        exec "$candidate" /usr/local/lib/oci-lab-marker.py
    fi
done
# Oracle Linux's regional OCI package repositories are reachable privately.
dnf -y install python39-oci-sdk
exec /usr/bin/python3 /usr/local/lib/oci-lab-marker.py
