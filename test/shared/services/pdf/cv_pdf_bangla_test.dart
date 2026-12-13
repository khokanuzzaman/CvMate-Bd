import 'dart:convert';
import 'dart:io';

import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_template.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/shared/services/pdf/bangla_word_rasterizer.dart';
import 'package:careermatebd/shared/services/pdf/cv_pdf_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/poppler.dart';

const _name = 'আয়েশা রহমান';
const _summary = 'স্বাস্থ্য প্রতিষ্ঠানে কাজের ক্ষমতা। Fluent in English.';

CvProfile _cv({required String name, required String summary}) {
  return CvProfile.empty().copyWith(
    template: CvTemplate.classic,
    personalInfo: PersonalInfo(fullName: name, desiredRole: 'Nurse'),
    professionalSummary: summary,
  );
}

Future<String> _rawPdf(CvProfile cv) async => latin1.decode(
  await const CvPdfService().generateCvPdf(profile: cv, compress: false),
);

int _count(String haystack, String needle) =>
    needle.allMatches(haystack).length;

void main() {
  // Lets the service load the bundled Noto Sans Bengali from assets.
  TestWidgetsFlutterBinding.ensureInitialized();

  test('regression: Bangla words are drawn shaped, with selectable text '
      'underneath, instead of as unshaped glyphs', () async {
    final cv = _cv(name: _name, summary: _summary);
    final raw = await _rawPdf(cv);

    // One image (with its alpha mask) per distinct Bangla word and color:
    // the name (2 words) and the summary (4 words).
    expect(_count(raw, '/SMask'), 6);
    // Each Bangla word also carries its invisible text, so it stays
    // selectable and readable by an ATS. Latin stays plain Helvetica text.
    expect(_count(raw, '3 Tr '), 6);
    expect(raw, contains('[(Fluent)]TJ'));

    if (Poppler.available) {
      final dir = Directory.systemTemp.createTempSync('cv_bangla');
      addTearDown(() => dir.deleteSync(recursive: true));
      final file = File('${dir.path}/cv.pdf')
        ..writeAsBytesSync(
          await const CvPdfService().generateCvPdf(profile: cv),
        );
      final text = Poppler.text(file);
      expect(text, contains(_name));
      expect(text, contains(_summary));
    }
  });

  test('a CV without Bangla is drawn exactly as before: no images', () async {
    final raw = await _rawPdf(
      _cv(name: 'Ayesha Rahman', summary: 'Fluent in English.'),
    );

    expect(raw, isNot(contains('/Subtype/Image')));
    expect(raw, isNot(contains('3 Tr ')));
  });

  test('the rasterizer shapes conjuncts and uses the real bold font', () async {
    final regular = await rootBundle.load(
      'assets/fonts/NotoSansBengali-Regular.ttf',
    );
    final bold = await rootBundle.load('assets/fonts/NotoSansBengali-Bold.ttf');
    final rasterizer = BanglaWordRasterizer();
    const ka = (word: 'ক', bold: false);
    const ssa = (word: 'ষ', bold: false);
    const kssa = (word: 'ক্ষ', bold: false);
    const heading = (word: 'কর্মঅভিজ্ঞতা', bold: false);
    const boldHeading = (word: 'কর্মঅভিজ্ঞতা', bold: true);
    await rasterizer.rasterize(
      [ka, ssa, kssa, heading, boldHeading],
      regular: regular,
      bold: bold,
    );

    int ink(BanglaWordKey key) =>
        rasterizer.lookup(key)!.alpha.fold(0, (sum, a) => sum + a);
    int width(BanglaWordKey key) => rasterizer.lookup(key)!.width;

    // Unshaped, ক্ষ is ক + hasant + ষ side by side; shaped, it is one
    // conjunct glyph, narrower than the two letters together.
    expect(width(kssa), lessThan(width(ka) + width(ssa) * 0.8));
    // Bold Bangla is drawn with Noto Sans Bengali Bold, not the regular font.
    expect(ink(boldHeading), greaterThan(ink(heading) * 1.2));
  });
}
