import 'dart:convert';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_section.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:flutter_test/flutter_test.dart';

CvProfile _cv({List<SectionConfig>? sectionLayout}) =>
    CvProfile.empty().copyWith(
      id: 'cv',
      customSections: const [CustomSection(id: 'custom-a', title: 'Awards')],
      sectionLayout: sectionLayout,
    );

List<String> _ids(List<CvSection> sections) => [
  for (final section in sections) section.config.id,
];

void main() {
  group('CvLayout JSON', () {
    test('survives a round trip through JSON text', () {
      const layout = CvLayout(
        accent: 0x1F3A5F,
        heading: StudioHeading.leftBar,
        density: StudioDensity.compact,
        header: StudioHeader.banner,
        columns: StudioColumns.sidebarRight,
        sidebar: ['skills', 'languages'],
        main: ['summary', 'experience'],
        skills: StudioSkills.chips,
      );

      final decoded = jsonDecode(jsonEncode(layout.toJson()));

      expect(CvLayout.tryParse(decoded), layout);
      expect((decoded as Map)['schemaVersion'], CvLayout.schemaVersion);
      expect((decoded['theme'] as Map)['accent'], '#1F3A5F');
    });

    test('unknown values fall back to the defaults instead of failing', () {
      final layout = CvLayout.tryParse({
        'schemaVersion': 1,
        'theme': {'accent': 'blue', 'heading': 'sparkles', 'density': 7},
        'header': null,
        'columns': 'threeColumns',
        'sidebar': 'skills',
        'main': ['summary', 3, '', 'summary', 'experience'],
        'skills': 'bars',
        'somethingNew': true,
      });

      expect(
        layout,
        const CvLayout(main: ['summary', 'experience']),
      );
    });

    test('refuses what is not a layout, or comes from a newer schema', () {
      expect(CvLayout.tryParse(null), isNull);
      expect(CvLayout.tryParse('layout'), isNull);
      expect(
        CvLayout.tryParse({'schemaVersion': CvLayout.schemaVersion + 1}),
        isNull,
      );
      // No version at all reads as the current one.
      expect(CvLayout.tryParse(<String, Object?>{}), const CvLayout());
    });

    test('reads an accent with or without "#", and nothing else', () {
      expect(CvLayout.parseAccent('#1f3a5f'), 0x1F3A5F);
      expect(CvLayout.parseAccent('1F3A5F'), 0x1F3A5F);
      expect(CvLayout.parseAccent('#FFF'), isNull);
      expect(CvLayout.parseAccent('#GGGGGG'), isNull);
      expect(CvLayout.parseAccent(0x1F3A5F), isNull);
    });

    test('knows when text on the accent must be dark', () {
      expect(const CvLayout(accent: 0xFFE082).accentIsLight, isTrue);
      expect(const CvLayout(accent: 0x1F3A5F).accentIsLight, isFalse);
    });

    test('has a starting layout for every standard design', () {
      for (final template in CvTemplate.values) {
        final layout = CvLayout.fromTemplate(template);
        expect(layout.hasSidebar, isFalse, reason: template.name);
        expect(CvLayout.tryParse(layout.toJson()), layout);
      }
    });
  });

  group('CvLayout.place', () {
    test('one column: listed sections first, the rest in the CV order', () {
      final placement = const CvLayout(
        main: ['experience', 'skills'],
        sidebar: ['languages'],
      ).place(_cv().visibleSections);

      expect(placement.sidebar, isEmpty);
      expect(_ids(placement.main), [
        'experience',
        'skills',
        'summary',
        'objective',
        'education',
        'projects',
        'training',
        'languages',
        'custom-a',
      ]);
    });

    test('sidebar takes its sections; every section is placed once', () {
      final placement = const CvLayout(
        columns: StudioColumns.sidebarLeft,
        sidebar: ['skills', 'custom-a', 'languages'],
        main: ['summary', 'skills', 'experience'],
      ).place(_cv().visibleSections);

      expect(_ids(placement.sidebar), ['skills', 'custom-a', 'languages']);
      expect(_ids(placement.main), [
        'summary',
        'experience',
        'objective',
        'education',
        'projects',
        'training',
      ]);
    });

    test('long sections and unknown ids never land in the sidebar', () {
      final placement = const CvLayout(
        columns: StudioColumns.sidebarRight,
        sidebar: ['experience', 'projects', 'summary', 'ghost', 'skills'],
      ).place(_cv().visibleSections);

      expect(_ids(placement.sidebar), ['skills']);
      expect(
        _ids(placement.main),
        containsAll(<String>['experience', 'projects', 'summary']),
      );
      expect(_ids(placement.main), isNot(contains('ghost')));
    });

    test('a section hidden in the CV is placed nowhere', () {
      final cv = _cv(
        sectionLayout: [
          SectionConfig.builtIn(CvSectionKind.skills, visible: false),
        ],
      );
      final placement = const CvLayout(
        columns: StudioColumns.sidebarLeft,
        sidebar: ['skills', 'languages'],
        main: ['skills'],
      ).place(cv.visibleSections);

      expect(_ids(placement.sidebar), ['languages']);
      expect(_ids(placement.main), isNot(contains('skills')));
    });
  });
}
