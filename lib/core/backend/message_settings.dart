// How the server sends messages (T24): the DM retries of /api/v1/settings
// (dm_retry), today edited in the web UI's Settings > Messages.

/// One number of [DmRetrySettings], with the range the web UI's form takes.
enum DmRetryField {
  directMaxRetries(0, 20),
  directFloodRetries(0, 5),
  directInterval(5, 300),
  floodMaxRetries(0, 10),
  floodInterval(5, 300),
  gracePeriod(10, 300);

  const DmRetryField(this.min, this.max);
  final int min;
  final int max;
}

/// The server's DM retry settings: retries counted after the first send
/// (3 retries = 4 attempts), intervals and the grace period in seconds.
class DmRetrySettings {
  const DmRetrySettings(this.values);

  /// The server's defaults (app/services/settings.py).
  static const defaults = DmRetrySettings({
    DmRetryField.directMaxRetries: 3,
    DmRetryField.directFloodRetries: 1,
    DmRetryField.directInterval: 30,
    DmRetryField.floodMaxRetries: 3,
    DmRetryField.floodInterval: 60,
    DmRetryField.gracePeriod: 60,
  });

  final Map<DmRetryField, int> values;

  int operator [](DmRetryField f) => values[f] ?? defaults.values[f]!;

  DmRetrySettings copyWith(DmRetryField f, int v) => DmRetrySettings({...values, f: v});

  /// The fields of [other] that differ from these.
  Map<DmRetryField, int> changesTo(DmRetrySettings other) => {
        for (final f in DmRetryField.values)
          if (other[f] != this[f]) f: other[f],
      };

  @override
  bool operator ==(Object other) =>
      other is DmRetrySettings && DmRetryField.values.every((f) => other[f] == this[f]);

  @override
  int get hashCode => Object.hashAll(DmRetryField.values.map((f) => this[f]));
}

/// The server's automatic resend of an own channel message no repeater was
/// heard repeating (/settings channel_resend, revision 13, T25).
class ChannelResendSettings {
  const ChannelResendSettings({required this.enabled, required this.delay});

  static const defaults = ChannelResendSettings(enabled: true, delay: 10);
  static const delayMin = 1;
  static const delayMax = 120;

  final bool enabled;

  /// Seconds after the first check window before the resend.
  final int delay;

  @override
  bool operator ==(Object other) => other is ChannelResendSettings && other.enabled == enabled && other.delay == delay;

  @override
  int get hashCode => Object.hash(enabled, delay);
}
