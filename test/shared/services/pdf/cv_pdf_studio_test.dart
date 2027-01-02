import 'dart:convert';
import 'dart:typed_data';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_section.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/education_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/language_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/skill_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/training_info.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/shared/services/pdf/cv_studio_pdf_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pdf_text.dart';

/// A CV whose sections each carry a word found nowhere else, so the order of
/// the exported text can be read. [jobs] experience entries, each with three
/// bullets: 2 fit one page, 30 need several.
CvProfile _cv({int jobs = 2, int skills = 3}) {
  return CvProfile.empty().copyWith(
    id: 'cv',
    title: 'Studio CV',
    personalInfo: const PersonalInfo(
      fullName: 'Nusrat Jahan',
      desiredRole: 'Staff Nurse',
      email: 'nusrat@email.com',
      phone: '01812345678',
      address: 'Dhaka',
    ),
    professionalSummary: 'SUMMARYBODY nurse with ward experience.',
    education: [
      EducationInfo.empty(id: 'e').copyWith(
        degree: 'EDUCATIONBODY BSc Nursing',
        institution: 'Dhaka Nursing College',
      ),
    ],
    experiences: [
      for (var i = 0; i < jobs; i++)
        ExperienceInfo.empty(id: 'x$i').copyWith(
          jobTitle: 'JOB${i.toString().padLeft(2, '0')} Staff Nurse',
          companyName: 'City Hospital',
          highlights: const [
            'Monitored vital signs for a twelve-bed medical ward.',
            'Gave medicines on time and recorded every dose.',
            'Trained new nurses in handover and infection control.',
          ],
        ),
    ],
    skills: [
      for (var i = 0; i < skills; i++)
        SkillInfo.empty(
          id: 's$i',
        ).copyWith(name: i == 0 ? 'SKILLSBODY Patient Care' : 'Skill $i'),
    ],
    trainings: [
      TrainingInfo.empty(id: 't').copyWith(title: 'TRAININGBODY BLS'),
    ],
    languages: [
      LanguageInfo.empty(id: 'l').copyWith(name: 'LANGUAGESBODY Bangla'),
    ],
  );
}

/// The words of [pdf] in drawing order (see `pdfText`).
String _words(Uint8List pdf) {
  final content = latin1.decode(pdf);
  return [
    for (final match in RegExp(r'\[\((.*?)\)\]TJ').allMatches(content))
      match
          .group(1)!
          .replaceAll(r'\(', '(')
          .replaceAll(r'\)', ')')
          .replaceAll(r'\\', r'\'),
  ].join(' ');
}

/// The words of each page of [pdf], in page order.
List<String> _pages(Uint8List pdf) {
  final content = latin1.decode(pdf);
  return [
    for (final stream in RegExp(
      r'stream\r?\n(.*?)endstream',
      dotAll: true,
    ).allMatches(content))
      if (stream.group(1)!.contains(']TJ'))
        _words(Uint8List.fromList(latin1.encode(stream.group(1)!))),
  ];
}

Future<(StudioPdf, String)> _export(CvProfile cv, CvLayout layout) async {
  final pdf = await const CvStudioPdfService().generate(
    profile: cv,
    layout: layout,
    compress: false,
  );
  return (pdf, _words(pdf.bytes));
}

void _expectInOrder(String text, List<String> markers) {
  final positions = [for (final marker in markers) indexIn(text, marker)];
  expect(positions, [...positions]..sort(), reason: 'order of $markers');
}

void main() {
  test('one column prints the sections in the layout order', () async {
    final (pdf, text) = await _export(
      _cv(),
      const CvLayout(
        header: StudioHeader.banner,
        heading: StudioHeading.filled,
        main: ['skills', 'experience', 'summary'],
      ),
    );

    expect(pdf.sidebarUsed, isFalse);
    expect(pdf.pages, 1);
    _expectInOrder(text, [
      'Nusrat Jahan',
      'SKILLSBODY',
      'JOB00',
      'JOB01',
      'SUMMARYBODY',
      'EDUCATIONBODY',
      'TRAININGBODY',
      'LANGUAGESBODY',
    ]);
  });

  test('every heading, header, density and skills style exports', () async {
    for (final heading in StudioHeading.values) {
      for (final header in StudioHeader.values) {
        final (pdf, text) = await _export(
          _cv(),
          CvLayout(
            accent: 0xFFE082,
            heading: heading,
            header: header,
            density:
                StudioDensity.values[heading.index %
                    StudioDensity.values.length],
            skills: StudioSkills.values[header.index],
          ),
        );
        expect(pdf.pages, 1, reason: '${heading.name} ${header.name}');
        expect(text, contains('SKILLSBODY'));
        expect(text.toLowerCase(), contains('experience'));
      }
    }
  });

  test('a left sidebar is read first, as one block, then the main column', () async {
    final (pdf, text) = await _export(
      _cv(),
      const CvLayout(
        columns: StudioColumns.sidebarLeft,
        sidebar: ['skills', 'languages'],
        skills: StudioSkills.list,
      ),
    );

    expect(pdf.sidebarUsed, isTrue);
    expect(pdf.pages, 1);
    _expectInOrder(text, [
      'Nusrat Jahan',
      'SKILLSBODY',
      'LANGUAGESBODY',
      'SUMMARYBODY',
      'EDUCATIONBODY',
      'JOB00',
      'JOB01',
      'TRAININGBODY',
    ]);
    expect(text, contains('- SKILLSBODY'));
  });

  test('a right sidebar is read after the main column beside it', () async {
    final (pdf, text) = await _export(
      _cv(),
      const CvLayout(
        columns: StudioColumns.sidebarRight,
        sidebar: ['skills', 'languages'],
        skills: StudioSkills.chips,
      ),
    );

    expect(pdf.sidebarUsed, isTrue);
    _expectInOrder(text, [
      'SUMMARYBODY',
      'JOB01',
      'TRAININGBODY',
      'SKILLSBODY',
      'LANGUAGESBODY',
    ]);
  });

  test(
    'a long CV keeps the sidebar on page 1 and never mixes the columns',
    () async {
      final (pdf, text) = await _export(
        _cv(jobs: 30),
        const CvLayout(
          columns: StudioColumns.sidebarLeft,
          sidebar: ['skills', 'languages'],
        ),
      );

      expect(pdf.sidebarUsed, isTrue);
      expect(pdf.pages, greaterThan(1));
      // Page 1 holds the header, the whole sidebar and the start of the main
      // column; no later page has sidebar text.
      final pages = _pages(pdf.bytes);
      expect(pages, hasLength(pdf.pages));
      expect(pages.first, contains('Nusrat Jahan'));
      expect(pages.first, contains('SKILLSBODY'));
      expect(pages.first, contains('LANGUAGESBODY'));
      expect(pages.first, contains('JOB00'));
      for (final page in pages.skip(1)) {
        expect(page, isNot(contains('SKILLSBODY')));
        expect(page, isNot(contains('LANGUAGESBODY')));
      }
      // The sidebar comes out whole, before any of the main column, and the
      // thirty jobs follow in order without sidebar text between them.
      _expectInOrder(text, [
        'SKILLSBODY',
        'LANGUAGESBODY',
        'SUMMARYBODY',
        for (var i = 0; i < 30; i++) 'JOB${i.toString().padLeft(2, '0')}',
        'TRAININGBODY',
      ]);
      expect('SKILLSBODY'.allMatches(text), hasLength(1));
      expect('LANGUAGESBODY'.allMatches(text), hasLength(1));
    },
  );

  test('a sidebar taller than a page falls back to one column', () async {
    final (pdf, text) = await _export(
      _cv(skills: 150),
      const CvLayout(
        columns: StudioColumns.sidebarLeft,
        sidebar: ['skills'],
        skills: StudioSkills.list,
      ),
    );

    expect(pdf.sidebarUsed, isFalse);
    expect(pdf.pages, greaterThan(1));
    expect(text, contains('SKILLSBODY'));
    expect(text, contains('Skill 149'));
    expect(text, contains('JOB01'));
  });

  test('a hidden section is not printed, even when the layout lists it', () async {
    final cv = _cv().copyWith(
      sectionLayout: [
        SectionConfig.builtIn(CvSectionKind.languages, visible: false),
      ],
    );
    final (_, text) = await _export(
      cv,
      const CvLayout(
        columns: StudioColumns.sidebarLeft,
        sidebar: ['languages', 'skills'],
      ),
    );

    expect(text, isNot(contains('LANGUAGESBODY')));
    expect(text, contains('SKILLSBODY'));
  });

  test('an empty CV still exports, with the usual note', () async {
    final (pdf, text) = await _export(
      CvProfile.empty().copyWith(id: 'empty'),
      const CvLayout(columns: StudioColumns.sidebarLeft, sidebar: ['skills']),
    );

    expect(pdf.pages, 1);
    expect(text, contains('still empty'));
  });
}
