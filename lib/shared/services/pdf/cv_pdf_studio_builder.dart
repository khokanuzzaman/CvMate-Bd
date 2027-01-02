import 'dart:math' as math;

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_section.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_market_blocks.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_template_builders.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_text.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Draws a CV from a [CvLayout] (Design Studio). One instance builds one
/// document.
///
/// The section contents come from [CvPdfTemplateBuilders.sectionWidgets], the
/// same code the standard designs use, so the words are printed identically.
/// Only the header, the section titles, the colours, the spacing and the
/// columns differ.
///
/// Reading order: a sidebar exists on page 1 only, inside one block with the
/// header. That block is drawn sidebar first (or main first, for a right
/// sidebar), and everything after it is a single full-width column. The text
/// is therefore written to the file one column after the other.
///
/// That is not a guarantee for every reader. A program that rebuilds the order
/// from where the words sit on the page (poppler's default `pdftotext` does)
/// still mixes the two columns line by line. Only a one-column layout is safe
/// for every ATS; the UI must say so wherever a sidebar is offered.
final class CvPdfStudioBuilder {
  CvPdfStudioBuilder(this.extras, this.layout);

  final CvPdfContext extras;
  final CvLayout layout;

  /// Share of the text width the sidebar takes.
  static const double sidebarShare = 0.32;
  static const double _columnGap = 16;

  late final CvPdfTemplateBuilders _shared = CvPdfTemplateBuilders(extras);

  CvPdfText get _text => extras.text;

  PdfColor get _accent => PdfColor.fromInt(0xFF000000 | layout.accent);

  PdfColor get _onAccent =>
      layout.accentIsLight ? PdfColors.black : PdfColors.white;

  pw.EdgeInsets get _margin => switch (layout.density) {
    StudioDensity.compact => const pw.EdgeInsets.fromLTRB(24, 22, 24, 22),
    StudioDensity.normal => const pw.EdgeInsets.fromLTRB(30, 28, 30, 28),
    StudioDensity.roomy => const pw.EdgeInsets.fromLTRB(38, 34, 38, 34),
  };

  /// How many widgets the main column has for [profile]. The most that
  /// [build]'s `beside` can usefully be.
  int mainWidgetCount(CvProfile profile) {
    final placement = layout.place(profile.visibleSections);
    return _column(profile, placement.main).widgets.length;
  }

  /// [beside] is how many of the main column's widgets sit next to the sidebar
  /// on page 1; the rest follow full width. Ignored without a sidebar. The
  /// caller finds the largest value that still fits on one page (see
  /// `CvStudioPdfService`): the page-1 block cannot be split across pages.
  pw.MultiPage build({
    required CvProfile profile,
    required PdfPageFormat pageFormat,
    int beside = 0,
  }) {
    return pw.MultiPage(
      pageTheme: CvPdfTemplateBuilders.pageTheme(
        pageFormat,
        extras,
        margin: _margin,
      ),
      footer: CvPdfTemplateBuilders.pageFooter,
      build: (context) => _children(profile, pageFormat, beside),
    );
  }

  List<pw.Widget> _children(
    CvProfile profile,
    PdfPageFormat pageFormat,
    int beside,
  ) {
    final placement = layout.place(profile.visibleSections);
    final header = CvPdfMarketBlocks.headerWithPhoto(profile, _header(profile));
    final details = CvPdfMarketBlocks.details(
      profile,
      text: _text,
      sectionTitleBuilder: _sectionTitle,
    );
    final main = _column(profile, placement.main);
    final side = _column(profile, placement.sidebar);
    final declaration = CvPdfMarketBlocks.declaration(profile, extras);

    final children = <pw.Widget>[];
    if (side.widgets.isEmpty) {
      children
        ..add(header)
        ..add(pw.SizedBox(height: 18))
        ..addAll(details)
        ..addAll(main.widgets);
      if (main.widgets.isEmpty) {
        children.add(_emptyNote());
      }
    } else {
      var take = math.min(math.max(beside, 0), main.widgets.length);
      // Never leave a section title as the last thing beside the sidebar,
      // with its content starting below.
      if (take > 0 && main.titleIndexes.contains(take - 1)) {
        take -= 1;
      }
      final textWidth =
          pageFormat.width - _margin.left - _margin.right - _columnGap;
      final sideColumn = pw.SizedBox(
        width: textWidth * sidebarShare,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisSize: pw.MainAxisSize.min,
          children: side.widgets,
        ),
      );
      final mainColumn = pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisSize: pw.MainAxisSize.min,
          children: main.widgets.sublist(0, take),
        ),
      );
      final gap = pw.SizedBox(width: _columnGap);
      children
        ..add(
          // A vertical column may be split across pages, which would leave
          // the header alone on page 1 and push the sidebar to page 2. A row
          // is never split, so this block stays whole at the top of page 1.
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    header,
                    pw.SizedBox(height: 18),
                    ...details,
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: layout.columns == StudioColumns.sidebarRight
                          ? [mainColumn, gap, sideColumn]
                          : [sideColumn, gap, mainColumn],
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
        ..addAll(main.widgets.sublist(take));
    }
    children.addAll(declaration);
    return children;
  }

  /// The widgets of [sections] in order, and which of them are section titles.
  _StudioColumn _column(CvProfile profile, List<CvSection> sections) {
    final widgets = <pw.Widget>[];
    final titleIndexes = <int>{};
    for (final section in sections) {
      final built = _section(profile, section);
      if (built.isEmpty) {
        continue;
      }
      titleIndexes.add(widgets.length);
      widgets.addAll(built);
    }
    return _StudioColumn(widgets, titleIndexes);
  }

  List<pw.Widget> _section(CvProfile profile, CvSection section) {
    if (section.kind == CvSectionKind.skills &&
        layout.skills != StudioSkills.inline) {
      return _skills(profile, section);
    }
    return _shared.sectionWidgets(
      profile,
      section,
      sectionTitleBuilder: _sectionTitle,
    );
  }

  /// Skills as chips or as one per line. Still plain text, never bars or
  /// icons, so an ATS reads every skill.
  List<pw.Widget> _skills(CvProfile profile, CvSection section) {
    final names = [
      for (final skill in profile.skills)
        if (skill.name.trim().isNotEmpty)
          CvPdfTemplateBuilders.pdfSafeText(
            skill.level.trim().isEmpty
                ? skill.name.trim()
                : '${skill.name.trim()} (${skill.level.trim()})',
          ),
    ];
    if (names.isEmpty) {
      return const [];
    }
    final title = section.titleOr(
      CvPdfTemplateBuilders.defaultSectionTitle(section.kind),
    );
    return [
      _sectionTitle(CvPdfTemplateBuilders.pdfSafeText(title)),
      if (layout.skills == StudioSkills.chips)
        pw.Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final name in names)
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 3,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _accent, width: 0.7),
                  borderRadius: pw.BorderRadius.circular(9),
                ),
                child: _text(name, style: const pw.TextStyle(fontSize: 9.6)),
              ),
          ],
        )
      else
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            for (final name in names)
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 3),
                child: pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    _text('- ', style: const pw.TextStyle(fontSize: 10.4)),
                    pw.Expanded(
                      child: _text(
                        name,
                        style: const pw.TextStyle(fontSize: 10.4),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      pw.SizedBox(height: 14),
    ];
  }

  pw.Widget _sectionTitle(String title) {
    final bold = pw.Font.helveticaBold();
    final pw.Widget child = switch (layout.heading) {
      StudioHeading.underline => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          _text(
            title.toUpperCase(),
            style: pw.TextStyle(font: bold, fontSize: 11),
          ),
          pw.SizedBox(height: 4),
          pw.Container(height: 1, color: _accent),
        ],
      ),
      StudioHeading.filled => pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        color: _accent,
        child: _text(
          title,
          style: pw.TextStyle(font: bold, fontSize: 11, color: _onAccent),
        ),
      ),
      StudioHeading.plain => _text(
        title.toUpperCase(),
        style: pw.TextStyle(
          font: bold,
          fontSize: 10.5,
          letterSpacing: 1.2,
          color: layout.accentIsLight ? PdfColors.black : _accent,
        ),
      ),
      StudioHeading.leftBar => pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Container(width: 3, height: 12, color: _accent),
          pw.SizedBox(width: 6),
          pw.Expanded(
            child: _text(
              title.toUpperCase(),
              style: pw.TextStyle(font: bold, fontSize: 11),
            ),
          ),
        ],
      ),
    };
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: child,
    );
  }

  pw.Widget _header(CvProfile profile) {
    final bold = pw.Font.helveticaBold();
    switch (layout.header) {
      case StudioHeader.left:
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            _text(
              profile.displayName,
              style: pw.TextStyle(font: bold, fontSize: 24),
            ),
            pw.SizedBox(height: 5),
            _text(
              profile.displayRole,
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey800),
            ),
            pw.SizedBox(height: 10),
            _contact(profile),
            pw.SizedBox(height: 12),
            pw.Container(height: 1.4, color: _accent),
          ],
        );
      case StudioHeader.centered:
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            _text(
              profile.displayName,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(font: bold, fontSize: 23),
            ),
            pw.SizedBox(height: 5),
            _text(
              profile.displayRole,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey800),
            ),
            pw.SizedBox(height: 10),
            pw.Center(
              child: _contact(profile, alignment: pw.WrapAlignment.center),
            ),
            pw.SizedBox(height: 12),
            pw.Container(height: 1, color: _accent),
          ],
        );
      case StudioHeader.banner:
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          mainAxisSize: pw.MainAxisSize.min,
          children: [
            pw.Container(
              width: double.infinity,
              padding: const pw.EdgeInsets.all(18),
              color: _accent,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  _text(
                    profile.displayName,
                    style: pw.TextStyle(
                      font: bold,
                      fontSize: 24,
                      color: _onAccent,
                    ),
                  ),
                  pw.SizedBox(height: 6),
                  _text(
                    profile.displayRole,
                    style: pw.TextStyle(fontSize: 12, color: _onAccent),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            _contact(profile),
          ],
        );
    }
  }

  pw.Widget _contact(
    CvProfile profile, {
    pw.WrapAlignment alignment = pw.WrapAlignment.start,
  }) {
    final info = profile.personalInfo;
    final values = [
      for (final value in [
        info.email,
        info.phone,
        info.address,
        info.linkedInUrl,
        info.portfolioUrl,
      ])
        if (value.trim().isNotEmpty) value.trim(),
    ];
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

  pw.Widget _emptyNote() => _text(
    'This CV draft is still empty. Complete the builder before exporting.',
    style: const pw.TextStyle(fontSize: 11),
  );
}

class _StudioColumn {
  const _StudioColumn(this.widgets, this.titleIndexes);

  final List<pw.Widget> widgets;
  final Set<int> titleIndexes;
}
