import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';

/// What each design choice is called on screen, in plain words.
extension StudioHeadingLabel on StudioHeading {
  String get label => switch (this) {
    StudioHeading.underline => AppStrings.studioHeadingUnderline,
    StudioHeading.filled => AppStrings.studioHeadingFilled,
    StudioHeading.plain => AppStrings.studioHeadingPlain,
    StudioHeading.leftBar => AppStrings.studioHeadingBar,
  };
}

extension StudioHeaderLabel on StudioHeader {
  String get label => switch (this) {
    StudioHeader.left => AppStrings.studioHeaderLeft,
    StudioHeader.centered => AppStrings.studioHeaderCentred,
    StudioHeader.banner => AppStrings.studioHeaderBand,
  };
}

extension StudioDensityLabel on StudioDensity {
  String get label => switch (this) {
    StudioDensity.compact => AppStrings.studioSpacingTight,
    StudioDensity.normal => AppStrings.studioSpacingNormal,
    StudioDensity.roomy => AppStrings.studioSpacingRoomy,
  };
}

extension StudioSkillsLabel on StudioSkills {
  String get label => switch (this) {
    StudioSkills.inline => AppStrings.studioSkillsInline,
    StudioSkills.chips => AppStrings.studioSkillsTags,
    StudioSkills.list => AppStrings.studioSkillsList,
  };
}

extension StudioColumnsLabel on StudioColumns {
  String get label => switch (this) {
    StudioColumns.single => AppStrings.studioOneColumn,
    StudioColumns.sidebarLeft => AppStrings.studioSideLeft,
    StudioColumns.sidebarRight => AppStrings.studioSideRight,
  };
}

/// The colours a design can use, 0xRRGGBB, in the order of
/// [AppStrings.studioColourNames]. They include the colour of every standard
/// design, so "Start from" always lands on one of them.
const List<int> studioColours = [
  0x1F2937,
  0x111827,
  0x4B5563,
  0x1F3A5F,
  0x1D4ED8,
  0x0F766E,
  0x166534,
  0x7F1D1D,
  0x5B21B6,
  0x78350F,
];
