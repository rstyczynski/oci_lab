#!/usr/bin/env python3
"""Publish local drill marker evidence through the native OCI SDK."""
import base64
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import time
from urllib.request import Request, urlopen
import uuid


def instant(value):
    value = datetime.fromisoformat(value.replace('Z', '+00:00'))
    if value.tzinfo is None:
        raise ValueError('Timezone required')
    return value


def local_marker(path, current_ad, original_ad, seed):
    path = Path(path)
    if not path.exists() and current_ad == original_ad:
        with path.open('xb') as stream:
            os.chmod(path, 0o600)
            stream.write(seed)
            stream.flush()
            os.fsync(stream.fileno())
    return path.read_bytes()


def validate_report(body, run, instance, ad, expected, after, created):
    if (body.get('run_id'), body.get('instance_id'), body.get('availability_domain')) != (run, instance, ad):
        raise ValueError('Unexpected proof identity')
    if base64.b64decode(body['marker_base64'], validate=True) != expected:
        raise ValueError('Marker bytes differ')
    if not instant(created) > instant(after):
        raise ValueError('Stale object creation')
    observed = instant(body['observed_at'])
    if not instant(after) < observed <= instant(created):
        raise ValueError('Stale or future guest observation')


def main():
    import oci
    settings = json.loads(Path('/etc/oci-lab-marker.json').read_text())
    request = Request('http://169.254.169.254/opc/v2/instance/', headers={'Authorization': 'Bearer Oracle'})
    with urlopen(request, timeout=10) as response:
        identity = json.load(response)
    signer = oci.auth.signers.InstancePrincipalsSecurityTokenSigner()
    client = oci.object_storage.ObjectStorageClient({'region': settings['region']}, signer=signer, timeout=(10, 30))
    while True:
        contents = local_marker(settings['marker_path'], identity['availabilityDomain'], settings['original_ad'], settings['seed'].encode())
        observed = datetime.now(timezone.utc).isoformat()
        report = {'run_id': settings['run_id'], 'instance_id': identity['id'], 'availability_domain': identity['availabilityDomain'], 'observed_at': observed, 'marker_base64': base64.b64encode(contents).decode()}
        name = 'proofs/{}/{}/{}.json'.format(settings['run_id'], identity['id'], uuid.uuid4().hex)
        client.put_object(settings['namespace'], settings['bucket'], name, json.dumps(report).encode(), if_none_match='*', content_type='application/json')
        print(json.dumps({'observed_at': observed, 'uploaded_at': datetime.now(timezone.utc).isoformat(), 'object': name}), flush=True)
        time.sleep(15)


if __name__ == '__main__':
    main()
