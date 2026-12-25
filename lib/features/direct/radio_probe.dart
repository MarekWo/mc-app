import 'dart:async';

import 'package:mc_protocol/mc_protocol.dart';

import '../../core/backend/mesh_backend.dart' show ActionFailed;
import '../../core/log.dart';
import 'device_config.dart';
import 'transports/transport_factory.dart';
import 'transports/usb_transport.dart';

/// Reads which radio answers at [address], to add it to the app.
///
/// The one place where the UI opens a radio: its key names its profile, and
/// Android's pairing and USB questions need an activity. The link is closed
/// before this returns, so that the service can take it. Never call it while
/// a radio is connected: some radios serve one client only.
Future<DeviceConfig> probeRadio(RadioAddress address,
    {TransportFactory transport = openTransport, Duration timeout = const Duration(seconds: 90)}) async {
  final up = Completer<void>();
  final log = Log('probe').i;
  final link = transport(address, log);
  final client = RadioClient(link, onFrame: (_) {}, log: log, onUp: () {
    if (!up.isCompleted) up.complete();
  });
  final until = DateTime.now().add(timeout);
  try {
    await client.start();
    await up.future.timeout(timeout);
    while (true) {
      try {
        final self = await client.run(Commands.appStart('mc-app'));
        return DeviceConfig(publicKey: self.publicKey, name: self.name, addresses: [
          // Any USB device was asked for; from now on this kind only.
          if (link is UsbTransport) link.opened ?? address else address,
        ]);
      } on CommandFailed {
        // Lost while the link is being encrypted or paired.
        if (DateTime.now().isAfter(until)) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
  } on TimeoutException {
    throw const ActionFailed.notConnected();
  } on CommandFailed {
    throw const ActionFailed.notConnected();
  } finally {
    await client.stop();
  }
}
