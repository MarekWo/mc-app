import 'package:flutter/services.dart' show appFlavor;

/// Direct mode exists in the dev flavour only, until stage D2: the published
/// build lacks the permissions and Play's declarations for it.
const directModeBuilt = appFlavor == 'dev';
