// The Bluetooth link against a played Bluetooth stack: what stops it, what
// goes on by itself, and what only the user may start again.
import 'dart:typed_data';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mc_app/features/direct/transports/ble_transport.dart';
import 'package:mc_app/features/direct/transports/shown_name.dart';
import 'package:mc_protocol/mc_protocol.dart';
import 'package:universal_ble/universal_ble.dart';

const id = 'aa:bb:cc:dd:ee:ff';
const _rx = '6e400002-b5a3-f393-e0a9-e50e24dcca9e', _tx = '6e400003-b5a3-f393-e0a9-e50e24dcca9e';

class PlayedBle extends UniversalBlePlatform {
  AvailabilityState state = AvailabilityState.poweredOn;
  bool allowed = true, inRange = true;

  /// Another app of the phone holds the link.
  bool held = false;

  /// Runs instead of a successful subscription.
  Future<void> Function()? onSubscribe;
  int connects = 0, disconnects = 0;

  /// Unpaired radios are searched for first; [seen]: this one answers.
  bool paired = true, seen = true, scanning = false, scanFails = false;

  @override
  Future<bool> isPaired(String deviceId) async => paired;
  @override
  Future<void> startScan({ScanFilter? scanFilter, PlatformConfig? platformConfig}) async {
    scanning = true;
    if (scanFails) throw StateError('no scan');
    if (seen) updateScanResult(BleDevice(deviceId: id.toUpperCase(), name: 'x'));
  }

  @override
  Future<void> stopScan() async => scanning = false;

  @override
  Future<AvailabilityState> getBluetoothAvailabilityState() async => state;
  @override
  Future<bool> hasPermissions({bool withAndroidFineLocation = false}) async => allowed;
  @override
  Future<List<BleDevice>> getSystemDevices(List<String>? withServices) async =>
      [if (held) BleDevice(deviceId: id.toUpperCase(), name: 'x')];
  @override
  Future<void> connect(String deviceId,
      {Duration? connectionTimeout, bool autoConnect = false, ConnectionPlatformConfig? platformConfig}) async {
    connects++;
    if (!allowed) throw UniversalBleException(code: UniversalBleErrorCode.bluetoothNotAllowed, message: '');
    if (inRange) updateConnection(deviceId, true);
  }

  @override
  Future<void> disconnect(String deviceId) async {
    disconnects++;
    updateConnection(deviceId, false);
  }

  @override
  Future<int> requestMtu(String deviceId, int expectedMtu) async => 176;
  @override
  Future<List<BleService>> discoverServices(String deviceId, bool withDescriptors,
          {DiscoverServicesPlatformConfig? platformConfig}) async =>
      [
        BleService(meshcoreBleService, [
          BleCharacteristic(_rx, [CharacteristicProperty.write], []),
          BleCharacteristic(_tx, [CharacteristicProperty.notify, CharacteristicProperty.read], []),
        ]),
      ];
  @override
  Future<void> setNotifiable(String deviceId, String service, String characteristic, BleInputProperty p) async =>
      onSubscribe?.call();
  @override
  Future<Uint8List> readValue(String deviceId, String service, String characteristic, {Duration? timeout}) async =>
      Uint8List(0);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late PlayedBle ble;
  late List<Object> events;
  late BleTransport link;

  /// Runs [body] with a started link, in fake time.
  void play(void Function(FakeAsync time) body, {void Function()? before}) => fakeAsync((time) {
        ble = PlayedBle();
        UniversalBle.setInstance(ble);
        events = [];
        link = BleTransport(deviceId: id)
          ..onEvent = (e) => events.add(switch (e) {
                TransportUp() => 'up',
                TransportDown() => 'down',
                TransportStuck(:final trouble) => trouble,
                TransportFrame() => 'frame',
              });
        before?.call();
        link.start();
        time.elapse(const Duration(seconds: 1));
        body(time);
        link.stop();
        time.elapse(const Duration(minutes: 2));
      });

  test('comes up', () => play((_) => expect((events.single, link.isUp), ('up', true))));

  test('Bluetooth off is said; the link comes by itself once it is on', () {
    play((time) {
      expect(events, [LinkTrouble.bluetoothOff]);
      expect(ble.connects, 0);
      ble
        ..state = AvailabilityState.poweredOn
        ..updateAvailability(AvailabilityState.poweredOn);
      time.elapse(const Duration(seconds: 10));
      expect(events.last, 'up');
    }, before: () => ble.state = AvailabilityState.poweredOff);
  });

  test('an unpaired radio is searched for before the link is made', () {
    play((_) => expect((events.single, ble.connects, ble.scanning), ('up', 1, false)), before: () => ble.paired = false);
  });

  test('an unpaired radio that is not there: said, and searched for again', () {
    play((time) {
      expect((ble.scanning, ble.connects), (true, 0));
      time.elapse(const Duration(seconds: 29));
      expect((events.last, ble.scanning, ble.connects), (LinkTrouble.notFound, false, 1));
      ble.seen = ble.inRange = true;
      time.elapse(const Duration(seconds: 70));
      expect((events.last, ble.connects), ('up', 2));
    }, before: () => ble..paired = false..seen = false..inRange = false);
  });

  test('a search that may not find anything does not keep a reachable radio away', () {
    play((time) {
      time.elapse(const Duration(seconds: 30));
      expect((events.last, ble.connects), ('up', 1));
    }, before: () => ble..paired = false..seen = false);
  });

  test('an unpaired radio without the permission: that is the reason given', () {
    play((time) {
      time.elapse(const Duration(seconds: 30));
      expect(events.toSet(), {LinkTrouble.noPermission});
    }, before: () => ble..paired = false..seen = false..allowed = false);
  });

  test('closing twice while a pairing settles spares the next link', () {
    play((time) {
      link.reset('one');
      time.elapse(const Duration(seconds: 4));
      link.reset('two');
      time.elapse(const Duration(seconds: 3));
      expect(ble.disconnects, 1);
      ble.paired = true;
      time.elapse(const Duration(seconds: 20));
      expect((events.last, ble.disconnects), ('up', 1));
    }, before: () => ble.paired = false);
  });

  test('started again while a pairing settles: it connects', () {
    play((time) {
      link.stop();
      time.elapse(const Duration(seconds: 2));
      link.start();
      ble
        ..paired = true
        ..updatePairingState(id, true);
      time.elapse(const Duration(seconds: 5));
      expect((events.last, ble.connects, link.isUp), ('up', 2, true));
    }, before: () => ble.paired = false);
  });

  test('Bluetooth off ends the search; it goes on once Bluetooth is on', () {
    play((time) {
      ble.updateAvailability(AvailabilityState.poweredOn);
      time.flushMicrotasks();
      ble
        ..state = AvailabilityState.poweredOff
        ..updateAvailability(AvailabilityState.poweredOff);
      time.elapse(const Duration(minutes: 1));
      expect((events.last, ble.scanning), (LinkTrouble.bluetoothOff, false));
      ble
        ..seen = true
        ..state = AvailabilityState.poweredOn
        ..updateAvailability(AvailabilityState.poweredOn);
      time.elapse(const Duration(seconds: 10));
      expect(events.last, 'up');
    }, before: () => ble..paired = false..seen = false);
  });

  test('stopping ends the search and makes no link', () {
    play((time) {
      link.stop();
      time.elapse(const Duration(seconds: 1));
      expect((ble.scanning, ble.connects), (false, 0));
    }, before: () => ble..paired = false..seen = false);
  });

  test('the link of a fresh pairing is closed only when Android is done with it', () {
    play((time) {
      expect(events.last, 'up');
      link.stop();
      time.elapse(const Duration(seconds: 3));
      expect(ble.disconnects, 0);
      ble.updatePairingState(id, true);
      time.elapse(const Duration(milliseconds: 10));
      expect(ble.disconnects, 1);
    }, before: () => ble.paired = false);
  });

  test('a pairing that Android never ends does not keep the link for ever', () {
    play((time) {
      link.stop();
      time.elapse(const Duration(seconds: 8));
      expect(ble.disconnects, 1);
    }, before: () => ble.paired = false);
  });

  test('the link of an old pairing is closed at once', () {
    play((time) {
      link.stop();
      time.elapse(const Duration(milliseconds: 10));
      expect(ble.disconnects, 1);
    });
  });

  test('no permission is said', () {
    play((_) => expect(events, contains(LinkTrouble.noPermission)), before: () => ble.allowed = false);
  });

  test('out of range is said after a minute; the attempt goes on', () {
    play((time) {
      expect(events, isEmpty);
      time.elapse(const Duration(seconds: 61));
      expect(events, [LinkTrouble.notFound]);
      ble.updateConnection(id, true);
      time.elapse(const Duration(seconds: 1));
      expect(events.last, 'up');
    }, before: () => ble.inRange = false);
  });

  test('held by another app: not joined, only on the user\'s word', () {
    play((time) {
      expect(events, isEmpty); // may be our own link of a moment ago
      time.elapse(const Duration(seconds: 10));
      expect(events, contains(LinkTrouble.inUse));
      expect(ble.connects, 0);
      link.kick('network');
      time.elapse(const Duration(seconds: 1));
      expect(ble.connects, 0);
      link.kick('user', byUser: true);
      time.elapse(const Duration(seconds: 1));
      expect(events.last, 'up');
    }, before: () => ble.held = true);
  });

  test('a wrong PIN ends the tries: each would ask again', () {
    play((time) {
      time.elapse(const Duration(minutes: 10));
      expect(events, [LinkTrouble.pairing]);
      expect((ble.connects, ble.disconnects), (1, 1));
      ble.onSubscribe = null;
      link.kick('user', byUser: true);
      time.elapse(const Duration(seconds: 1));
      expect(events.last, 'up');
    }, before: () {
      ble.onSubscribe = () async {
        ble.updatePairingFailure(id);
        throw UniversalBleException(code: UniversalBleErrorCode.insufficientAuthentication, message: '');
      };
    });
  });

  test('after a wrong PIN, Bluetooth off and on says "pairing" again', () {
    play((time) {
      ble.updateAvailability(AvailabilityState.poweredOn);
      time.elapse(const Duration(seconds: 1));
      ble.updateAvailability(AvailabilityState.poweredOff);
      time.elapse(const Duration(seconds: 1));
      expect(events.last, LinkTrouble.bluetoothOff);
      ble.updateAvailability(AvailabilityState.poweredOn);
      time.elapse(const Duration(seconds: 1));
      expect((events.last, ble.connects), (LinkTrouble.pairing, 1));
    }, before: () => ble.onSubscribe = () async => ble.updatePairingFailure(id));
  });

  test('a link that is lost and stays away is said after a minute', () {
    play((time) {
      ble.updateConnection(id, false);
      time.elapse(const Duration(seconds: 59));
      expect(events.last, 'down');
      time.elapse(const Duration(seconds: 2));
      expect(events.last, LinkTrouble.notFound);
      ble.updateConnection(id, true);
      time.elapse(const Duration(seconds: 1));
      expect(events.last, 'up');
    });
  });

  test('"try again" for another reason is no leave to share the radio with another app', () {
    play((time) {
      time.elapse(const Duration(seconds: 61));
      link.kick('user', byUser: true);
      ble
        ..held = true
        ..inRange = true;
      link.reset('test');
      time.elapse(const Duration(seconds: 20));
      expect(events.last, LinkTrouble.inUse);
      expect(link.isUp, isFalse);
    }, before: () => ble.inRange = false);
  });

  test('started again while it is still being closed: it connects', () {
    play((time) {
      link
        ..stop()
        ..start();
      time.elapse(const Duration(seconds: 2));
      expect((events.last, link.isUp, ble.connects), ('up', true, 2));
    });
  });

  test('a lost link reported after "Bluetooth off" does not hide that', () {
    play((time) {
      ble.updateAvailability(AvailabilityState.poweredOn);
      time.elapse(const Duration(seconds: 1));
      ble.updateAvailability(AvailabilityState.poweredOff);
      ble.updateConnection(id, false);
      time.elapse(const Duration(minutes: 2));
      expect(events.last, LinkTrouble.bluetoothOff);
    });
  });

  group('the name of a radio that was wiped (B3)', () {
    const key = 'e8439b19';
    bool wiped(String name) => nameProvesWipe(name, publicKey: '$key${'0' * 56}', nameBefore: 'ABCDEF01');
    void shows(String name) => ble.updateScanResult(BleDevice(deviceId: id.toUpperCase(), name: name));

    test('what proves it', () {
      expect(wiped('MeshCore-5B5A3DDC'), isTrue);
      for (final no in ['MeshCore-E8439B19', 'MeshCore-ABCDEF01', 'MeshCore-Marek', '5B5A3DDC', 'MeshCore-5B5A3DDC2', '']) {
        expect(wiped(no), isFalse, reason: no);
      }
    });

    /// A started link whose radio is watched; [then] gets the answer.
    void watch(void Function(FakeAsync time, bool? Function() answer) then, {void Function()? before}) => play((time) {
          bool? answer;
          link.watchName('test', wiped, limit: const Duration(seconds: 30)).then((v) => answer = v);
          time.elapse(const Duration(seconds: 1));
          then(time, () => answer);
        }, before: () {
          ble.seen = false;
          before?.call();
        });

    test('proven: no link is made any more', () {
      watch((time, answer) {
        expect((link.isUp, ble.scanning, answer()), (false, true, null));
        ble.updateConnection(id, true); // Android's own attempt
        shows('MeshCore-Marek'); // remembered by Android
        time.elapse(const Duration(seconds: 2));
        shows('MeshCore-5B5A3DDC');
        time.elapse(const Duration(minutes: 3));
        expect((answer(), link.isUp, ble.scanning, ble.connects), (true, false, false, 1));
      });
    });

    test('another name, or none: the link comes back, and the key decides', () {
      watch((time, answer) {
        shows('MeshCore-Marek');
        time.elapse(const Duration(seconds: 6));
        expect((answer(), link.isUp, ble.scanning), (false, true, false));
      });
      watch((time, answer) {
        time.elapse(const Duration(seconds: 28));
        expect(answer(), isNull);
        time.elapse(const Duration(seconds: 3));
        expect((answer(), link.isUp), (false, true));
      });
    });

    test('no scan possible: as without it', () {
      watch((time, answer) => expect((answer(), link.isUp), (false, true)), before: () => ble.scanFails = true);
    });

    test('stopped meanwhile: it ends', () {
      watch((time, answer) {
        link.stop();
        time.elapse(const Duration(seconds: 1));
        expect((answer(), link.isUp, ble.scanning, ble.connects), (false, false, false, 1));
      });
    });
  });

  test('a try asked for while the old link is being closed comes after it', () {
    play((time) {
      link.reset('test');
      link.kick('user', byUser: true);
      time.elapse(const Duration(milliseconds: 500));
      expect((events.last, link.isUp, ble.connects), ('up', true, 2));
      time.elapse(const Duration(minutes: 2));
      expect((ble.connects, link.isUp), (2, true));
    });
  });

  test('a radio that forgot the pairing: said, and tried on', () {
    play((time) {
      time.elapse(const Duration(minutes: 2));
      expect(events, contains(LinkTrouble.pairing));
      final before = ble.connects;
      time.elapse(const Duration(minutes: 3));
      expect(ble.connects, greaterThan(before));
    }, before: () {
      ble.onSubscribe =
          () async => throw UniversalBleException(code: UniversalBleErrorCode.insufficientEncryption, message: '');
    });
  });

  test('a lost link comes back through Android alone, with no new attempt of ours', () {
    play((time) {
      ble.updateConnection(id, false);
      time.elapse(const Duration(seconds: 1));
      expect((events.last, link.isUp), ('down', false));
      ble.updateConnection(id, true);
      time.elapse(const Duration(seconds: 1));
      expect((events.last, ble.connects), ('up', 1));
    });
  });
}
