import 'package:mc_protocol/mc_protocol.dart';
import 'package:mc_protocol/tcp.dart';

import '../device_config.dart';
import 'ble_transport.dart';
import 'usb_transport.dart';

typedef TransportFactory = RadioTransport Function(RadioAddress address, RadioLog log);

RadioTransport openTransport(RadioAddress address, RadioLog log) => switch (address) {
      BleAddress(:final id) => BleTransport(deviceId: id, log: log),
      UsbAddress(:final vendorId, :final productId) =>
        UsbTransport(vendorId: vendorId, productId: productId, log: log),
      TcpAddress(:final host, :final port) => TcpTransport(host: host, port: port, log: log),
    };
