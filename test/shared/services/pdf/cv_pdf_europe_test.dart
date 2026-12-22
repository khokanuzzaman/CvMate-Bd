import 'dart:convert';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/language_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_details.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/design_cv.dart';
import '../../../helpers/pdf_text.dart';
import '../../../helpers/template_fixtures.dart';

CvProfile _europeCv({
  Set<PersonalField>? shown,
  PersonalDetails details = const PersonalDetails(),
  List<LanguageInfo> languages = const [],
}) {
  return designCv(template: CvTemplate.europe).copyWith(
    style: CvStyle.europe,
    shownFields: shown ?? const {},
    details: details,
    languages: languages,
    photo: fixturePhoto(),
  );
}

/// The personal fields a European CV must not carry.
const _hidden = PersonalDetails(
  dateOfBirth: '12 March 1993',
  passportNumber: 'A01234567',
  visaStatus: 'Employment visa',
  maritalStatus: 'Married',
  religion: 'Zoroastrian',
  gender: 'Female',
  nationality: 'Bangladeshi',
  workPermit: 'EU Blue Card',
  customRows: [DetailRow(id: 'r1', label: "Father's name", value: 'Karim')],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Europe style offers no religion, marital status or father\'s name, '
      'and never prints them even when switched on', () async {
    expect(CvStyle.europe.allows(PersonalField.religion), isFalse);
    expect(CvStyle.europe.allows(PersonalField.maritalStatus), isFalse);
    expect(CvStyle.europe.allowsCustomRows, isFalse);

    // Every switch on, as a CV moved over from another style may have it.
    final cv = _europeCv(shown: PersonalField.values.toSet(), details: _hidden);
    final text = await pdfText(cv);

    expect(text, contains('Nationality: Bangladeshi'));
    expect(text, contains('Work permit: EU Blue Card'));
    for (final secret in [
      'Zoroastrian',
      'Married',
      "Father's name",
      'Karim',
      '12 March 1993',
      'A01234567',
      'Employment visa',
      'Female',
    ]) {
      expect(text, isNot(contains(secret)), reason: secret);
    }
    // The data itself is kept for when the user switches style back.
    expect(cv.details.religion, 'Zoroastrian');
  });

  test(
    'nationality and work permit are optional: off, they do not print',
    () async {
      final text = await pdfText(_europeCv(details: _hidden));

      expect(text, isNot(contains('Nationality')));
      expect(text, isNot(contains('Work permit')));
    },
  );

  test('languages print with their CEFR level', () async {
    final text = await pdfText(
      _europeCv(
        languages: const [
          LanguageInfo(id: 'a', name: 'German', proficiency: 'B2'),
          LanguageInfo(id: 'b', name: 'English', proficiency: 'C1'),
          LanguageInfo(id: 'c', name: 'Bangla', proficiency: 'Native'),
        ],
      ),
    );

    expect(text, contains('German'));
    expect(text, contains('B2 - Upper intermediate'));
    expect(text, contains('C1 - Advanced'));
  });

  // Regression: Europe printed "native - Mother tongue".
  for (final template in CvTemplate.values) {
    test('${template.name}: a native language prints its level once', () async {
      final text = await pdfText(
        designCv(template: template).copyWith(
          languages: const [
            LanguageInfo(id: 'a', name: 'Bangla', proficiency: 'native'),
          ],
        ),
      );

      expect('native'.allMatches(text.toLowerCase()), hasLength(1));
      expect(text.toLowerCase(), isNot(contains('mother tongue')));
    });
  }

  test('a long CV still comes out as two pages or fewer', () async {
    final long = _europeCv().copyWith(
      experiences: [
        for (var i = 0; i < 6; i++)
          ExperienceInfo(
            id: 'e$i',
            jobTitle: 'Engineer $i',
            companyName: 'Company $i',
            startDate: '${2010 + i}',
            endDate: '${2011 + i}',
            highlights: [
              for (var b = 0; b < 6; b++)
                'Delivered item $b of project $i with the whole team, '
                    'measured and shipped on schedule.',
            ],
          ),
      ],
    );

    final bytes = await const CvPdfService().generateCvPdf(profile: long);
    final design = await const CvPdfService().generateCvPdf(
      profile: designCv(template: CvTemplate.europe),
    );

    expect(CvPdfService.pageCount(bytes), inInclusiveRange(1, 2));
    expect(CvPdfService.pageCount(design), 1);
  });

  test('Bangla is drawn shaped in the Europe design, with selectable '
      'text underneath', () async {
    final cv = _europeCv().copyWith(
      personalInfo: const PersonalInfo(
        fullName: 'আয়েশা রহমান',
        desiredRole: 'Nurse',
      ),
      professionalSummary: 'স্বাস্থ্য প্রতিষ্ঠানে কাজের ক্ষমতা।',
    );
    final raw = latin1.decode(
      await const CvPdfService().generateCvPdf(profile: cv, compress: false),
    );

    // One image per distinct Bangla word (2 in the name, 4 in the summary)
    // and an invisible text copy of each, as in every other design.
    expect('/SMask'.allMatches(raw).length, 6);
    expect('3 Tr '.allMatches(raw).length, 6);
  });
}
