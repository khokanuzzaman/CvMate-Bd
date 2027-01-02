import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Design Studio is debug-only until it is released: in a release build its
/// layouts box is never opened, preview and export take the standard path,
/// and the editor has no route and no entry.
///
/// This is the one switch. Do not loosen it without Khokan's say-so.
const bool kStudioAvailable = kDebugMode;

/// [kStudioAvailable] as a provider, so tests can turn Studio off.
final studioAvailableProvider = Provider<bool>((ref) => kStudioAvailable);
