/// The mock AI's `importCv` answer (USE_MOCK_AI=true): a rough, on-device
/// reading of the CV text in the server's `career_cv_import` shape. Like the
/// real action it only copies what is in the text. It flags the job title
/// and the first job's dates, so the review screen's flags can be seen.
Map<String, Object> mockCvImportJson(String cvText) {
  final lines = [
    for (final line in cvText.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
  String firstMatch(RegExp pattern) => pattern.firstMatch(cvText)?[0] ?? '';

  final name = lines.isNotEmpty && _isShortLabel(lines.first)
      ? lines.first
      : '';
  final role = lines.length > 1 && _isShortLabel(lines[1]) ? lines[1] : '';
  final experiences = _experiences(lines);
  final flags = <String>[
    if (role.isNotEmpty) 'personalInfo.desiredRole',
    if (experiences.isNotEmpty) 'experiences.0.startDate',
  ];

  return {
    'personalInfo': {
      'fullName': name,
      'desiredRole': role,
      'email': firstMatch(RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+')),
      'phone': firstMatch(RegExp(r'\+?\d[\d\s-]{7,}\d')),
      'address': '',
      'linkedInUrl': firstMatch(RegExp(r'linkedin\.com/\S+')),
      'portfolioUrl': '',
    },
    'professionalSummary': _summary(lines),
    'careerObjective': '',
    'education': <Object>[],
    'experiences': experiences,
    'skills': [
      for (final skill in _skills(lines)) {'name': skill, 'level': ''},
    ],
    'projects': <Object>[],
    'trainings': <Object>[],
    'languages': <Object>[],
    'lowConfidence': flags,
  };
}

final RegExp _dateRange = RegExp(
  r'((?:[A-Za-z]{3,9}\.? )?\d{4})\s*[-–]\s*((?:[A-Za-z]{3,9}\.? )?\d{4}|present|current|now)',
  caseSensitive: false,
);

final RegExp _bullet = RegExp(r'^[-•*▪]');

bool _isShortLabel(String line) =>
    line.split(' ').length <= 5 && !RegExp(r'[@\d]').hasMatch(line);

/// "Title, Company, Jan 2021 - Present" lines (or the dates on their own
/// line under "Title, Company"), with the bullets after them.
List<Map<String, Object>> _experiences(List<String> lines) {
  final jobs = <Map<String, Object>>[];
  for (var i = 0; i < lines.length; i++) {
    final match = _dateRange.firstMatch(lines[i]);
    if (match == null) {
      continue;
    }
    var heading = lines[i].substring(0, match.start);
    if (heading.trim().isEmpty &&
        i > 0 &&
        lines[i - 1].contains(',') &&
        !_bullet.hasMatch(lines[i - 1])) {
      heading = lines[i - 1];
    }
    final parts = heading
        .split(',')
        .map((part) => part.trim())
        .where((part) => part.isNotEmpty)
        .toList();
    final end = match[2]!;
    final current = RegExp(
      r'present|current|now',
      caseSensitive: false,
    ).hasMatch(end);
    final highlights = <String>[];
    for (var j = i + 1; j < lines.length; j++) {
      if (!_bullet.hasMatch(lines[j])) {
        break;
      }
      highlights.add(lines[j].replaceFirst(RegExp(r'^[-•*▪]\s*'), ''));
    }
    jobs.add({
      'jobTitle': parts.isNotEmpty ? parts.first : '',
      'companyName': parts.length > 1 ? parts[1] : '',
      'location': parts.length > 2 ? parts[2] : '',
      'startDate': match[1]!,
      'endDate': current ? '' : end,
      'isCurrentRole': current,
      'highlights': highlights,
    });
  }
  return jobs;
}

/// The first prose line (8+ words), joined with the lines after it until
/// the sentence ends: PDF text keeps the line breaks but not the paragraphs.
String _summary(List<String> lines) {
  final first = lines.indexWhere(
    (line) => line.split(' ').length >= 8 && !_bullet.hasMatch(line),
  );
  if (first < 0) {
    return '';
  }
  final parts = [lines[first]];
  for (var i = first + 1; i < lines.length && i < first + 6; i++) {
    if (RegExp(r'[.!?]$').hasMatch(parts.last)) {
      break;
    }
    parts.add(lines[i]);
  }
  return parts.join(' ');
}

List<String> _skills(List<String> lines) {
  for (final line in lines) {
    final match = RegExp(
      r'^skills?\s*[:\-]\s*(.+)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (match != null) {
      return [
        for (final skill in match[1]!.split(RegExp(r'[,;•|]')))
          if (skill.trim().isNotEmpty) skill.trim(),
      ];
    }
  }
  return const [];
}
