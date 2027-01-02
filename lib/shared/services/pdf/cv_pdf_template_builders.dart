import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_section.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/education_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/project_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/training_info.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_market_blocks.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_text.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// The five templates. One instance builds one document: [extras] carries
/// what the templates share, including [CvPdfText], which draws every piece
/// of CV text (and shapes Bangla).
final class CvPdfTemplateBuilders {
  const CvPdfTemplateBuilders([this.extras = const CvPdfContext()]);

  final CvPdfContext extras;

  CvPdfText get _text => extras.text;

  /// The built-in Helvetica has no glyph for typographic bullets, so a pasted
  /// or typed "•" would print as an empty box. Draw them as the "-" the
  /// experience bullets already use.
  static String pdfSafeText(String value) =>
      value.replaceAll(RegExp(r'[•‣▪●◦]'), '-');

  pw.MultiPage buildClassic({
    required CvProfile profile,
    required PdfPageFormat pageFormat,
  }) {
    return pw.MultiPage(
      pageTheme: pageTheme(pageFormat, extras),
      footer: pageFooter,
      build: (context) => [
        CvPdfMarketBlocks.headerWithPhoto(profile, _classicHeader(profile)),
        pw.SizedBox(height: 18),
        ...CvPdfMarketBlocks.details(
          profile,
          text: _text,
          sectionTitleBuilder: _classicSectionTitle,
        ),
        ..._orderedSections(
          profile,
          sectionTitleBuilder: (title) => _classicSectionTitle(title),
        ),
        ...CvPdfMarketBlocks.declaration(profile, extras),
      ],
    );
  }

  pw.MultiPage buildModern({
    required CvProfile profile,
    required PdfPageFormat pageFormat,
  }) {
    return pw.MultiPage(
      pageTheme: pageTheme(pageFormat, extras),
      footer: pageFooter,
      build: (context) => [
        CvPdfMarketBlocks.headerWithPhoto(profile, _modernHeader(profile)),
        pw.SizedBox(height: 18),
        ...CvPdfMarketBlocks.details(
          profile,
          text: _text,
          sectionTitleBuilder: _modernSectionTitle,
        ),
        ..._orderedSections(
          profile,
          sectionTitleBuilder: (title) => _modernSectionTitle(title),
        ),
        ...CvPdfMarketBlocks.declaration(profile, extras),
      ],
    );
  }

  pw.MultiPage buildMinimal({
    required CvProfile profile,
    required PdfPageFormat pageFormat,
  }) {
    return pw.MultiPage(
      pageTheme: pageTheme(pageFormat, extras),
      footer: pageFooter,
      build: (context) => [
        CvPdfMarketBlocks.headerWithPhoto(profile, _minimalHeader(profile)),
        pw.SizedBox(height: 18),
        ...CvPdfMarketBlocks.details(
          profile,
          text: _text,
          sectionTitleBuilder: _minimalSectionTitle,
        ),
        ..._orderedSections(
          profile,
          sectionTitleBuilder: (title) => _minimalSectionTitle(title),
        ),
        ...CvPdfMarketBlocks.declaration(profile, extras),
      ],
    );
  }

  pw.MultiPage buildProfessional({
    required CvProfile profile,
    required PdfPageFormat pageFormat,
  }) {
    return pw.MultiPage(
      pageTheme: pageTheme(pageFormat, extras),
      footer: pageFooter,
      build: (context) => [
        CvPdfMarketBlocks.headerWithPhoto(
          profile,
          _professionalHeader(profile),
        ),
        pw.SizedBox(height: 18),
        ...CvPdfMarketBlocks.details(
          profile,
          text: _text,
          sectionTitleBuilder: _professionalSectionTitle,
        ),
        ..._orderedSections(
          profile,
          sectionTitleBuilder: (title) => _professionalSectionTitle(title),
        ),
        ...CvPdfMarketBlocks.declaration(profile, extras),
      ],
    );
  }

  pw.MultiPage buildFresher({
    required CvProfile profile,
    required PdfPageFormat pageFormat,
  }) {
    return pw.MultiPage(
      pageTheme: pageTheme(pageFormat, extras),
      footer: pageFooter,
      build: (context) => [
        CvPdfMarketBlocks.headerWithPhoto(profile, _fresherHeader(profile)),
        pw.SizedBox(height: 18),
        ...CvPdfMarketBlocks.details(
          profile,
          text: _text,
          sectionTitleBuilder: _fresherSectionTitle,
        ),
        // Freshers lead with education and projects by default; that order is
        // the Fresher template's default section layout (see CvSectionLayout).
        ..._orderedSections(
          profile,
          sectionTitleBuilder: (title) => _fresherSectionTitle(title),
        ),
        ...CvPdfMarketBlocks.declaration(profile, extras),
      ],
    );
  }

  /// The page setup every design shares. [margin] lets the Europe design
  /// tighten it when a CV would run past two pages.
  static pw.PageTheme pageTheme(
    PdfPageFormat pageFormat,
    CvPdfContext extras, {
    pw.EdgeInsets margin = const pw.EdgeInsets.fromLTRB(30, 28, 30, 28),
  }) {
    return pw.PageTheme(
      pageFormat: pageFormat,
      margin: margin,
      theme: pw.ThemeData.withFont(
        base: pw.Font.helvetica(),
        bold: pw.Font.helveticaBold(),
        italic: pw.Font.helveticaOblique(),
        boldItalic: pw.Font.helveticaBoldOblique(),
        // Bangla (and anything else Helvetica cannot draw) falls back to Noto
        // Sans Bengali instead of disappearing or printing as boxes.
        fontFallback: extras.fallbackFonts,
      ),
    );
  }

  /// "Page 1 of 2", bottom right.
  static pw.Widget pageFooter(pw.Context context) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text(
        'Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
      ),
    );
  }

  pw.Widget _classicHeader(CvProfile profile) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _text(
          profile.displayName,
          style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 24),
        ),
        pw.SizedBox(height: 5),
        _text(
          profile.displayRole,
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey800),
        ),
        pw.SizedBox(height: 10),
        _contactWrap(profile),
        pw.SizedBox(height: 14),
        pw.Divider(thickness: 1.1, color: PdfColors.black),
      ],
    );
  }

  pw.Widget _modernHeader(CvProfile profile) {
    return pw.Column(
      children: [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(18),
          color: PdfColors.grey900,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _text(
                profile.displayName,
                style: pw.TextStyle(
                  font: pw.Font.helveticaBold(),
                  fontSize: 24,
                  color: PdfColors.white,
                ),
              ),
              pw.SizedBox(height: 6),
              _text(
                profile.displayRole,
                style: const pw.TextStyle(fontSize: 12, color: PdfColors.white),
              ),
            ],
          ),
        ),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey400),
          ),
          child: _contactWrap(profile),
        ),
      ],
    );
  }

  pw.Widget _minimalHeader(CvProfile profile) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        _text(
          profile.displayName,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 23),
        ),
        pw.SizedBox(height: 5),
        _text(
          profile.displayRole,
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey800),
        ),
        pw.SizedBox(height: 10),
        pw.Center(
          child: _contactWrap(profile, alignment: pw.WrapAlignment.center),
        ),
        pw.SizedBox(height: 14),
        pw.Divider(thickness: 0.9, color: PdfColors.grey700),
      ],
    );
  }

  pw.Widget _professionalHeader(CvProfile profile) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _text(
          profile.displayName,
          style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 22),
        ),
        pw.SizedBox(height: 5),
        _text(
          profile.displayRole.toUpperCase(),
          style: const pw.TextStyle(
            fontSize: 11,
            color: PdfColors.grey800,
            letterSpacing: 1.4,
          ),
        ),
        pw.SizedBox(height: 12),
        _contactWrap(profile),
        pw.SizedBox(height: 12),
        pw.Container(height: 1.6, color: PdfColors.grey900),
      ],
    );
  }

  pw.Widget _fresherHeader(CvProfile profile) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _text(
          profile.displayName,
          style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 23),
        ),
        pw.SizedBox(height: 5),
        _text(
          profile.displayRole,
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey800),
        ),
        pw.SizedBox(height: 10),
        _contactWrap(profile),
        pw.SizedBox(height: 14),
        pw.Divider(thickness: 0.9, color: PdfColors.grey600),
      ],
    );
  }

  pw.Widget _classicSectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _text(
            title.toUpperCase(),
            style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 11),
          ),
          pw.SizedBox(height: 4),
          pw.Container(height: 0.8, color: PdfColors.grey700),
        ],
      ),
    );
  }

  pw.Widget _modernSectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        color: PdfColors.grey900,
        child: _text(
          title,
          style: pw.TextStyle(
            font: pw.Font.helveticaBold(),
            fontSize: 11,
            color: PdfColors.white,
          ),
        ),
      ),
    );
  }

  pw.Widget _minimalSectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: _text(
        title.toUpperCase(),
        style: pw.TextStyle(
          font: pw.Font.helveticaBold(),
          fontSize: 10,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  pw.Widget _professionalSectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 2, bottom: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _text(
            title.toUpperCase(),
            style: pw.TextStyle(
              font: pw.Font.helveticaBold(),
              fontSize: 11,
              letterSpacing: 1,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Container(height: 1, color: PdfColors.grey900),
        ],
      ),
    );
  }

  pw.Widget _fresherSectionTitle(String title) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _text(
            title.toUpperCase(),
            style: pw.TextStyle(
              font: pw.Font.helveticaBold(),
              fontSize: 10.5,
              letterSpacing: 1,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Container(height: 0.8, color: PdfColors.grey500),
        ],
      ),
    );
  }

  /// Every section in the CV's layout order (the user's, or the template's
  /// default), skipping hidden ones and printing renamed titles. One walk for
  /// all five templates, so they can never disagree about order. The output is
  /// a single column in that order, which keeps it ATS-safe.
  List<pw.Widget> _orderedSections(
    CvProfile profile, {
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    final widgets = <pw.Widget>[
      for (final section in profile.visibleSections)
        ...sectionWidgets(
          profile,
          section,
          sectionTitleBuilder: sectionTitleBuilder,
        ),
    ];
    _ensureNotEmpty(widgets);
    return widgets;
  }

  /// One section's widgets (title, content, closing gap), or nothing when the
  /// section has no content. Every design draws its sections through this,
  /// Design Studio included.
  List<pw.Widget> sectionWidgets(
    CvProfile profile,
    CvSection section, {
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    final widgets = <pw.Widget>[];
    final title = section.titleOr(defaultSectionTitle(section.kind));
    switch (section.kind) {
      case CvSectionKind.summary:
        _appendSimpleSection(
          widgets,
          title: title,
          content: profile.professionalSummary,
          sectionTitleBuilder: sectionTitleBuilder,
        );
      case CvSectionKind.objective:
        _appendSimpleSection(
          widgets,
          title: title,
          content: profile.careerObjective,
          sectionTitleBuilder: sectionTitleBuilder,
        );
      case CvSectionKind.education:
        _appendEducationSection(
          widgets,
          profile.education,
          title: title,
          sectionTitleBuilder: sectionTitleBuilder,
        );
      case CvSectionKind.experience:
        _appendExperienceSection(
          widgets,
          profile.experiences,
          title: title,
          sectionTitleBuilder: sectionTitleBuilder,
        );
      case CvSectionKind.skills:
        _appendSkillsSection(
          widgets,
          profile,
          title: title,
          sectionTitleBuilder: sectionTitleBuilder,
        );
      case CvSectionKind.projects:
        _appendProjectsSection(
          widgets,
          profile.projects,
          title: title,
          sectionTitleBuilder: sectionTitleBuilder,
        );
      case CvSectionKind.training:
        _appendTrainingSection(
          widgets,
          profile.trainings,
          title: title,
          sectionTitleBuilder: sectionTitleBuilder,
        );
      case CvSectionKind.languages:
        _appendLanguagesSection(
          widgets,
          profile,
          title: title,
          sectionTitleBuilder: sectionTitleBuilder,
        );
      case CvSectionKind.custom:
        _appendCustomSection(
          widgets,
          section.custom,
          title: title,
          sectionTitleBuilder: sectionTitleBuilder,
        );
    }
    return widgets;
  }

  /// What a section is called in the PDF unless the user renamed it.
  static String defaultSectionTitle(CvSectionKind kind) => switch (kind) {
    CvSectionKind.summary => 'Professional Summary',
    CvSectionKind.objective => 'Career Objective',
    CvSectionKind.education => 'Education',
    CvSectionKind.experience => 'Experience',
    CvSectionKind.skills => 'Skills',
    CvSectionKind.projects => 'Projects',
    CvSectionKind.training => 'Training / Certifications',
    CvSectionKind.languages => 'Languages',
    CvSectionKind.custom => 'Additional',
  };

  /// A user-made section, in either layout. Nothing is printed for a section
  /// with no text in it (the same rule as the built-in ones).
  void _appendCustomSection(
    List<pw.Widget> widgets,
    CustomSection? section, {
    required String title,
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    if (section == null || !section.hasContent) {
      return;
    }

    widgets.add(sectionTitleBuilder(pdfSafeText(title)));
    switch (section.layout) {
      case CustomSectionLayout.titledRows:
        for (final item in section.filledItems) {
          widgets.add(
            _entryBlock(
              title: pdfSafeText(item.title),
              subtitle: '',
              meta: '',
              description: item.description,
            ),
          );
        }
      case CustomSectionLayout.bullets:
        widgets.add(
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 10),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (final item in section.filledItems)
                  pw.Padding(
                    padding: const pw.EdgeInsets.only(top: 4),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        _text('- ', style: const pw.TextStyle(fontSize: 10.4)),
                        pw.Expanded(
                          child: _text(
                            pdfSafeText(item.bulletText),
                            style: const pw.TextStyle(
                              fontSize: 10.4,
                              lineSpacing: 2.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
    }
    widgets.add(pw.SizedBox(height: 14));
  }

  void _ensureNotEmpty(List<pw.Widget> widgets) {
    if (widgets.isNotEmpty) {
      return;
    }

    widgets.add(
      _text(
        'This CV draft is still empty. Complete the builder before exporting.',
        style: const pw.TextStyle(fontSize: 11),
      ),
    );
  }

  void _appendSimpleSection(
    List<pw.Widget> widgets, {
    required String title,
    required String content,
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    final text = content.trim();
    if (text.isEmpty) {
      return;
    }

    widgets.add(sectionTitleBuilder(pdfSafeText(title)));
    widgets.add(
      _text(text, style: const pw.TextStyle(fontSize: 10.8, lineSpacing: 3)),
    );
    widgets.add(pw.SizedBox(height: 14));
  }

  void _appendEducationSection(
    List<pw.Widget> widgets,
    List<EducationInfo> items, {
    required String title,
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    if (items.isEmpty) {
      return;
    }

    widgets.add(sectionTitleBuilder(pdfSafeText(title)));
    for (final item in items) {
      widgets.add(
        _entryBlock(
          title: item.degree,
          subtitle: item.institution,
          meta: _joinNonEmpty([
            item.fieldOfStudy,
            item.location,
            item.isOngoing
                ? _joinNonEmpty([item.startYear, 'Present'], separator: ' - ')
                : _joinNonEmpty([
                    item.startYear,
                    item.endYear,
                  ], separator: ' - '),
          ]),
          description: item.result,
        ),
      );
    }
    widgets.add(pw.SizedBox(height: 14));
  }

  void _appendExperienceSection(
    List<pw.Widget> widgets,
    List<ExperienceInfo> items, {
    required String title,
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    if (items.isEmpty) {
      return;
    }

    widgets.add(sectionTitleBuilder(pdfSafeText(title)));
    for (final item in items) {
      widgets.add(
        _entryBlock(
          title: item.jobTitle,
          subtitle: item.companyName,
          meta: _joinNonEmpty([
            item.location,
            item.isCurrentRole
                ? _joinNonEmpty([item.startDate, 'Present'], separator: ' - ')
                : _joinNonEmpty([
                    item.startDate,
                    item.endDate,
                  ], separator: ' - '),
          ]),
          bullets: item.highlights,
        ),
      );
    }
    widgets.add(pw.SizedBox(height: 14));
  }

  void _appendSkillsSection(
    List<pw.Widget> widgets,
    CvProfile profile, {
    required String title,
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    if (profile.skills.isEmpty) {
      return;
    }

    final skillText = profile.skills
        .map(
          (item) => item.level.trim().isEmpty
              ? item.name.trim()
              : '${item.name.trim()} (${item.level.trim()})',
        )
        .where((item) => item.isNotEmpty)
        .join(' | ');

    if (skillText.isEmpty) {
      return;
    }

    widgets.add(sectionTitleBuilder(pdfSafeText(title)));
    widgets.add(
      _text(
        skillText,
        style: const pw.TextStyle(fontSize: 10.8, lineSpacing: 3),
      ),
    );
    widgets.add(pw.SizedBox(height: 14));
  }

  void _appendProjectsSection(
    List<pw.Widget> widgets,
    List<ProjectInfo> items, {
    required String title,
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    if (items.isEmpty) {
      return;
    }

    widgets.add(sectionTitleBuilder(pdfSafeText(title)));
    for (final item in items) {
      widgets.add(
        _entryBlock(
          title: item.title,
          subtitle: item.role,
          meta: item.link,
          description: item.description,
          bullets: item.technologies.isEmpty
              ? const []
              : ['Technologies: ${item.technologies.join(', ')}'],
        ),
      );
    }
    widgets.add(pw.SizedBox(height: 14));
  }

  void _appendTrainingSection(
    List<pw.Widget> widgets,
    List<TrainingInfo> items, {
    required String title,
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    if (items.isEmpty) {
      return;
    }

    widgets.add(sectionTitleBuilder(pdfSafeText(title)));
    for (final item in items) {
      widgets.add(
        _entryBlock(
          title: item.title,
          subtitle: item.organization,
          meta: item.completionYear,
          description: item.details,
        ),
      );
    }
    widgets.add(pw.SizedBox(height: 14));
  }

  void _appendLanguagesSection(
    List<pw.Widget> widgets,
    CvProfile profile, {
    required String title,
    required pw.Widget Function(String title) sectionTitleBuilder,
  }) {
    if (profile.languages.isEmpty) {
      return;
    }

    final languageText = profile.languages
        .map(
          (item) =>
              _joinNonEmpty([item.name, item.proficiency], separator: ' - '),
        )
        .where((item) => item.isNotEmpty)
        .join(' | ');

    if (languageText.isEmpty) {
      return;
    }

    widgets.add(sectionTitleBuilder(pdfSafeText(title)));
    widgets.add(
      _text(
        languageText,
        style: const pw.TextStyle(fontSize: 10.8, lineSpacing: 3),
      ),
    );
    widgets.add(pw.SizedBox(height: 14));
  }

  pw.Widget _entryBlock({
    required String title,
    required String subtitle,
    required String meta,
    String description = '',
    List<String> bullets = const [],
  }) {
    final cleanedBullets = bullets
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 10),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (title.trim().isNotEmpty)
            _text(
              title.trim(),
              style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 11),
            ),
          if (subtitle.trim().isNotEmpty) ...[
            pw.SizedBox(height: 2),
            _text(subtitle.trim(), style: const pw.TextStyle(fontSize: 10.6)),
          ],
          if (meta.trim().isNotEmpty) ...[
            pw.SizedBox(height: 2),
            _text(
              meta.trim(),
              style: const pw.TextStyle(
                fontSize: 9.5,
                color: PdfColors.grey700,
              ),
            ),
          ],
          if (description.trim().isNotEmpty) ...[
            pw.SizedBox(height: 5),
            _text(
              pdfSafeText(description.trim()),
              style: const pw.TextStyle(fontSize: 10.4, lineSpacing: 2.5),
            ),
          ],
          for (final bullet in cleanedBullets)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 4),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  _text('- ', style: const pw.TextStyle(fontSize: 10.4)),
                  pw.Expanded(
                    child: _text(
                      bullet,
                      style: const pw.TextStyle(
                        fontSize: 10.4,
                        lineSpacing: 2.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _contactWrap(
    CvProfile profile, {
    pw.WrapAlignment alignment = pw.WrapAlignment.start,
  }) {
    final values = [
      profile.personalInfo.email,
      profile.personalInfo.phone,
      profile.personalInfo.address,
      profile.personalInfo.linkedInUrl,
      profile.personalInfo.portfolioUrl,
    ].map((item) => item.trim()).where((item) => item.isNotEmpty).toList();

    if (values.isEmpty) {
      return pw.SizedBox.shrink();
    }

    return pw.Wrap(
      alignment: alignment,
      spacing: 10,
      runSpacing: 6,
      children: [
        for (final value in values)
          _text(
            value,
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
          ),
      ],
    );
  }

  static String _joinNonEmpty(List<String> values, {String separator = ' | '}) {
    return values
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .join(separator);
  }
}
