import 'dart:convert';
import 'dart:typed_data';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_declaration.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_details.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/skill_info.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/shared/services/pdf/cv_studio_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import '../../../helpers/pdf_text.dart';

const _sidebarLayout = CvLayout(
  accent: 0x1F3A5F,
  header: StudioHeader.banner,
  heading: StudioHeading.filled,
  columns: StudioColumns.sidebarLeft,
  sidebar: ['skills'],
  skills: StudioSkills.chips,
);

String _words(Uint8List pdf) => [
  for (final match in RegExp(
    r'\[\((.*?)\)\]TJ',
  ).allMatches(latin1.decode(pdf)))
    match.group(1)!,
].join(' ');

int _count(String haystack, String needle) =>
    needle.allMatches(haystack).length;

void main() {
  // Lets the service load the bundled Noto Sans Bengali from assets.
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Bangla in a Studio layout is shaped and stays selectable', () async {
    final cv = CvProfile.empty().copyWith(
      id: 'bn',
      // Two Bangla words in the header (white, bold, on the banner).
      personalInfo: const PersonalInfo(
        fullName: 'আয়েশা রহমান',
        desiredRole: 'Nurse',
      ),
      // Four Bangla words in the main column.
      professionalSummary:
          'স্বাস্থ্য প্রতিষ্ঠানে কাজের ক্ষমতা। Fluent in English.',
      // Two Bangla words in the sidebar, inside a chip.
      skills: [SkillInfo.empty(id: 's').copyWith(name: 'রোগীর যত্ন')],
    );

    final pdf = await const CvStudioPdfService().generate(
      profile: cv,
      layout: _sidebarLayout,
      compress: false,
    );
    final raw = latin1.decode(pdf.bytes);

    expect(pdf.sidebarUsed, isTrue);
    expect(pdf.pages, 1);
    // One drawn image per distinct Bangla word and colour, each with its
    // invisible text on top: 2 (name) + 4 (summary) + 2 (skill).
    expect(_count(raw, '/SMask'), 8);
    expect(_count(raw, '3 Tr '), 8);
    expect(raw, contains('[(Fluent)]TJ'));
  });

  test(
    'photo, personal details and declaration print around the sidebar',
    () async {
      final style = CvStyle.gulf;
      final cv = CvProfile.empty().copyWith(
        id: 'gulf',
        personalInfo: const PersonalInfo(
          fullName: 'Rakibul Islam',
          desiredRole: 'Site Engineer',
          email: 'rakib@email.com',
        ),
        style: style,
        paperSize: PaperSize.letter,
        shownFields: {...style.defaultFields, PersonalField.declaration},
        photo: img.encodeJpg(img.Image(width: 35, height: 45)),
        details: const PersonalDetails(
          nationality: 'Bangladeshi',
          passportNumber: 'A01234567',
          passportExpiry: '2031',
        ),
        declaration: const CvDeclaration(
          text: 'DECLARATIONBODY I declare this is true.',
          place: 'Dubai',
        ),
        professionalSummary: 'SUMMARYBODY engineer with site experience.',
        experiences: [
          ExperienceInfo.empty(id: 'x').copyWith(
            jobTitle: 'JOBBODY Site Engineer',
            companyName: 'Gulf Build',
          ),
        ],
        skills: [SkillInfo.empty(id: 's').copyWith(name: 'SKILLSBODY AutoCAD')],
      );

      final pdf = await const CvStudioPdfService().generate(
        profile: cv,
        layout: _sidebarLayout,
        compress: false,
      );
      final raw = latin1.decode(pdf.bytes);
      final text = _words(pdf.bytes);

      expect(pdf.sidebarUsed, isTrue);
      expect(pdf.pages, 1);
      expect(raw, contains('/Subtype/Image'), reason: 'the photo is embedded');
      expect(raw, contains('MediaBox[0 0 612 792]'), reason: 'Letter paper');
      // Header, then the details across the full width, then the sidebar,
      // the main column, and the declaration last.
      final order = [
        'Rakibul Islam',
        'Nationality: Bangladeshi',
        'Passport: A01234567',
        'SKILLSBODY',
        'SUMMARYBODY',
        'JOBBODY',
        'DECLARATIONBODY',
        'Dubai',
      ];
      final positions = [for (final marker in order) indexIn(text, marker)];
      expect(positions, [...positions]..sort());
    },
  );
}
