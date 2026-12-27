// An MQTT broker in memory. It reads what the client sends by the rules of
// the protocol, not with the client's own code.
import 'dart:async';
import 'dart:convert';
import 'dart:io' show SocketException;
import 'dart:typed_data';

import 'package:mc_app/features/direct/observer/mqtt.dart';

class BrokerMessage {
  BrokerMessage(this.topic, this.text, {required this.retained});
  final String topic, text;
  final bool retained;
  Map<String, dynamic> get json => jsonDecode(text) as Map<String, dynamic>;
}

/// One client's connection as the broker sees it.
class BrokerSession implements MqttPipe {
  BrokerSession(this._broker);
  final FakeBroker _broker;
  final _toClient = StreamController<List<int>>();
  final _in = <int>[];

  late String clientId, willTopic, will;
  String? username, password;
  late int keepAlive;
  int pings = 0;

  /// Said goodbye, or the connection was closed.
  bool goodbye = false, closed = false;

  @override
  Stream<List<int>> get input => _toClient.stream;

  @override
  Future<void> write(Uint8List bytes) async {
    if (closed) throw StateError('closed');
    await _broker.slow?.future;
    _in.addAll(bytes);
    while (_in.length >= 2) {
      var size = 0, shift = 0, at = 1;
      do {
        size |= (_in[at] & 0x7F) << shift;
        shift += 7;
      } while (_in[at++] & 0x80 != 0);
      if (_in.length < at + size) return;
      final first = _in[0], body = _in.sublist(at, at + size);
      _in.removeRange(0, at + size);
      _packet(first, body);
    }
  }

  void _packet(int first, List<int> b) {
    var at = 0;
    List<int> block() {
      final n = b[at] << 8 | b[at + 1];
      at += 2 + n;
      return b.sublist(at - n, at);
    }

    String text() => utf8.decode(block());
    switch (first) {
      case 0x10:
        if (text() != 'MQTT' || b[at++] != 4) throw StateError('not MQTT 3.1.1');
        final flags = b[at++];
        if (flags & 0x3F != 0x26) throw StateError('flags $flags'); // clean session, retained last will
        keepAlive = b[at] << 8 | b[at + 1];
        at += 2;
        clientId = text();
        willTopic = text();
        will = text();
        if (flags & 0x80 != 0) username = text();
        if (flags & 0x40 != 0) password = text();
        if (at != b.length) throw StateError('${b.length - at} bytes left');
        final code = _broker.answer(this);
        if (code != null) say([0x20, 2, 0, code]);
        // A broker closes after a refusal.
        if (code != null && code != 0) drop();
      case 0x30 || 0x31:
        final topic = text();
        _broker.messages.add(BrokerMessage(topic, utf8.decode(b.sublist(at)), retained: first == 0x31));
      case 0xC0:
        pings++;
        if (_broker.answersPings) say([0xD0, 0]);
      case 0xE0:
        goodbye = true;
      default:
        throw StateError('packet $first');
    }
  }

  void say(List<int> bytes) {
    if (!closed) _toClient.add(bytes);
  }

  /// The connection is lost.
  void drop() {
    if (closed) return;
    closed = true;
    unawaited(_toClient.close());
  }

  @override
  Future<void> close() async => drop();
}

class FakeBroker {
  final sessions = <BrokerSession>[];
  final messages = <BrokerMessage>[];
  final addresses = <MqttAddress>[];

  /// The code the login is answered with; null: no answer.
  int? Function(BrokerSession s) answer = (_) => 0;
  bool answersPings = true;

  /// Nobody is at the address.
  bool reachable = true;
  int dials = 0;

  /// Set: takes nothing until it is done.
  Completer<void>? slow;

  BrokerSession get last => sessions.last;
  Iterable<BrokerSession> get open => sessions.where((s) => !s.closed);
  List<String> get statuses => [
        for (final m in messages)
          if (m.topic.endsWith('/status')) m.json['status'] as String,
      ];
  List<BrokerMessage> get packets => [for (final m in messages) if (m.topic.endsWith('/packets')) m];

  Future<MqttPipe> dial(MqttAddress to) async {
    dials++;
    addresses.add(to);
    if (!reachable) throw const SocketException('nobody');
    final s = BrokerSession(this);
    sessions.add(s);
    return s;
  }
}
