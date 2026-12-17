import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_style.dart';

String styleName(CvStyle style) => switch (style) {
  CvStyle.international => AppStrings.styleInternational,
  CvStyle.gulf => AppStrings.styleGulf,
  CvStyle.southAsia => AppStrings.styleSouthAsia,
  CvStyle.europe => AppStrings.styleEurope,
};

String styleBody(CvStyle style) => switch (style) {
  CvStyle.international => AppStrings.styleInternationalBody,
  CvStyle.gulf => AppStrings.styleGulfBody,
  CvStyle.southAsia => AppStrings.styleSouthAsiaBody,
  CvStyle.europe => AppStrings.styleEuropeBody,
};

/// Short name for buttons and pills ("Use Gulf style").
String styleShortName(CvStyle style) => switch (style) {
  CvStyle.international => AppStrings.styleShortInternational,
  CvStyle.gulf => AppStrings.styleShortGulf,
  CvStyle.southAsia => AppStrings.styleShortSouthAsia,
  CvStyle.europe => AppStrings.styleShortEurope,
};
