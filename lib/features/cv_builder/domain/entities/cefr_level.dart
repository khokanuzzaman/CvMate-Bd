/// A language level on the Common European Framework (CEFR) scale, as the
/// Europe CV style asks for it. [native] is the "mother tongue" entry Europass
/// CVs list next to the A1-C2 levels.
///
/// Stored on `LanguageInfo.proficiency` as [code] ("C1", "Native"), so a CV
/// keeps one plain string whatever style it uses.
enum CefrLevel {
  native('Native', 'Mother tongue'),
  c2('C2', 'Proficient'),
  c1('C1', 'Advanced'),
  b2('B2', 'Upper intermediate'),
  b1('B1', 'Intermediate'),
  a2('A2', 'Elementary'),
  a1('A1', 'Beginner');

  const CefrLevel(this.code, this.description);

  /// "C1": what is stored and printed.
  final String code;

  /// "Advanced": the plain-words name shown beside the code.
  final String description;

  /// "C1 - Advanced".
  String get label => this == native ? description : '$code - $description';

  /// The level for a stored [proficiency]: a CEFR code in any case, or one of
  /// the older free-text levels mapped to its nearest CEFR step, so a language
  /// added before switching to the Europe style opens on a sensible choice.
  /// Null when it is none of those.
  static CefrLevel? fromProficiency(String proficiency) {
    final value = proficiency.trim().toLowerCase();
    for (final level in values) {
      if (level.code.toLowerCase() == value) {
        return level;
      }
    }
    return switch (value) {
      'basic' => a2,
      'conversational' => b1,
      'professional' => b2,
      'fluent' => c1,
      'mother tongue' => native,
      _ => null,
    };
  }

  /// The description printed after [proficiency] in the Europe design
  /// ("Advanced" for "C1"), or '' when it is not a CEFR code. [native] has
  /// none: "Native - Mother tongue" would say the same thing twice.
  static String describe(String proficiency) {
    final value = proficiency.trim().toLowerCase();
    for (final level in values) {
      if (level != native && level.code.toLowerCase() == value) {
        return level.description;
      }
    }
    return '';
  }
}
