import 'dart:convert';
import 'dart:typed_data';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/skill_info.dart';
import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/features/design_studio/studio_gate.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_exporter.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';

import '../../../helpers/memory_cv_layout_repository.dart';

/// Skills go in the side column, which is drawn before the main column: the
/// reverse of the standard designs, where the summary comes first.
const _sideColumn = CvLayout(
  columns: StudioColumns.sidebarLeft,
  sidebar: ['skills'],
);

final _cv = CvProfile.empty().copyWith(
  id: 'cv-1',
  title: 'Nurse CV',
  personalInfo: const PersonalInfo(
    fullName: 'Nusrat Jahan',
    desiredRole: 'Staff Nurse',
    email: 'nusrat@email.com',
  ),
  professionalSummary: 'SUMMARYBODY nurse with ward experience.',
  experiences: [
    ExperienceInfo.empty(id: 'x').copyWith(
      jobTitle: 'Staff Nurse',
      companyName: 'City Hospital',
      highlights: const ['Monitored vital signs for a twelve-bed ward.'],
    ),
  ],
  skills: [SkillInfo.empty(id: 's').copyWith(name: 'SKILLSBODY Patient Care')],
);

String _text(Uint8List bytes) => [
  for (final match in RegExp(
    r'\[\((.*?)\)\]TJ',
  ).allMatches(latin1.decode(bytes)))
    match.group(1)!,
].join(' ');

bool _skillsFirst(Uint8List bytes) {
  final text = _text(bytes);
  return text.indexOf('SKILLSBODY') < text.indexOf('SUMMARYBODY');
}

ProviderContainer _container(
  MemoryCvLayoutRepository layouts, {
  bool studio = true,
}) {
  final container = ProviderContainer(
    overrides: [
      cvLayoutRepositoryProvider.overrideWithValue(layouts),
      studioAvailableProvider.overrideWithValue(studio),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a CV with no layout is printed exactly as the standard export '
      'prints it', () async {
    final container = _container(MemoryCvLayoutRepository());

    final bytes = await container
        .read(cvPdfExporterProvider)
        .generate(profile: _cv, compress: false);
    final standard = await const CvPdfService().generateCvPdf(
      profile: _cv,
      compress: false,
    );

    expect(_text(bytes), _text(standard));
    expect(_skillsFirst(bytes), isFalse);
  });

  test('a CV with a layout is printed with it, at the page size asked '
      'for', () async {
    final container = _container(
      MemoryCvLayoutRepository({'cv-1': _sideColumn}),
    );

    final bytes = await container
        .read(cvPdfExporterProvider)
        .generate(
          profile: _cv,
          pageFormat: PdfPageFormat.letter,
          compress: false,
        );

    expect(_skillsFirst(bytes), isTrue);
    // US Letter is 612 x 792 points; the CV's own size is A4.
    expect(
      latin1.decode(bytes),
      matches(RegExp(r'/MediaBox\s*\[\s*0 0 612(\.0+)? 792(\.0+)?\s*\]')),
    );
  });

  test('with Studio off, a stored layout is ignored and the standard design '
      'is printed', () async {
    final container = _container(
      MemoryCvLayoutRepository({'cv-1': _sideColumn}),
      studio: false,
    );

    final bytes = await container
        .read(cvPdfExporterProvider)
        .generate(profile: _cv, compress: false);

    expect(_skillsFirst(bytes), isFalse);
    expect(await container.read(cvLayoutProvider('cv-1').future), isNull);
  });

  test('cvLayoutProvider gives the new layout once it is invalidated', () async {
    final layouts = MemoryCvLayoutRepository();
    final container = _container(layouts);
    final subscription = container.listen(cvLayoutProvider('cv-1'), (_, _) {});
    addTearDown(subscription.close);

    expect(await container.read(cvLayoutProvider('cv-1').future), isNull);

    await layouts.saveLayout('cv-1', _sideColumn);
    container.invalidate(cvLayoutProvider('cv-1'));

    expect(await container.read(cvLayoutProvider('cv-1').future), _sideColumn);
  });

  test('render says when the side column was too long to print', () async {
    final tall = _cv.copyWith(
      skills: [
        for (var i = 0; i < 150; i++)
          SkillInfo.empty(id: 's$i').copyWith(name: 'Skill number $i'),
      ],
    );
    final layouts = MemoryCvLayoutRepository({
      'cv-1': _sideColumn.copyWith(skills: StudioSkills.list),
    });
    final exporter = _container(layouts).read(cvPdfExporterProvider);

    expect((await exporter.render(profile: tall)).sideColumnDropped, isTrue);
    expect((await exporter.render(profile: _cv)).sideColumnDropped, isFalse);

    await layouts.deleteLayout('cv-1');
    expect((await exporter.render(profile: tall)).sideColumnDropped, isFalse);
  });
}
