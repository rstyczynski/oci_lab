"""Validate the effective E.3 zone recipe without changing shared policy."""
import json
import sys

CONTROLS = {'deny_db_instance_public_access', 'deny_public_exposure_of_security_zone_instances',
            'deny_public_load_balancer', 'deny_public_subnets'}

def check(recipe, required):
    if set(required) != CONTROLS or len(set(required.values())) != len(CONTROLS):
        raise ValueError('incomplete required private-access policy identities')
    if recipe.get('lifecycle-state') != 'ACTIVE':
        raise ValueError('effective Security Zone recipe is not ACTIVE')
    active = set(recipe.get('security-policies', []))
    # E.3's observed gap is public-network denial; do not add later DB/LB gates.
    missing = [name for name in ('deny_public_subnets',) if required[name] not in active]
    if missing:
        raise ValueError('effective Security Zone recipe lacks required controls: ' + ', '.join(missing))

if __name__ == '__main__':
    try:
        with open(sys.argv[1]) as f: recipe = json.load(f)['data']
        with open(sys.argv[2]) as f: required = json.load(f)
        check(recipe, required)
    except (ValueError, KeyError, TypeError, OSError, IndexError) as error:
        print(f'E.3 Security Zone prerequisite failed: {error}',file=sys.stderr)
        sys.exit(1)
