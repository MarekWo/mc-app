import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mc_api/mc_api.dart';

import '../../core/net/http.dart';
import 'pairing.dart';
import 'server_probe.dart';

/// The public demo server: try the app without a server of one's own.
/// `--dart-define=MC_DEMO_URL=http://192.168.x.y:5078` points a test build
/// at a local container instead.
const demoServerUrl =
    String.fromEnvironment('MC_DEMO_URL', defaultValue: 'https://demo-mc-webui.marwoj.net');

/// GET /server feature (API revision 6): POST /auth/demo-device works here.
const demoFeature = 'auth.demo_device';

extension DemoProbe on ProbeOk {
  bool get canJoinDemo => info.features.contains(demoFeature);
}

/// The demo server, when it is reachable and offers joining; null otherwise
/// (the "Try the demo" card stays hidden).
final demoProbeProvider = FutureProvider.autoDispose<ProbeOk?>((ref) async {
  final r = await ServerProbe().probe(const Endpoint(baseUrl: demoServerUrl));
  return r is ProbeOk && r.canJoinDemo ? r : null;
});

typedef DemoJoiner = Future<PairResult> Function(
    {required Endpoint endpoint, required String deviceName});

/// How the add-server screen joins (tests replace it).
final demoJoinProvider = Provider<DemoJoiner>(
    (ref) => ({required endpoint, required deviceName}) =>
        joinDemo(endpoint: endpoint, deviceName: deviceName));

/// Joins the public demo: a viewer token of this phone's own, no pairing code.
Future<PairResult> joinDemo({
  required Endpoint endpoint,
  required String deviceName,
  McApi Function(Endpoint)? apiFactory,
}) async {
  final api = (apiFactory ?? buildApi)(endpoint);
  try {
    final r = await api.getAuthApi().joinDemo(
          demoDeviceRequest: DemoDeviceRequest(deviceName: deviceName),
        );
    final d = r.data;
    if (d == null || d.role != DemoDeviceIssuedRoleEnum.viewer) {
      return const PairFailed('bad_answer');
    }
    return PairOk(TokenIssued(
      token: d.token,
      deviceId: d.deviceId,
      role: TokenIssuedRoleEnum.viewer,
      name: d.name,
    ));
  } on DioException catch (e) {
    return PairFailed(describeError(e));
  } finally {
    api.dio.close();
  }
}
