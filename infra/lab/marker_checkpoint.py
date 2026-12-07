#!/usr/bin/env python3
"""Retain the first accepted source proof; never refresh it from later reports.

Observer-side adapter only. Native OCI list/get supplies accepted source evidence;
the guest publisher and recovered-guest freshness checks remain independent.
"""
import base64
import importlib.util
import json
import os
from pathlib import Path
import sys

spec = importlib.util.spec_from_file_location('marker_publisher', Path(__file__).with_name('marker_publisher.py'))
marker = importlib.util.module_from_spec(spec)
spec.loader.exec_module(marker)


def write_once(path, contents):
    """An interrupted or conflicting record fails closed on the next read."""
    try:
        with path.open('xb') as stream:
            stream.write(contents)
            stream.flush()
            os.fsync(stream.fileno())
    except FileExistsError:
        if path.read_bytes() != contents:
            raise ValueError('Retained checkpoint differs: ' + path.name)


def retain(directory):
    p = Path(directory)
    read = lambda name: json.loads((p/name).read_text())
    lab = read('lab.json')
    settings = read('lab.tfvars.json')['lab']
    expected = (p/'marker-expected').read_bytes()
    context = {'run': settings['run_id'], 'instance': lab['primary_id'],
               'ad': settings['primary_ad'],
               'after': (p/'live-started-at').read_text().strip(),
               'expected_base64': base64.b64encode(expected).decode()}
    original = p/'first-source-proof.json'
    if original.exists():
        proof = read(original.name)
        if proof['context'] != context:
            raise ValueError('Original run/write boundary or source identity changed')
    else:
        if (p/'marker-completed-at').exists() or (p/'marker-written').exists():
            raise ValueError('Original source proof missing; refusing a later replacement')
        proof = {'context': context, 'object': read('source-proof/accepted-object.json'),
                 'body': read('source-proof/accepted-body.json')}
    meta, body = proof['object'], proof['body']
    if not meta['name'].startswith('proofs/{}/{}/'.format(context['run'], context['instance'])):
        raise ValueError('Original source proof object prefix differs')
    marker.validate_report(body, context['run'], context['instance'], context['ad'],
                           expected, context['after'], meta['time-created'])
    # Validate conflicting derivatives before creating or completing any files.
    derived = {'marker-written': expected,
               'marker-completed-at': (meta['time-created']+'\n').encode()}
    for name, value in derived.items():
        if (p/name).exists() and (p/name).read_bytes() != value:
            raise ValueError('Retained checkpoint differs: ' + name)
    write_once(original, (json.dumps(proof, sort_keys=True, indent=2)+'\n').encode())
    for name, value in derived.items():
        write_once(p/name, value)
    return meta['time-created']


if __name__ == '__main__':
    print(retain(sys.argv[1]))
