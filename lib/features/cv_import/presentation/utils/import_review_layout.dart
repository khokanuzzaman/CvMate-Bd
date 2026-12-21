import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_import/domain/cv_import_fields.dart';

/// One editable field of the review.
class ImportField {
  const ImportField({
    required this.path,
    required this.key,
    required this.label,
    required this.value,
    this.multiline = false,
    this.hint,
  });

  /// The `CvImportFields` path (also the server's flag path).
  final String path;

  /// Stable across item removals (uses the item id), for the widget key.
  final String key;
  final String label;
  final String value;
  final bool multiline;
  final String? hint;
}

/// One list item (a job, a school…), removable as a whole.
class ImportItem {
  const ImportItem({
    required this.index,
    required this.title,
    required this.fields,
  });

  final int index;
  final String title;
  final List<ImportField> fields;
}

class ImportSection {
  const ImportSection({
    required this.title,
    this.fields = const [],
    this.list,
    this.items = const [],
  });

  final String title;
  final List<ImportField> fields;

  /// Set for sections made of items.
  final ImportList? list;
  final List<ImportItem> items;
}

/// The review screen's sections, in CV order, with labels.
abstract final class ImportReviewLayout {
  static List<ImportSection> sections(CvProfile cv) => [
    ImportSection(
      title: AppStrings.importSectionPersonal,
      fields: [
        for (final field in CvImportFields.personal)
          _field(cv, 'personalInfo.$field', 'personal.$field'),
      ],
    ),
    ImportSection(
      title: AppStrings.importSectionAboutMe,
      fields: [_field(cv, 'professionalSummary', 'summary', multiline: true)],
    ),
    if (cv.careerObjective.trim().isNotEmpty)
      ImportSection(
        title: AppStrings.importSectionObjective,
        fields: [_field(cv, 'careerObjective', 'objective', multiline: true)],
      ),
    _list(cv, ImportList.experiences, AppStrings.importSectionExperience),
    _list(cv, ImportList.education, AppStrings.importSectionEducation),
    ImportSection(
      title: AppStrings.importSectionSkills,
      fields: [_field(cv, 'skills', 'skills', multiline: true)],
    ),
    _list(cv, ImportList.projects, AppStrings.importSectionProjects),
    _list(cv, ImportList.trainings, AppStrings.importSectionTraining),
    _list(cv, ImportList.languages, AppStrings.importSectionLanguages),
  ];

  static ImportSection _list(CvProfile cv, ImportList list, String title) {
    final ids = CvImportFields.itemIds(cv, list);
    return ImportSection(
      title: title,
      list: list,
      items: [
        for (var i = 0; i < ids.length; i++)
          ImportItem(
            index: i,
            title: _itemTitle(list, i + 1),
            fields: [
              for (final field in CvImportFields.itemFields[list]!)
                _field(
                  cv,
                  '${list.name}.$i.$field',
                  '${ids[i]}.$field',
                  multiline: field == 'highlights' || field == 'description',
                  hint: field == 'endDate' && cv.experiences[i].isCurrentRole
                      ? AppStrings.importFieldPresent
                      : null,
                  label: list == ImportList.trainings && field == 'title'
                      ? AppStrings.importFieldTrainingTitle
                      : null,
                ),
            ],
          ),
      ],
    );
  }

  static ImportField _field(
    CvProfile cv,
    String path,
    String key, {
    bool multiline = false,
    String? hint,
    String? label,
  }) {
    return ImportField(
      path: path,
      key: key,
      label: label ?? _label(path.split('.').last),
      value: CvImportFields.read(cv, path),
      multiline: multiline,
      hint: hint,
    );
  }

  static String _itemTitle(ImportList list, int n) => switch (list) {
    ImportList.experiences => AppStrings.importItemJob(n),
    ImportList.education => AppStrings.importItemEducation(n),
    ImportList.projects => AppStrings.importItemProject(n),
    ImportList.trainings => AppStrings.importItemTraining(n),
    ImportList.languages => AppStrings.importItemLanguage(n),
  };

  static String _label(String field) => switch (field) {
    'fullName' => AppStrings.importFieldFullName,
    'desiredRole' || 'jobTitle' => AppStrings.importFieldJobTitle,
    'email' => AppStrings.importFieldEmail,
    'phone' => AppStrings.importFieldPhone,
    'address' => AppStrings.importFieldAddress,
    'linkedInUrl' => AppStrings.importFieldLinkedIn,
    'portfolioUrl' => AppStrings.importFieldWebsite,
    'professionalSummary' => AppStrings.importSectionAboutMe,
    'careerObjective' => AppStrings.importSectionObjective,
    'skills' => AppStrings.importFieldSkills,
    'companyName' => AppStrings.importFieldCompany,
    'location' => AppStrings.importFieldLocation,
    'startDate' || 'startYear' => AppStrings.importFieldStart,
    'endDate' || 'endYear' => AppStrings.importFieldEnd,
    'highlights' => AppStrings.importFieldBullets,
    'degree' => AppStrings.importFieldDegree,
    'fieldOfStudy' => AppStrings.importFieldFieldOfStudy,
    'institution' => AppStrings.importFieldInstitution,
    'result' => AppStrings.importFieldResult,
    'title' => AppStrings.importFieldProjectName,
    'role' => AppStrings.importFieldRole,
    'description' => AppStrings.importFieldDescription,
    'technologies' => AppStrings.importFieldTech,
    'link' => AppStrings.importFieldLink,
    'organization' => AppStrings.importFieldOrganization,
    'completionYear' => AppStrings.importFieldYear,
    'details' => AppStrings.importFieldDetails,
    'name' => AppStrings.importFieldLanguage,
    'proficiency' => AppStrings.importFieldProficiency,
    _ => field,
  };
}
