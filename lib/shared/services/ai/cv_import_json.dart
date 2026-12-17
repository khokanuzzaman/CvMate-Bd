import 'package:careermatebd/core/errors/app_exception.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/education_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/language_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/project_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/skill_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/training_info.dart';
import 'package:careermatebd/shared/models/ai/cv_import_result.dart';

/// Turns the `importCv` answer (cvmate-api `career_cv_import` schema) into a
/// [CvImportResult]. Missing or odd fields read as empty; every list item
/// gets a fresh id.
abstract final class CvImportJson {
  static CvImportResult parse(Map<String, dynamic> map, {DateTime? now}) {
    final time = now ?? DateTime.now();
    final idBase = time.microsecondsSinceEpoch;
    var next = 0;
    String id() => '${idBase}_${next++}';

    final personal = _map(map['personalInfo']);
    final profile = CvProfile.empty().copyWith(
      id: id(),
      createdAt: time,
      updatedAt: time,
      personalInfo: PersonalInfo(
        fullName: _text(personal, 'fullName'),
        desiredRole: _text(personal, 'desiredRole'),
        email: _text(personal, 'email'),
        phone: _text(personal, 'phone'),
        address: _text(personal, 'address'),
        linkedInUrl: _text(personal, 'linkedInUrl'),
        portfolioUrl: _text(personal, 'portfolioUrl'),
      ),
      professionalSummary: _text(map, 'professionalSummary'),
      careerObjective: _text(map, 'careerObjective'),
      education: [
        for (final item in _maps(map['education']))
          EducationInfo(
            id: id(),
            institution: _text(item, 'institution'),
            degree: _text(item, 'degree'),
            fieldOfStudy: _text(item, 'fieldOfStudy'),
            startYear: _text(item, 'startYear'),
            endYear: _text(item, 'endYear'),
            result: _text(item, 'result'),
            location: _text(item, 'location'),
            isOngoing: item['isOngoing'] == true,
          ),
      ],
      experiences: [
        for (final item in _maps(map['experiences']))
          ExperienceInfo(
            id: id(),
            companyName: _text(item, 'companyName'),
            jobTitle: _text(item, 'jobTitle'),
            location: _text(item, 'location'),
            startDate: _text(item, 'startDate'),
            endDate: _text(item, 'endDate'),
            isCurrentRole: item['isCurrentRole'] == true,
            highlights: _texts(item['highlights']),
          ),
      ],
      skills: [
        for (final item in _maps(map['skills']))
          if (_text(item, 'name').isNotEmpty)
            SkillInfo(
              id: id(),
              name: _text(item, 'name'),
              level: _text(item, 'level'),
            ),
      ],
      projects: [
        for (final item in _maps(map['projects']))
          ProjectInfo(
            id: id(),
            title: _text(item, 'title'),
            role: _text(item, 'role'),
            description: _text(item, 'description'),
            technologies: _texts(item['technologies']),
            link: _text(item, 'link'),
          ),
      ],
      trainings: [
        for (final item in _maps(map['trainings']))
          TrainingInfo(
            id: id(),
            title: _text(item, 'title'),
            organization: _text(item, 'organization'),
            completionYear: _text(item, 'completionYear'),
            details: _text(item, 'details'),
          ),
      ],
      languages: [
        for (final item in _maps(map['languages']))
          if (_text(item, 'name').isNotEmpty)
            LanguageInfo(
              id: id(),
              name: _text(item, 'name'),
              proficiency: _text(item, 'proficiency'),
            ),
      ],
    );
    if (!profile.hasContent) {
      throw const AppException(
        'We could not find CV details in this file.',
        code: 'ai_parse_error',
      );
    }
    return CvImportResult(
      profile: profile,
      lowConfidence: _texts(map['lowConfidence']).toSet(),
    );
  }

  static Map<String, dynamic> _map(Object? value) =>
      value is Map<String, dynamic> ? value : const {};

  static List<Map<String, dynamic>> _maps(Object? value) => value is List
      ? value.whereType<Map<String, dynamic>>().toList()
      : const [];

  static String _text(Map<String, dynamic> map, String key) {
    final value = map[key];
    return value is String ? value.trim() : '';
  }

  static List<String> _texts(Object? value) => value is List
      ? [
          for (final item in value)
            if (item is String && item.trim().isNotEmpty) item.trim(),
        ]
      : const [];
}
