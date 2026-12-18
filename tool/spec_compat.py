"""Writes the spec the client is generated from: api/openapi-v1.json with the
keys a later revision made required turned optional again, so the client
still reads an older server (the app detects features, it never requires a
revision). Usage: python tool/spec_compat.py <in> <out>."""
import json
import sys

# schema -> keys required since a revision after 10 (api/SOURCE.md)
LATER_REQUIRED = {
    'RepeaterSession': {'fw_ver_level', 'last_answer_at', 'role', 'unanswered'},  # revision 11
    'RepeaterLoginResult': {'fw_ver_level'},  # revision 11
}

spec = json.load(open(sys.argv[1], encoding='utf-8'))
schemas = spec['components']['schemas']
for name, keys in LATER_REQUIRED.items():
    s = schemas[name]
    s['required'] = [k for k in s.get('required', []) if k not in keys]
    for k in keys:
        s['properties'][k]['nullable'] = True
json.dump(spec, open(sys.argv[2], 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
