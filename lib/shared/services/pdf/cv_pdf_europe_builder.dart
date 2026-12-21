import 'package:careermatebd/features/cv_builder/domain/entities/cefr_level.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_section.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/education_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/project_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/training_info.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_market_blocks.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_template_builders.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_text.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// The Europe design (Europass-style): the date, year or language on the left,
/// what it is about on the right. It prints only what the Europe style allows
/// (see `CvStyle.availableFields`): a photo, nationality and work permit under
/// the contact line, and languages with their CEFR level.
///
/// Every entry is a short header row followed by its bullets as separate
/// widgets, so a long role flows onto the next page instead of failing. With
/// [CvPdfContext.compact] it uses less space, which the service turns on when
/// a CV would run past two pages.
final class CvPdfEuropeBuilder {
  const CvPdfEuropeBuilder(this.extras);

  final CvPdfContext extras;

  CvPdfText get _text => extras.text;
  bool get _compact => extras.compact;

  // Type and spacing, in pt. The compact values trade air for length.
  double get _body => _compact ? 9.6 : 10.4;
  double get _gap => _compact ? 5 : 9;
  double get _sectionGap => _compact ? 7 : 13;
  double get _dateWidth => _compact ? 78 : 88;
  static const double _columnGap = 12;

  pw.MultiPage build({
    required CvProfile profile,
    required PdfPageFormat pageFormat,
  }) {
    return pw.MultiPage(
      pageTheme: CvPdfTemplateBuilders.pageTheme(
        pageFormat,
        extras,
        margin: _compact
            ? const pw.EdgeInsets.fromLTRB(28, 22, 28, 22)
            : const pw.EdgeInsets.fromLTRB(30, 28, 30, 28),
      ),
      footer: CvPdfTemplateBuilders.pageFooter,
      build: (context) => [
        CvPdfMarketBlocks.headerWithPhoto(profile, _header(profile)),
        pw.SizedBox(height: _sectionGap),
        ..._sections(profile),
        // Nothing for a Europe-style CV; a CV in another style that uses this
        // design still prints the declaration it switched on.
        ...CvPdfMarketBlocks.declaration(profile, extras),
      ],
    );
  }

  pw.Widget _header(CvProfile profile) {
    final personal = CvPdfMarketBlocks.detailEntries(profile);
    final contacts = [
      profile.personalInfo.email,
      profile.personalInfo.phone,
      profile.personalInfo.address,
      profile.personalInfo.linkedInUrl,
      profile.personalInfo.portfolioUrl,
    ].map((item) => item.trim()).where((item) => item.isNotEmpty).toList();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _text(
          profile.displayName,
          style: pw.TextStyle(font: pw.Font.helveticaBold(), fontSize: 22),
        ),
        pw.SizedBox(height: 4),
        _text(
          profile.displayRole,
          style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey800),
        ),
        if (contacts.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          pw.Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              for (final value in contacts)
                _text(
                  value,
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
            ],
          ),
        ],
        if (personal.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              for (final entry in personal)
                pw.RichText(
                  text: pw.TextSpan(
                    style: const pw.TextStyle(fontSize: 10),
                    children: [
                      _text.span(
                        '${entry.label}: ',
                        style: pw.TextStyle(
                          font: pw.Font.helveticaBold(),
                          fontSize: 10,
                        ),
                      ),
                      _text.span(
                        entry.value,
                        style: const pw.TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
        pw.SizedBox(height: 10),
        pw.Container(height: 2, color: PdfColors.grey800),
      ],
    );
  }

  pw.Widget _title(String title) {
    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: _compact ? 4 : 7),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Container(width: 3.2, height: 11, color: PdfColors.grey800),
          pw.SizedBox(width: 7),
          pw.Expanded(
            child: _text(
              title.toUpperCase(),
              style: pw.TextStyle(
                font: pw.Font.helveticaBold(),
                fontSize: 10.5,
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<pw.Widget> _sections(CvProfile profile) {
    final widgets = <pw.Widget>[];

    for (final section in profile.visibleSections) {
      final title = CvPdfTemplateBuilders.pdfSafeText(
        section.titleOr(
          CvPdfTemplateBuilders.defaultSectionTitle(section.kind),
        ),
      );
      final body = switch (section.kind) {
        CvSectionKind.summary => _paragraph(profile.professionalSummary),
        CvSectionKind.objective => _paragraph(profile.careerObjective),
        CvSectionKind.education => [
          for (final item in profile.education) ..._education(item),
        ],
        CvSectionKind.experience => [
          for (final item in profile.experiences) ..._experience(item),
        ],
        CvSectionKind.skills => _skills(profile),
        CvSectionKind.projects => [
          for (final item in profile.projects) ..._project(item),
        ],
        CvSectionKind.training => [
          for (final item in profile.trainings) ..._training(item),
        ],
        CvSectionKind.languages => _languages(profile),
        CvSectionKind.custom => _custom(section.custom),
      };
      if (body.isEmpty) {
        continue;
      }
      widgets
        ..add(_title(title))
        ..addAll(body)
        ..add(pw.SizedBox(height: _sectionGap));
    }

    if (widgets.isEmpty) {
      widgets.add(
        _text(
          'This CV draft is still empty. Complete the builder before exporting.',
          style: const pw.TextStyle(fontSize: 11),
        ),
      );
    }
    return widgets;
  }

  List<pw.Widget> _paragraph(String content) {
    final value = content.trim();
    if (value.isEmpty) {
      return const [];
    }
    return [
      _text(
        CvPdfTemplateBuilders.pdfSafeText(value),
        style: pw.TextStyle(fontSize: _body, lineSpacing: _compact ? 2 : 3),
      ),
    ];
  }

  List<pw.Widget> _education(EducationInfo item) {
    final end = item.isOngoing ? 'Present' : item.endYear;
    return _entry(
      left: _join([item.startYear, end], ' - '),
      title: item.degree,
      subtitle: item.institution,
      meta: _join([item.fieldOfStudy, item.location]),
      description: item.result,
    );
  }

  List<pw.Widget> _experience(ExperienceInfo item) {
    final end = item.isCurrentRole ? 'Present' : item.endDate;
    return _entry(
      left: _join([item.startDate, end], ' - '),
      title: item.jobTitle,
      subtitle: _join([item.companyName, item.location]),
      bullets: item.highlights,
    );
  }

  List<pw.Widget> _project(ProjectInfo item) {
    return _entry(
      left: '',
      title: item.title,
      subtitle: item.role,
      meta: item.link,
      description: item.description,
      bullets: item.technologies.isEmpty
          ? const []
          : ['Technologies: ${item.technologies.join(', ')}'],
    );
  }

  List<pw.Widget> _training(TrainingInfo item) {
    return _entry(
      left: item.completionYear,
      title: item.title,
      subtitle: item.organization,
      description: item.details,
    );
  }

  List<pw.Widget> _skills(CvProfile profile) {
    final value = profile.skills
        .map(
          (item) => item.level.trim().isEmpty
              ? item.name.trim()
              : '${item.name.trim()} (${item.level.trim()})',
        )
        .where((item) => item.isNotEmpty)
        .join(' | ');
    return _paragraph(value);
  }

  /// One row per language: the language on the left, its CEFR level (code and
  /// plain name) on the right. A level that is not on the CEFR scale (a CV
  /// switched over from another style) prints as typed.
  List<pw.Widget> _languages(CvProfile profile) {
    return [
      for (final language in profile.languages)
        if (language.name.trim().isNotEmpty ||
            language.proficiency.trim().isNotEmpty)
          pw.Padding(
            padding: pw.EdgeInsets.only(bottom: _compact ? 2 : 4),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: _dateWidth,
                  child: _text(
                    language.name.trim(),
                    style: pw.TextStyle(
                      font: pw.Font.helveticaBold(),
                      fontSize: _body,
                    ),
                  ),
                ),
                pw.SizedBox(width: _columnGap),
                pw.Expanded(
                  child: _text(
                    _level(language.proficiency),
                    style: pw.TextStyle(fontSize: _body),
                  ),
                ),
              ],
            ),
          ),
    ];
  }

  static String _level(String proficiency) {
    final value = proficiency.trim();
    final description = CefrLevel.describe(value);
    return description.isEmpty ? value : '$value - $description';
  }

  List<pw.Widget> _custom(CustomSection? section) {
    if (section == null || !section.hasContent) {
      return const [];
    }
    return switch (section.layout) {
      CustomSectionLayout.titledRows => [
        for (final item in section.filledItems)
          ..._entry(
            left: '',
            title: CvPdfTemplateBuilders.pdfSafeText(item.title),
            description: item.description,
          ),
      ],
      CustomSectionLayout.bullets => [
        for (final item in section.filledItems)
          _bullet(CvPdfTemplateBuilders.pdfSafeText(item.bulletText), 0),
      ],
    };
  }

  /// A dated entry: [left] (a date range, a year) beside the title, subtitle,
  /// meta line and description; bullets follow as widgets of their own,
  /// indented to the right column.
  List<pw.Widget> _entry({
    required String left,
    required String title,
    String subtitle = '',
    String meta = '',
    String description = '',
    List<String> bullets = const [],
  }) {
    final cleanBullets = [
      for (final bullet in bullets)
        if (bullet.trim().isNotEmpty) bullet.trim(),
    ];
    final hasHeader =
        left.trim().isNotEmpty ||
        title.trim().isNotEmpty ||
        subtitle.trim().isNotEmpty ||
        meta.trim().isNotEmpty;
    final indent = _dateWidth + _columnGap;

    return [
      if (hasHeader)
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: _dateWidth,
              child: _text(
                left.trim(),
                style: const pw.TextStyle(
                  fontSize: 9.6,
                  color: PdfColors.grey700,
                ),
              ),
            ),
            pw.SizedBox(width: _columnGap),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (title.trim().isNotEmpty)
                    _text(
                      title.trim(),
                      style: pw.TextStyle(
                        font: pw.Font.helveticaBold(),
                        fontSize: _body + 0.6,
                      ),
                    ),
                  if (subtitle.trim().isNotEmpty)
                    _text(
                      subtitle.trim(),
                      style: pw.TextStyle(fontSize: _body),
                    ),
                  if (meta.trim().isNotEmpty)
                    _text(
                      meta.trim(),
                      style: const pw.TextStyle(
                        fontSize: 9.4,
                        color: PdfColors.grey700,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      if (description.trim().isNotEmpty)
        pw.Padding(
          padding: pw.EdgeInsets.only(left: indent, top: 3),
          child: _text(
            CvPdfTemplateBuilders.pdfSafeText(description.trim()),
            style: pw.TextStyle(fontSize: _body, lineSpacing: 2),
          ),
        ),
      for (final bullet in cleanBullets) _bullet(bullet, indent),
      pw.SizedBox(height: _gap),
    ];
  }

  pw.Widget _bullet(String value, double indent) {
    return pw.Padding(
      padding: pw.EdgeInsets.only(left: indent, top: 3),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _text('- ', style: pw.TextStyle(fontSize: _body)),
          pw.Expanded(
            child: _text(
              value,
              style: pw.TextStyle(fontSize: _body, lineSpacing: 2),
            ),
          ),
        ],
      ),
    );
  }

  static String _join(List<String> values, [String separator = ' | ']) {
    return values
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .join(separator);
  }
}
