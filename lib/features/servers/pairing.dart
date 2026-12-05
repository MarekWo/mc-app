import 'package:dio/dio.dart';
import 'package:mc_api/mc_api.dart';

import '../../core/net/http.dart';

sealed class PairResult {
  const PairResult();
}

class PairOk extends PairResult {
  const PairOk(this.issued);
  final TokenIssued issued;
}

class PairFailed extends PairResult {
  const PairFailed(this.reason);

  /// v1 error code (e.g. invalid_code, rate_limited), `http_<status>` or a
  /// transport reason.
  final String reason;
}

/// Exchanges a one-time pairing code for a device token.
Future<PairResult> pairWithCode({
  required Endpoint endpoint,
  required String code,
  required String deviceName,
  McApi Function(Endpoint)? apiFactory,
}) async {
  final api = (apiFactory ?? buildApi)(Endpoint(
    baseUrl: endpoint.baseUrl,
    proxyUser: endpoint.proxyUser,
    proxyPassword: endpoint.proxyPassword,
  ));
  try {
    final r = await api.getAuthApi().pairWithCode(
          pairRequest: PairRequest(code: code.trim(), deviceName: deviceName),
        );
    final issued = r.data;
    if (issued == null) return const PairFailed('bad_answer');
    return PairOk(issued);
  } on DioException catch (e) {
    return PairFailed(describeError(e));
  } finally {
    api.dio.close();
  }
}

/// Asks the server to send (or stop sending) alerts to this device. Best
/// effort: the in-app switch is what controls the service.
Future<void> setServerNotifications(Endpoint endpoint, bool enabled) async {
  final api = buildApi(endpoint);
  try {
    await api.getNotificationsApi().updateNotifySettings(
          notifySettingsUpdate: NotifySettingsUpdate(enabled: enabled),
        );
  } catch (_) {
    // offline or an old server: the next toggle tries again
  } finally {
    api.dio.close();
  }
}
