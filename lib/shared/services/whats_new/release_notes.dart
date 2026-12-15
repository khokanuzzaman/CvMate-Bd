import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `assets/release_notes.json`: an object of app version (as in pubspec,
/// without the build number) to a list of 2-4 short bullets, e.g.
/// `{"1.1.0": ["Tailor from a job link", "Faster PDF export"]}`.
const String releaseNotesAsset = 'assets/release_notes.json';

/// Loads the release notes; a missing or broken file is no notes.
final releaseNotesLoaderProvider =
    Provider<Future<Map<String, List<String>>> Function()>((ref) {
      return () async {
        try {
          return parseReleaseNotes(
            await rootBundle.loadString(releaseNotesAsset),
          );
        } catch (_) {
          return const {};
        }
      };
    });

/// The versions with 2-4 non-empty bullets; anything else is left out.
Map<String, List<String>> parseReleaseNotes(String json) {
  final decoded = jsonDecode(json);
  if (decoded is! Map<String, dynamic>) {
    return const {};
  }
  return {
    for (final MapEntry(:key, :value) in decoded.entries)
      if (value is List)
        if ([
              for (final bullet in value)
                if (bullet is String && bullet.trim().isNotEmpty) bullet.trim(),
            ]
            case final bullets when bullets.length >= 2 && bullets.length <= 4)
          key: bullets,
  };
}
