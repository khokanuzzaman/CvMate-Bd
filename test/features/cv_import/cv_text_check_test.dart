import 'package:careermatebd/core/utils/result.dart';
import 'package:careermatebd/features/cv_import/domain/cv_text_check.dart';
import 'package:careermatebd/shared/services/ai/ai_input_limits.dart';
import 'package:careermatebd/shared/services/ai/ai_prompt_builder.dart';
import 'package:careermatebd/shared/services/ai/ai_response_parser.dart';
import 'package:careermatebd/shared/services/ai/mock_ai_career_service.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cv_import_test_support.dart';

void main() {
  test('text from a scan or a font without a text map is a picture', () {
    expect(CvTextCheck.prepare(''), isNull);
    expect(CvTextCheck.prepare('Page 1\n\n  \n 2024'), isNull);
    // Broken font maps give symbols, not letters.
    expect(CvTextCheck.prepare('\u0001\u0002 ' * 200), isNull);

    final bangla = CvTextCheck.prepare('আয়েশা রহমান, স্টাফ নার্স। ' * 10);
    expect(bangla, isNotNull);
  });

  test('usable text is tidied, and a long CV is cut to the limit', () {
    final prepared = CvTextCheck.prepare(
      '  Ayesha   Rahman \r\n\n\n\n$cvText',
    )!;
    expect(prepared.text, startsWith('Ayesha Rahman\n\nAyesha Rahman'));
    expect(prepared.truncated, isFalse);

    final long = CvTextCheck.prepare('word ' * 5000)!;
    expect(long.truncated, isTrue);
    expect(long.text.length, lessThanOrEqualTo(AiInputLimits.cvImportMaxChars));
  });

  test('the mock AI imports only what is in the text, with flags', () async {
    const mock = MockAiCareerService(
      promptBuilder: AiPromptBuilder(),
      responseParser: AiResponseParser(),
    );

    final result = await mock.importCv(cvText: cvText);

    final imported = (result as Success).data;
    expect(imported.profile.personalInfo.fullName, 'Ayesha Rahman');
    expect(imported.profile.personalInfo.email, 'ayesha@example.com');
    expect(
      imported.profile.experiences.single.companyName,
      'Dhaka Medical College Hospital',
    );
    expect(imported.profile.experiences.single.isCurrentRole, isTrue);
    expect(imported.profile.skills.map((s) => s.name), [
      'Patient care',
      'IV therapy',
    ]);
    expect(imported.lowConfidence, contains('experiences.0.startDate'));
  });
}
