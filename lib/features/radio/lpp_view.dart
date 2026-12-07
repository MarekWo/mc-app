// Cayenne LPP telemetry, grouped by channel, with units and icons as the
// web UI's telemetry pane (static/js/repeater-manage.js LPP_DISPLAY).
import 'package:material_ui/material_ui.dart';

import '../../core/backend/mesh_backend.dart';
import '../../l10n/app_localizations.dart';

/// TELEM_CHANNEL_SELF in the firmware: the node's own vitals.
const lppChannelSelf = 1;

const _lppUnits = <String, (String, IconData)>{
  'voltage': ('V', Icons.battery_std),
  'current': ('A', Icons.bolt),
  'power': ('W', Icons.power),
  'energy': ('kWh', Icons.electrical_services),
  'temperature': ('°C', Icons.thermostat),
  'humidity': ('%', Icons.water_drop),
  'percentage': ('%', Icons.percent),
  'barometer': ('hPa', Icons.speed),
  'illuminance': ('lx', Icons.wb_sunny),
  'altitude': ('m', Icons.terrain),
  'distance': ('m', Icons.straighten),
  'frequency': ('Hz', Icons.graphic_eq),
  'concentration': ('ppm', Icons.cloud),
  'load': ('kg', Icons.scale),
  'direction': ('°', Icons.explore),
  'gps': ('', Icons.place),
  'digital input': ('', Icons.toggle_on),
  'digital output': ('', Icons.toggle_off),
  'analog input': ('', Icons.tune),
  'analog output': ('', Icons.tune),
  'generic sensor': ('', Icons.memory),
  'presence': ('', Icons.person_pin),
  'switch': ('', Icons.toggle_on),
  'time': ('', Icons.schedule),
};

/// The value as text with its unit ("21.5 °C", "52.12345, 19.12345 (210 m)").
String lppText(LppValue v) {
  final value = v.value;
  final unit = _lppUnits[v.type]?.$1 ?? '';
  String body;
  if (value == null) {
    return '—';
  } else if (v.type == 'gps' && value is Map) {
    final lat = value['latitude'], lon = value['longitude'], alt = value['altitude'];
    if (lat is num && lon is num) {
      body = '${lat.toStringAsFixed(5)}, ${lon.toStringAsFixed(5)}';
      if (alt is num) body += ' (${alt.toStringAsFixed(0)} m)';
    } else {
      body = '$value';
    }
  } else if (value is List) {
    body = value.join(', ');
  } else if (value is Map) {
    body = value.entries.map((e) => '${e.key}: ${e.value}').join(', ');
  } else if (value is num && value != value.roundToDouble()) {
    body = '${(value * 1000).round() / 1000}';
  } else {
    body = '$value';
  }
  return unit.isEmpty ? body : '$body $unit';
}

class LppView extends StatelessWidget {
  const LppView({super.key, required this.values});
  final List<LppValue> values;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (values.isEmpty) {
      return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.telemetryNone));
    }
    final byChannel = <int, List<LppValue>>{};
    for (final v in values) {
      byChannel.putIfAbsent(v.channel, () => []).add(v);
    }
    final channels = byChannel.keys.toList()..sort();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final ch in channels) ...[
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 2),
          child: Text(
            ch == lppChannelSelf ? l10n.telemetryChannelSelf(ch) : l10n.telemetryChannel(ch),
            style: theme.textTheme.labelLarge,
          ),
        ),
        for (final v in byChannel[ch]!)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              // Firmware 1.17+ appends the MCU's own temperature to channel 1:
              // silicon, well above the air around it.
              Icon(ch == lppChannelSelf && v.type == 'temperature' ? Icons.memory : (_lppUnits[v.type]?.$2 ?? Icons.sensors),
                  size: 18, color: theme.hintColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ch == lppChannelSelf && v.type == 'temperature' ? l10n.telemetryMcuTemp : lppLabel(v.type),
                  style: TextStyle(color: theme.hintColor),
                ),
              ),
              Text(lppText(v)),
            ]),
          ),
      ],
    ]);
  }
}

/// "digital input" -> "Digital input".
String lppLabel(String type) => type.isEmpty ? type : type[0].toUpperCase() + type.substring(1);
