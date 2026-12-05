import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_providers.dart';
import '../../l10n/app_localizations.dart';
import 'service_control.dart';

/// Whether the system exempts mc-app from battery optimisation. Re-read when
/// the app comes back to the foreground (the user may have changed it).
final batteryExemptProvider = FutureProvider<bool>((ref) => ServiceControl.isBatteryExempt);

/// Explains the exemption and opens the system list (stage 4.1: without it,
/// Samsung freezes the app and alerts arrive up to an hour late).
Future<void> showBatteryExplanation(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final go = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.batteryTitle),
      content: Text(l10n.batteryExplain),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.cancel)),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.batteryOpenSettings)),
      ],
    ),
  );
  if (go == true) await ServiceControl.openBatterySettings();
}

/// Warning shown while notifications are on and the exemption is missing.
class BatteryBanner extends ConsumerWidget {
  const BatteryBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(configProvider).value?.notificationsEnabled ?? false;
    final exempt = ref.watch(batteryExemptProvider).value ?? true;
    if (!on || exempt) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return MaterialBanner(
      leading: const Icon(Icons.battery_alert),
      content: Text(l10n.batteryWarningBanner),
      actions: [
        TextButton(
          onPressed: () async {
            await showBatteryExplanation(context);
            ref.invalidate(batteryExemptProvider);
          },
          child: Text(l10n.fix),
        ),
      ],
    );
  }
}
