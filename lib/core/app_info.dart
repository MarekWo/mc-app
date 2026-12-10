/// Facts about this build that code needs at run time.
///
/// [appVersion] must match `version:` in pubspec.yaml (a test checks it): the
/// server's `min_app` is compared against it.
const appVersion = '1.0.0-beta.13';

/// The /api/v1 major version this client speaks.
const supportedApiVersion = 1;

/// Compares two SemVer strings (major.minor.patch, pre-release ignored).
/// Returns a negative number when [a] is older than [b].
int compareSemver(String a, String b) {
  List<int> parts(String v) {
    final core = v.split(RegExp(r'[-+]')).first;
    final p = core.split('.').map((s) => int.tryParse(s) ?? 0).toList();
    while (p.length < 3) {
      p.add(0);
    }
    return p;
  }

  final pa = parts(a), pb = parts(b);
  for (var i = 0; i < 3; i++) {
    final d = pa[i] - pb[i];
    if (d != 0) return d;
  }
  return 0;
}
