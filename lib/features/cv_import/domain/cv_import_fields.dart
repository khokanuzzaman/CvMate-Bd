import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/skill_info.dart';

/// The CV lists the import review shows item by item.
enum ImportList { experiences, education, projects, trainings, languages }

/// Reads and edits an imported CV by field path, the same paths the server
/// flags in `lowConfidence`: `personalInfo.fullName`, `professionalSummary`,
/// `skills` (one comma-separated field), `experiences.0.jobTitle`,
/// `experiences.0.highlights` (one line per bullet), `projects.0.technologies`
/// (comma-separated). A flag on an item (`education.1`) covers its fields.
abstract final class CvImportFields {
  static const List<String> personal = [
    'fullName',
    'desiredRole',
    'email',
    'phone',
    'address',
    'linkedInUrl',
    'portfolioUrl',
  ];

  static const Map<ImportList, List<String>> itemFields = {
    ImportList.experiences: [
      'jobTitle',
      'companyName',
      'location',
      'startDate',
      'endDate',
      'highlights',
    ],
    ImportList.education: [
      'degree',
      'fieldOfStudy',
      'institution',
      'startYear',
      'endYear',
      'result',
      'location',
    ],
    ImportList.projects: [
      'title',
      'role',
      'description',
      'technologies',
      'link',
    ],
    ImportList.trainings: [
      'title',
      'organization',
      'completionYear',
      'details',
    ],
    ImportList.languages: ['name', 'proficiency'],
  };

  /// Item ids of [list], in order (stable keys for the review's fields).
  static List<String> itemIds(CvProfile cv, ImportList list) => switch (list) {
    ImportList.experiences => [for (final e in cv.experiences) e.id],
    ImportList.education => [for (final e in cv.education) e.id],
    ImportList.projects => [for (final e in cv.projects) e.id],
    ImportList.trainings => [for (final e in cv.trainings) e.id],
    ImportList.languages => [for (final e in cv.languages) e.id],
  };

  static bool isFlagged(Set<String> flags, String path) {
    if (flags.contains(path)) {
      return true;
    }
    final parts = path.split('.');
    return parts.length == 3 && flags.contains('${parts[0]}.${parts[1]}');
  }

  static String read(CvProfile cv, String path) {
    final parts = path.split('.');
    final info = cv.personalInfo;
    switch (parts) {
      case ['personalInfo', final field]:
        return switch (field) {
          'fullName' => info.fullName,
          'desiredRole' => info.desiredRole,
          'email' => info.email,
          'phone' => info.phone,
          'address' => info.address,
          'linkedInUrl' => info.linkedInUrl,
          'portfolioUrl' => info.portfolioUrl,
          _ => '',
        };
      case ['professionalSummary']:
        return cv.professionalSummary;
      case ['careerObjective']:
        return cv.careerObjective;
      case ['skills']:
        return cv.skills.map((skill) => skill.name).join(', ');
      case [final list, final index, final field]:
        return _readItem(cv, list, int.tryParse(index) ?? -1, field);
    }
    return '';
  }

  static String _readItem(CvProfile cv, String list, int i, String field) {
    bool inRange(List<Object> items) => i >= 0 && i < items.length;
    switch (list) {
      case 'experiences' when inRange(cv.experiences):
        final e = cv.experiences[i];
        return switch (field) {
          'jobTitle' => e.jobTitle,
          'companyName' => e.companyName,
          'location' => e.location,
          'startDate' => e.startDate,
          'endDate' => e.endDate,
          'highlights' => e.highlights.join('\n'),
          _ => '',
        };
      case 'education' when inRange(cv.education):
        final e = cv.education[i];
        return switch (field) {
          'degree' => e.degree,
          'fieldOfStudy' => e.fieldOfStudy,
          'institution' => e.institution,
          'startYear' => e.startYear,
          'endYear' => e.endYear,
          'result' => e.result,
          'location' => e.location,
          _ => '',
        };
      case 'projects' when inRange(cv.projects):
        final p = cv.projects[i];
        return switch (field) {
          'title' => p.title,
          'role' => p.role,
          'description' => p.description,
          'technologies' => p.technologies.join(', '),
          'link' => p.link,
          _ => '',
        };
      case 'trainings' when inRange(cv.trainings):
        final t = cv.trainings[i];
        return switch (field) {
          'title' => t.title,
          'organization' => t.organization,
          'completionYear' => t.completionYear,
          'details' => t.details,
          _ => '',
        };
      case 'languages' when inRange(cv.languages):
        final l = cv.languages[i];
        return switch (field) {
          'name' => l.name,
          'proficiency' => l.proficiency,
          _ => '',
        };
    }
    return '';
  }

  static CvProfile write(CvProfile cv, String path, String value) {
    final parts = path.split('.');
    final info = cv.personalInfo;
    switch (parts) {
      case ['personalInfo', final field]:
        return cv.copyWith(
          personalInfo: switch (field) {
            'fullName' => info.copyWith(fullName: value),
            'desiredRole' => info.copyWith(desiredRole: value),
            'email' => info.copyWith(email: value),
            'phone' => info.copyWith(phone: value),
            'address' => info.copyWith(address: value),
            'linkedInUrl' => info.copyWith(linkedInUrl: value),
            'portfolioUrl' => info.copyWith(portfolioUrl: value),
            _ => info,
          },
        );
      case ['professionalSummary']:
        return cv.copyWith(professionalSummary: value);
      case ['careerObjective']:
        return cv.copyWith(careerObjective: value);
      case ['skills']:
        return cv.copyWith(skills: _skillsFrom(cv.skills, value));
      case [final list, final index, final field]:
        return _writeItem(cv, list, int.tryParse(index) ?? -1, field, value);
    }
    return cv;
  }

  /// Keeps each remaining skill's id and level.
  static List<SkillInfo> _skillsFrom(List<SkillInfo> old, String value) {
    final byName = {for (final skill in old) skill.name.toLowerCase(): skill};
    final stamp = DateTime.now().microsecondsSinceEpoch;
    var next = 0;
    return [
      for (final name in _commaList(value))
        byName[name.toLowerCase()]?.copyWith(name: name) ??
            SkillInfo(id: '${stamp}_s${next++}', name: name),
    ];
  }

  static CvProfile _writeItem(
    CvProfile cv,
    String list,
    int i,
    String field,
    String value,
  ) {
    List<T> replace<T>(List<T> items, T Function(T item) change) => [
      for (var k = 0; k < items.length; k++)
        k == i ? change(items[k]) : items[k],
    ];
    switch (list) {
      case 'experiences':
        return cv.copyWith(
          experiences: replace(cv.experiences, (e) {
            return switch (field) {
              'jobTitle' => e.copyWith(jobTitle: value),
              'companyName' => e.copyWith(companyName: value),
              'location' => e.copyWith(location: value),
              'startDate' => e.copyWith(startDate: value),
              // A typed end date means the job is not current any more.
              'endDate' => e.copyWith(
                endDate: value,
                isCurrentRole: value.trim().isEmpty && e.isCurrentRole,
              ),
              'highlights' => e.copyWith(highlights: _lineList(value)),
              _ => e,
            };
          }),
        );
      case 'education':
        return cv.copyWith(
          education: replace(cv.education, (e) {
            return switch (field) {
              'degree' => e.copyWith(degree: value),
              'fieldOfStudy' => e.copyWith(fieldOfStudy: value),
              'institution' => e.copyWith(institution: value),
              'startYear' => e.copyWith(startYear: value),
              'endYear' => e.copyWith(endYear: value),
              'result' => e.copyWith(result: value),
              'location' => e.copyWith(location: value),
              _ => e,
            };
          }),
        );
      case 'projects':
        return cv.copyWith(
          projects: replace(cv.projects, (p) {
            return switch (field) {
              'title' => p.copyWith(title: value),
              'role' => p.copyWith(role: value),
              'description' => p.copyWith(description: value),
              'technologies' => p.copyWith(technologies: _commaList(value)),
              'link' => p.copyWith(link: value),
              _ => p,
            };
          }),
        );
      case 'trainings':
        return cv.copyWith(
          trainings: replace(cv.trainings, (t) {
            return switch (field) {
              'title' => t.copyWith(title: value),
              'organization' => t.copyWith(organization: value),
              'completionYear' => t.copyWith(completionYear: value),
              'details' => t.copyWith(details: value),
              _ => t,
            };
          }),
        );
      case 'languages':
        return cv.copyWith(
          languages: replace(cv.languages, (l) {
            return switch (field) {
              'name' => l.copyWith(name: value),
              'proficiency' => l.copyWith(proficiency: value),
              _ => l,
            };
          }),
        );
    }
    return cv;
  }

  static CvProfile removeItem(CvProfile cv, ImportList list, int index) {
    List<T> without<T>(List<T> items) => [
      for (var k = 0; k < items.length; k++)
        if (k != index) items[k],
    ];
    return switch (list) {
      ImportList.experiences => cv.copyWith(
        experiences: without(cv.experiences),
      ),
      ImportList.education => cv.copyWith(education: without(cv.education)),
      ImportList.projects => cv.copyWith(projects: without(cv.projects)),
      ImportList.trainings => cv.copyWith(trainings: without(cv.trainings)),
      ImportList.languages => cv.copyWith(languages: without(cv.languages)),
    };
  }

  /// [flags] after item [index] of [list] is removed: its flags go, later
  /// items' indexes move down by one.
  static Set<String> flagsAfterRemoving(
    Set<String> flags,
    ImportList list,
    int index,
  ) {
    final result = <String>{};
    for (final flag in flags) {
      final parts = flag.split('.');
      final at = parts.length > 1 ? int.tryParse(parts[1]) : null;
      if (parts.first != list.name || at == null || at < index) {
        result.add(flag);
      } else if (at > index) {
        result.add([parts[0], '${at - 1}', ...parts.skip(2)].join('.'));
      }
    }
    return result;
  }

  /// [cv] without list items the user emptied.
  static CvProfile withoutEmptyItems(CvProfile cv) => cv.copyWith(
    experiences: [
      for (final e in cv.experiences)
        if ([
              e.jobTitle,
              e.companyName,
              e.startDate,
              e.endDate,
              e.location,
            ].any(_filled) ||
            e.highlights.isNotEmpty)
          e,
    ],
    education: [
      for (final e in cv.education)
        if ([e.degree, e.institution, e.fieldOfStudy, e.endYear].any(_filled))
          e,
    ],
    projects: [
      for (final p in cv.projects)
        if ([p.title, p.description].any(_filled)) p,
    ],
    trainings: [
      for (final t in cv.trainings)
        if ([t.title, t.organization].any(_filled)) t,
    ],
    languages: [
      for (final l in cv.languages)
        if (_filled(l.name)) l,
    ],
  );

  static bool _filled(String value) => value.trim().isNotEmpty;

  static List<String> _commaList(String value) => [
    for (final part in value.split(','))
      if (part.trim().isNotEmpty) part.trim(),
  ];

  static List<String> _lineList(String value) => [
    for (final line in value.split('\n'))
      if (line.trim().isNotEmpty) line.trim(),
  ];
}
