import 'dart:async';

import 'package:mc_protocol/mc_protocol.dart';

import '../../core/backend/mesh_backend.dart' show ActionFailed;
import '../../core/log.dart';
import 'device_config.dart';
import 'link_trouble.dart';
import 'transports/transport_factory.dart';
import 'transports/usb_transport.dart';

/// The user gave up waiting.
class ProbeCancelled implements Exception {
  const ProbeCancelled();
}

/// Reads which radio answers at [address], to add it to the app.
///
/// The one place where the UI opens a radio: its key names its profile, and
/// Android's pairing and USB questions need an activity. The link is closed
/// before this returns, so that the service can take it. Never call it while
/// a radio is connected: some radios serve one client only.
///
/// Throws an [ActionFailed] with the code of a [LinkTrouble], or
/// [ProbeCancelled] once [cancel] completes.
Future<DeviceConfig> probeRadio(RadioAddress address,
    {TransportFactory transport = openToProbe,
    Duration timeout = const Duration(seconds: 90),
    Future<void>? cancel}) async {
  final up = Completer<void>(), given = Completer<Never>();
  given.future.ignore();
  void giveUp(Object why) {
    if (!given.isCompleted) given.completeError(why);
  }

  final log = Log('probe').i;
  final link = transport(address, log);
  final client = RadioClient(link, onFrame: (_) {}, log: log, onStuck: (t) {
    // Out of range for a while is what the timeout is for; the rest does not
    // get better by waiting.
    giveUp(ActionFailed(t.code));
  }, onUp: () {
    if (!up.isCompleted) up.complete();
  });
  unawaited(cancel?.then((_) => giveUp(const ProbeCancelled())));
  final until = DateTime.now().add(timeout);

  Future<DeviceConfig> read() async {
    await client.start();
    await up.future;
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
  }

  try {
    final reading = read()..ignore();
    return await Future.any([reading, given.future]).timeout(timeout);
  } on TimeoutException {
    throw ActionFailed(LinkTrouble.notFound.code);
  } on CommandFailed {
    throw ActionFailed(LinkTrouble.notFound.code);
  } finally {
    await client.stop();
  }
}
