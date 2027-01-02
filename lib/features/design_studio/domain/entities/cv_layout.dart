import 'package:careermatebd/features/cv_builder/domain/entities/cv_section.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';

/// How a section title is drawn.
enum StudioHeading { underline, filled, plain, leftBar }

/// How much white space the page has.
enum StudioDensity { compact, normal, roomy }

/// How the name, job title and contact lines are drawn.
enum StudioHeader { left, centered, banner }

/// One column, or a sidebar beside the main column on the first page.
enum StudioColumns { single, sidebarLeft, sidebarRight }

/// How the skills are listed.
enum StudioSkills { inline, chips, list }

T _parse<T extends Enum>(List<T> values, Object? value, T fallback) {
  for (final candidate in values) {
    if (candidate.name == value) {
      return candidate;
    }
  }
  return fallback;
}

/// Where each visible section goes, in print order.
class StudioPlacement {
  const StudioPlacement({required this.sidebar, required this.main});

  final List<CvSection> sidebar;
  final List<CvSection> main;
}

/// A CV design made in Design Studio: structured choices only (no free
/// positions), so the exported text always keeps its reading order.
///
/// It changes the design only. The words stay in `CvProfile`, and a section
/// the user hid there is never printed, whatever the layout lists.
///
/// Stored as JSON (see [toJson]). Reading is tolerant: an unknown value falls
/// back to its default, so a layout written by a newer app or by the AI never
/// fails to load. Only a layout with a newer [schemaVersion] is refused (see
/// [tryParse]).
class CvLayout {
  const CvLayout({
    this.accent = defaultAccent,
    this.heading = StudioHeading.underline,
    this.density = StudioDensity.normal,
    this.header = StudioHeader.left,
    this.columns = StudioColumns.single,
    this.sidebar = const [],
    this.main = const [],
    this.skills = StudioSkills.inline,
  });

  static const int schemaVersion = 1;

  /// Near-black slate, 0xRRGGBB.
  static const int defaultAccent = 0x1F2937;

  /// Sections short enough to sit in a sidebar. Experience, projects and the
  /// summary always stay in the main column.
  static const Set<CvSectionKind> sidebarKinds = {
    CvSectionKind.skills,
    CvSectionKind.languages,
    CvSectionKind.training,
    CvSectionKind.education,
    CvSectionKind.objective,
    CvSectionKind.custom,
  };

  /// The one colour of the design, 0xRRGGBB.
  final int accent;
  final StudioHeading heading;
  final StudioDensity density;
  final StudioHeader header;
  final StudioColumns columns;

  /// Section ids in the sidebar, top to bottom. A built-in section's id is its
  /// kind's name ("skills"); a custom section's id is its own.
  final List<String> sidebar;

  /// Section ids in the main column, top to bottom. Visible sections that are
  /// listed nowhere are printed after these, in the CV's own order.
  final List<String> main;
  final StudioSkills skills;

  bool get hasSidebar => columns != StudioColumns.single;

  /// Whether text on the accent colour should be black (true) or white.
  bool get accentIsLight {
    final r = (accent >> 16) & 0xFF;
    final g = (accent >> 8) & 0xFF;
    final b = accent & 0xFF;
    return (0.299 * r + 0.587 * g + 0.114 * b) / 255 > 0.6;
  }

  /// A starting point that looks like one of the six standard designs. It is
  /// close, not identical: the standard designs keep their own code.
  factory CvLayout.fromTemplate(CvTemplate template) => switch (template) {
    CvTemplate.classic => const CvLayout(),
    CvTemplate.modern => const CvLayout(
      header: StudioHeader.banner,
      heading: StudioHeading.filled,
    ),
    CvTemplate.minimal => const CvLayout(
      header: StudioHeader.centered,
      heading: StudioHeading.plain,
    ),
    CvTemplate.professional => const CvLayout(accent: 0x111827),
    CvTemplate.fresher => const CvLayout(accent: 0x4B5563),
    CvTemplate.europe => const CvLayout(
      accent: 0x1F3A5F,
      heading: StudioHeading.leftBar,
    ),
  };

  /// [json] as a layout, or null when it is not a layout this app can show:
  /// not a map, or written with a newer schema.
  static CvLayout? tryParse(Object? json) {
    if (json is! Map) {
      return null;
    }
    final version = json['schemaVersion'];
    if (version is int && version > schemaVersion) {
      return null;
    }
    return CvLayout.fromJson(json);
  }

  factory CvLayout.fromJson(Map<dynamic, dynamic> json) {
    final theme = json['theme'];
    final themeMap = theme is Map ? theme : const <dynamic, dynamic>{};
    return CvLayout(
      accent: parseAccent(themeMap['accent']) ?? defaultAccent,
      heading: _parse(
        StudioHeading.values,
        themeMap['heading'],
        StudioHeading.underline,
      ),
      density: _parse(
        StudioDensity.values,
        themeMap['density'],
        StudioDensity.normal,
      ),
      header: _parse(StudioHeader.values, json['header'], StudioHeader.left),
      columns: _parse(
        StudioColumns.values,
        json['columns'],
        StudioColumns.single,
      ),
      sidebar: _ids(json['sidebar']),
      main: _ids(json['main']),
      skills: _parse(StudioSkills.values, json['skills'], StudioSkills.inline),
    );
  }

  Map<String, Object?> toJson() => {
    'schemaVersion': schemaVersion,
    'theme': {
      'accent': accentHex,
      'heading': heading.name,
      'density': density.name,
    },
    'header': header.name,
    'columns': columns.name,
    'sidebar': sidebar,
    'main': main,
    'skills': skills.name,
  };

  /// "#1F2937".
  String get accentHex =>
      '#${accent.toRadixString(16).padLeft(6, '0').toUpperCase()}';

  /// "#RRGGBB" (or "RRGGBB") as 0xRRGGBB; null for anything else.
  static int? parseAccent(Object? value) {
    if (value is! String) {
      return null;
    }
    final hex = value.startsWith('#') ? value.substring(1) : value;
    if (!RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(hex)) {
      return null;
    }
    return int.parse(hex, radix: 16);
  }

  static List<String> _ids(Object? value) {
    if (value is! List) {
      return const [];
    }
    final seen = <String>{};
    return [
      for (final id in value)
        if (id is String && id.isNotEmpty && seen.add(id)) id,
    ];
  }

  /// Where each of the CV's [visible] sections goes. Every visible section is
  /// placed exactly once:
  /// - the sidebar takes the ids in [sidebar] that exist and may sit there;
  /// - the main column takes the ids in [main], then everything left over in
  ///   the CV's own order;
  /// - with one column, everything is in the main column.
  StudioPlacement place(List<CvSection> visible) {
    final byId = {for (final section in visible) section.config.id: section};
    final placed = <String>{};
    final side = <CvSection>[];
    if (hasSidebar) {
      for (final id in sidebar) {
        final section = byId[id];
        if (section != null &&
            sidebarKinds.contains(section.kind) &&
            placed.add(id)) {
          side.add(section);
        }
      }
    }
    final body = <CvSection>[];
    for (final id in main) {
      final section = byId[id];
      if (section != null && placed.add(id)) {
        body.add(section);
      }
    }
    for (final section in visible) {
      if (placed.add(section.config.id)) {
        body.add(section);
      }
    }
    return StudioPlacement(sidebar: side, main: body);
  }

  /// Whether a CV showing [visible] is printed with anything in a side
  /// column. Such a CV is never called safe for employer software.
  bool usesSideColumn(List<CvSection> visible) =>
      place(visible).sidebar.isNotEmpty;

  CvLayout copyWith({
    int? accent,
    StudioHeading? heading,
    StudioDensity? density,
    StudioHeader? header,
    StudioColumns? columns,
    List<String>? sidebar,
    List<String>? main,
    StudioSkills? skills,
  }) {
    return CvLayout(
      accent: accent ?? this.accent,
      heading: heading ?? this.heading,
      density: density ?? this.density,
      header: header ?? this.header,
      columns: columns ?? this.columns,
      sidebar: sidebar ?? this.sidebar,
      main: main ?? this.main,
      skills: skills ?? this.skills,
    );
  }

  static bool _sameIds(List<String> a, List<String> b) {
    if (a.length != b.length) {
      return false;
    }
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) {
        return false;
      }
    }
    return true;
  }

  @override
  bool operator ==(Object other) =>
      other is CvLayout &&
      other.accent == accent &&
      other.heading == heading &&
      other.density == density &&
      other.header == header &&
      other.columns == columns &&
      other.skills == skills &&
      _sameIds(other.sidebar, sidebar) &&
      _sameIds(other.main, main);

  @override
  int get hashCode => Object.hash(
    accent,
    heading,
    density,
    header,
    columns,
    skills,
    Object.hashAll(sidebar),
    Object.hashAll(main),
  );
}
