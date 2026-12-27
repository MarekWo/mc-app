"""Makes test/fixtures/observer_vectors.json with the server's own functions.

    python tool/observer_vectors.py <mc-webui checkout, branch v3>

Needs pycryptodome. Nothing of the server runs; the clock is fixed.
"""

import json
import sys
from datetime import datetime, timezone
from pathlib import Path

sys.dont_write_bytecode = True  # the checkout is only read
sys.path.insert(0, sys.argv[1])

from Crypto.PublicKey import ECC  # noqa: E402
from Crypto.Signature import eddsa  # noqa: E402

from app import observer, observer_auth  # noqa: E402

clock = None


class FixedTime(datetime):
    @classmethod
    def now(cls, tz=None):
        return clock.astimezone(tz)


observer.datetime = FixedTime

NOWS = [datetime(2026, 12, 27, 9, 5, 3, 120, timezone.utc),
        datetime(2027, 1, 2, 23, 59, 59, 0, timezone.utc)]
NAME = 'Zażółć 📡 "1"'
KEY = ECC.construct(curve='Ed25519', seed=bytes(range(32)))  # for tests only
PUB = KEY.public_key().export_key(format='raw').hex()

# A channel text heard on air, from packet_test.dart
HEARD = ('1583400400329edea32fa51112843284a97b42f8479595129a18bf0f9a30adc6ae51a2bb22148'
         'd9f04a6c1e1be9d87717dc3fc07136f5da37b5e2dcb7d3d')
BODY = 'c0ffee' * 7


def header(route, kind, version=0):
    return f'{version << 6 | kind << 2 | route:02x}'


PACKETS = {
    'flood, 3 bytes per hop': HEARD,
    'flood, no hops': header(1, 4) + '00' + BODY,
    'flood, 1 byte per hop': header(1, 5) + '03a1b2c3' + BODY,
    'flood with codes, 2 bytes per hop': header(0, 5) + '11223344' + '42a1a2b1b2' + BODY,
    'direct, no hops': header(2, 2) + '00' + BODY,
    'direct, 1 byte per hop': header(2, 2) + '03a1b2c3' + BODY,
    'direct, 2 bytes per hop': header(2, 2) + '42a1a2b1b2' + BODY,
    'direct, 3 bytes per hop': header(2, 3) + '82a1a2a3b1b2b3' + BODY,
    'direct with codes': header(3, 2) + '11223344' + '02a1b2' + BODY,
    'trace': header(2, 9) + '02a1b2' + BODY,
    'trace, 2 bytes per hop': header(2, 9) + '41a1a2' + BODY,
    'reserved hash size': header(2, 2) + 'c1' + 'ab' * 0xc1 + BODY,
    'reserved hash size, too short': header(2, 2) + 'c1' + BODY,
    'path over 64 bytes': header(2, 2) + '61' + 'ab' * 0x61 + BODY,
    'unknown version': header(1, 5, 1) + '03a1b2c3' + BODY,
    'no payload': header(2, 3) + '02a1b2',
    'path cut': header(1, 5) + '05a1b2',
    'codes cut': header(0, 5) + '1122',
    'codes, no path length': header(0, 5) + '11223344',
    'one byte': '15',
}
SIGNALS = [(12.0, -90), (-3.25, -121), (0.0, 0), (5.5, -7)]


def packets():
    global clock
    for i, (what, raw) in enumerate(PACKETS.items()):
        clock = NOWS[i % 2]
        snr, rssi = SIGNALS[i % 4]
        # meshcore_py gives the length of the whole packet as payload_length
        yield {'what': what, 'raw': raw, 'snr': snr, 'rssi': rssi, 'at': i % 2,
               'json': observer.format_packet_data(raw, NAME, PUB, snr=snr, rssi=rssi,
                                                   payload_length=len(raw) // 2)}


def status(iata, freq, bw, sf, cr, info):
    """As DeviceManager calls it: the values meshcore_py makes of the frames."""
    global clock
    clock = NOWS[0]
    manager = observer.ObserverManager(None)
    manager.set_identity(NAME, PUB, {'radio_freq': freq / 1000, 'radio_bw': bw / 1000,
                                     'radio_sf': sf, 'radio_cr': cr}, info)
    manager._iata = iata
    online = manager._status_payload('online')
    online['client_version'] = 'mc-app/1.0'  # the only value that differs by design
    return {'iata': iata, 'freq_khz': freq, 'bw_hz': bw, 'sf': sf, 'cr': cr,
            'has_device': info is not None,
            'packets_topic': manager._topic('packets'), 'status_topic': manager._topic('status'),
            'online': online, 'last_will': manager._lwt_payload()}


# What SimRadio says of itself
DEVICE = {'fw ver': 14, 'ver': 'v1.19.0', 'model': 'Simulated', 'fw_build': '01 Dec 2026'}


def token(audience, iat):
    text, exp = observer_auth.build_signing_input(PUB, audience, iat)
    signature = eddsa.new(KEY, 'rfc8032').sign(text.encode())
    made = observer_auth.assemble_token(text, signature)
    assert observer_auth.verify_token(made, PUB)
    return {'audience': audience, 'iat': iat, 'exp': exp, 'signing_input': text,
            'signature': signature.hex(), 'token': made}


out = {
    'name': NAME,
    'public_key': PUB,
    'username': observer_auth.token_username(PUB),
    'now_us': [round(n.timestamp()) * 1000000 + n.microsecond for n in NOWS],
    'packets': list(packets()),
    'status': [status('krk', 869618, 62500, 8, 8, DEVICE), status('', 868000, 125000, 11, 5, None)],
    'tokens': [token(p['audience'], 1765500000 + i) for i, p in
               enumerate(observer_auth.PRESETS.values())],
}
target = Path(__file__).parent.parent / 'test' / 'fixtures' / 'observer_vectors.json'
target.write_text(json.dumps(out, indent=1, ensure_ascii=False) + '\n', encoding='utf-8', newline='\n')
