// The USB link against a played plug-in: a refused permission is not asked for
// again and again.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/features/direct/transports/usb_transport.dart';
import 'package:mc_protocol/mc_protocol.dart';

void main() {
  test('no radio, then a refusal: said, and asked again only by the user', () async {
    final m = TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    const plugin = MethodChannel('usb_serial');
    var devices = <Map<String, Object?>>[];
    var asked = 0;
    m.setMockMethodCallHandler(plugin, (c) async {
      if (c.method == 'listDevices') return devices;
      if (c.method != 'create') return null;
      asked++;
      throw PlatformException(code: 'error', message: 'Failed to acquire permissions.');
    });
    m.setMockMethodCallHandler(const MethodChannel('usb_serial/usb_events'), (_) async => null);
    addTearDown(() => m.setMockMethodCallHandler(plugin, null));

    final events = <Object>[];
    final usb = UsbTransport()..onEvent = (e) => events.add(e is TransportStuck ? e.trouble : e.runtimeType);
    Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 50));
    await usb.start();
    await settle();
    expect(events, [LinkTrouble.usbMissing]);

    devices = [
      {'deviceName': 'x', 'vid': 1, 'pid': 2, 'productName': 'p', 'manufacturerName': 'm', 'deviceId': 3, 'serialNumber': null, 'interfaceCount': 1},
    ];
    usb.kick('network');
    await settle();
    expect((events.last, asked), (LinkTrouble.usbRefused, 1));
    usb.kick('network');
    await settle();
    expect(asked, 1);
    usb.kick('user', byUser: true);
    await settle();
    expect(asked, 2);
    await usb.stop();
  });
}
