import 'dart:async';

import 'package:careermatebd/app/constants/app_strings.dart';
import 'package:careermatebd/core/errors/failure.dart';
import 'package:careermatebd/app/router/route_names.dart';
import 'package:careermatebd/core/widgets/app_buttons.dart';
import 'package:careermatebd/features/cover_letter/domain/entities/cover_letter_draft.dart';
import 'package:careermatebd/features/cover_letter/domain/entities/cover_letter_output_type.dart';
import 'package:careermatebd/features/cover_letter/presentation/controllers/cover_letter_controller.dart';
import 'package:careermatebd/features/cover_letter/presentation/controllers/cover_letter_state.dart';
import 'package:careermatebd/shared/models/ai/ai_models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/core_flow_harness.dart';
import '../../../../helpers/design_cv.dart';
import '../../../../helpers/fake_cv_repository.dart';

const _jobPost =
    'We are hiring a Frontend Developer to build accessible interfaces with '
    'React and TypeScript.';

CoverLetterDraft _draft() => CoverLetterDraft(
  id: 'draft-1',
  userId: null,
  cvId: 'cv-frontend',
  targetCompany: 'Beta Soft',
  jobTitle: 'UI Engineer',
  jobDetails: _jobPost,
  hiringManagerName: '',
  candidateSummary: 'A summary.',
  outputType: CoverLetterOutputType.formalCoverLetter,
  language: AiOutputLanguage.english,
  tone: AiTone.confident,
  subjectLine: '',
  content: 'Dear Beta Soft,\n\nA saved letter body.',
  createdAt: DateTime(2026, 10, 1),
  updatedAt: DateTime(2026, 10, 2),
);

List<String> _copied = [];

Future<CoreFlowApp> _open(
  WidgetTester tester, {
  FakeCoverLetterRepository? letters,
}) async {
  final app = await pumpCoreFlow(
    tester,
    repository: FakeCvRepository([designCv()]),
    letters: letters,
    surface: const Size(390, 1700),
  );
  unawaited(app.router.push(RouteNames.coverLetterPath));
  await tester.pumpAndSettle();
  return app;
}

/// Fills the form and generates, ending on the letter view.
Future<void> _generate(WidgetTester tester) async {
  final fields = find.byType(TextField);
  // company, job title, job details (the first fields in the form).
  await tester.enterText(fields.at(0), 'Acme');
  await tester.enterText(fields.at(1), 'Frontend Developer');
  await tester.enterText(fields.at(2), _jobPost);
  await tester.pumpAndSettle();
  await tester.tap(find.text(AppStrings.coverLetterGenerate));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('setup', () {
    testWidgets('opens on the form when there is no letter yet', (
      tester,
    ) async {
      await _open(tester);

      expect(find.text(AppStrings.coverLetterSetupTitle), findsOneWidget);
      expect(find.text(AppStrings.coverLetterGenerate), findsOneWidget);
      expect(find.text(AppStrings.coverLetterToneProfessional), findsOneWidget);
      expect(find.text(AppStrings.coverLetterAlignedTo('x')), findsNothing);
    });

    testWidgets('Generate needs a job title and job details, not a company', (
      tester,
    ) async {
      final app = await _open(tester);

      await _tap(tester, find.text(AppStrings.coverLetterGenerate));

      expect(app.ai.coverLetterCalls, 0);
      // Inline on the form and in the snackbar.
      expect(find.text('Job title is required.'), findsWidgets);
      expect(find.text('Target company name is required.'), findsNothing);
      expect(find.text(AppStrings.coverLetterGenerate), findsOneWidget);
    });

    testWidgets('a blank company still writes the letter', (tester) async {
      final app = await _open(tester);
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(1), 'Frontend Developer');
      await tester.enterText(fields.at(2), _jobPost);
      await tester.pumpAndSettle();

      await _tap(tester, find.text(AppStrings.coverLetterGenerate));

      expect(app.ai.coverLetterCalls, 1);
      expect(app.ai.lastCoverLetterCompany, unnamedCompanyForAi);
    });

    testWidgets('a failed Generate is announced and Generate stays reachable', (
      tester,
    ) async {
      // The inline error card sits at the end of a long form, below the fold.
      final app = await _open(tester);
      app.ai.coverLetterFailure = const Failure('The AI is unavailable.');
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Acme');
      await tester.enterText(fields.at(1), 'Frontend Developer');
      await tester.enterText(fields.at(2), _jobPost);
      await tester.pumpAndSettle();
      final generate = find.widgetWithText(
        PrimaryButton,
        AppStrings.coverLetterGenerate,
      );

      await tester.tap(generate);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text('The AI is unavailable.'),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .getRect(find.byType(SnackBar))
            .overlaps(tester.getRect(generate)),
        isFalse,
        reason: 'the snackbar must not cover the Generate button',
      );
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    testWidgets('asks for the name when the CV has none and signs with it', (
      tester,
    ) async {
      final app = await pumpCoreFlow(
        tester,
        repository: FakeCvRepository([designCv(blankPersonal: true)]),
        surface: const Size(390, 1700),
      );
      unawaited(app.router.push(RouteNames.coverLetterPath));
      await tester.pumpAndSettle();

      await _generate(tester);
      expect(find.text(AppStrings.coverLetterNameTitle), findsOneWidget);
      expect(app.ai.coverLetterCalls, 0, reason: 'asked before generating');

      await tester.enterText(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextField),
        ),
        'Rahim Uddin',
      );
      await tester.pumpAndSettle();
      await _tap(tester, find.text(AppStrings.coverLetterNameContinue));

      expect(app.ai.coverLetterCalls, 1);
      final content = app.container
          .read(coverLetterControllerProvider)
          .generatedContent;
      expect(content, endsWith('Sincerely,\nRahim Uddin'));
      expect(content, isNot(contains('[')));
    });

    testWidgets('lists recent drafts, opens one, and deletes one', (
      tester,
    ) async {
      final letters = FakeCoverLetterRepository([_draft()]);
      await _open(tester, letters: letters);

      expect(
        find.text(AppStrings.coverLetterRecentDrafts.toUpperCase()),
        findsOneWidget,
      );

      await _tap(tester, find.byTooltip(AppStrings.coverLetterDeleteDraft));
      await _tap(tester, find.text(AppStrings.coverLetterDelete));
      expect(letters.drafts, isEmpty);
      expect(
        find.text(AppStrings.coverLetterRecentDrafts.toUpperCase()),
        findsNothing,
      );
    });

    testWidgets('Open draft shows that draft as the letter', (tester) async {
      await _open(tester, letters: FakeCoverLetterRepository([_draft()]));

      await _tap(tester, find.text(AppStrings.coverLetterOpenDraft));

      expect(find.text('Dear Beta Soft,'), findsOneWidget);
      expect(
        find.text(AppStrings.coverLetterAlignedTo('UI Engineer · Beta Soft')),
        findsOneWidget,
      );
    });
  });

  group('letter', () {
    testWidgets('Generate shows the letter as paper with the tone control', (
      tester,
    ) async {
      final app = await _open(tester);
      await _generate(tester);

      expect(app.ai.coverLetterCalls, 1);
      expect(
        find.text(AppStrings.coverLetterAlignedTo('Frontend Developer · Acme')),
        findsOneWidget,
      );
      expect(find.text('Dear Hiring Manager,'), findsOneWidget);
      // The AI's "[Your name]" fill-in is replaced with the CV's name.
      expect(
        find.textContaining('[Your name]', findRichText: true),
        findsNothing,
      );
      expect(
        find.textContaining('Sincerely,\nAyesha Rahman', findRichText: true),
        findsOneWidget,
      );
      expect(find.text(AppStrings.coverLetterEdit), findsOneWidget);
      expect(find.text(AppStrings.coverLetterRegenerate), findsOneWidget);
      expect(find.text(AppStrings.coverLetterExport), findsOneWidget);
      expect(find.byTooltip(AppStrings.coverLetterShare), findsOneWidget);
    });

    testWidgets('the tone control sets the existing tone option', (
      tester,
    ) async {
      final app = await _open(tester);
      await _generate(tester);
      CoverLetterState state() =>
          app.container.read(coverLetterControllerProvider);
      expect(
        state().tone,
        AiTone.formal,
        reason: 'Professional is the default',
      );

      await _tap(tester, find.text(AppStrings.coverLetterToneFriendly));
      expect(state().tone, AiTone.simple);
      await _tap(tester, find.text(AppStrings.coverLetterToneConfident));
      expect(state().tone, AiTone.confident);
      await _tap(tester, find.text(AppStrings.coverLetterToneProfessional));
      expect(state().tone, AiTone.formal);
    });

    testWidgets('Regenerate writes the letter again in the chosen tone', (
      tester,
    ) async {
      final app = await _open(tester);
      await _generate(tester);

      await _tap(tester, find.text(AppStrings.coverLetterToneConfident));
      expect(
        app.ai.coverLetterCalls,
        1,
        reason: 'picking a tone alone is free',
      );
      await _tap(tester, find.text(AppStrings.coverLetterRegenerate));

      expect(app.ai.coverLetterCalls, 2);
      expect(app.ai.lastCoverLetterTone, AiTone.confident);
      expect(find.textContaining('confident tone'), findsOneWidget);
    });

    testWidgets('Edit makes the letter editable and keeps the changes', (
      tester,
    ) async {
      final app = await _open(tester);
      await _generate(tester);

      await _tap(tester, find.text(AppStrings.coverLetterEdit));
      final body = find.byType(TextField).last;
      await tester.enterText(body, 'My own letter.');
      await tester.pumpAndSettle();
      expect(
        app.container.read(coverLetterControllerProvider).generatedContent,
        'My own letter.',
      );

      await _tap(tester, find.text(AppStrings.coverLetterDoneEditing));
      expect(find.text('My own letter.'), findsOneWidget);
    });

    testWidgets('Export saves the letter as a draft', (tester) async {
      final app = await _open(tester);
      await _generate(tester);
      expect(app.letters.saveCount, 0);

      await tester.tap(find.text(AppStrings.coverLetterExport));
      await tester.pumpAndSettle();

      expect(app.letters.saveCount, 1);
      expect(app.letters.drafts.single.targetCompany, 'Acme');
      expect(app.letters.drafts.single.tone, AiTone.formal);
    });

    testWidgets('the aligned-to chip leads back to the form and back again', (
      tester,
    ) async {
      await _open(tester);
      await _generate(tester);

      await _tap(
        tester,
        find.text(AppStrings.coverLetterAlignedTo('Frontend Developer · Acme')),
      );
      expect(find.text(AppStrings.coverLetterSetupTitle), findsOneWidget);
      expect(find.text('Acme'), findsOneWidget, reason: 'details are kept');

      await _tap(
        tester,
        find.widgetWithText(SecondaryButton, AppStrings.coverLetterViewLetter),
      );
      expect(find.text('Dear Hiring Manager,'), findsOneWidget);
    });

    testWidgets('reopening shows the last letter, not an empty form', (
      tester,
    ) async {
      final app = await _open(tester);
      await _generate(tester);
      expect(find.text('Dear Hiring Manager,'), findsOneWidget);

      app.router.pop();
      await tester.pumpAndSettle();
      unawaited(app.router.push(RouteNames.coverLetterPath));
      await tester.pumpAndSettle();

      expect(find.text('Dear Hiring Manager,'), findsOneWidget);
      expect(find.text(AppStrings.coverLetterSetupTitle), findsNothing);
    });

    testWidgets('New letter asks first when the letter was never saved', (
      tester,
    ) async {
      await _open(tester);
      await _generate(tester);

      await _tap(tester, find.byTooltip(AppStrings.coverLetterMoreOptions));
      await _tap(tester, find.text(AppStrings.coverLetterNewLetter));
      expect(find.text(AppStrings.coverLetterNewLetterTitle), findsOneWidget);

      // Cancel keeps the letter.
      await _tap(tester, find.text(AppStrings.coverLetterCancel));
      expect(find.text('Dear Hiring Manager,'), findsOneWidget);

      await _tap(tester, find.byTooltip(AppStrings.coverLetterMoreOptions));
      await _tap(tester, find.text(AppStrings.coverLetterNewLetter));
      await _tap(
        tester,
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text(AppStrings.coverLetterNewLetter),
        ),
      );

      // A blank form: the setup view with the job details cleared.
      expect(find.text(AppStrings.coverLetterSetupTitle), findsOneWidget);
      expect(find.text('Acme'), findsNothing);
      expect(find.text(_jobPost), findsNothing);
    });

    testWidgets('New letter does not ask once the letter is saved', (
      tester,
    ) async {
      final app = await _open(tester);
      await _generate(tester);
      await _tap(tester, find.text(AppStrings.coverLetterExport));
      expect(app.letters.saveCount, 1, reason: 'Export saved the draft');

      await _tap(tester, find.byTooltip(AppStrings.coverLetterMoreOptions));
      await _tap(tester, find.text(AppStrings.coverLetterNewLetter));

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text(AppStrings.coverLetterSetupTitle), findsOneWidget);
    });

    testWidgets('Back leaves the screen', (tester) async {
      await _open(tester);
      await _generate(tester);

      await _tap(tester, find.byIcon(Icons.chevron_left_rounded));

      expect(find.text(homePlaceholder), findsOneWidget);
    });
  });
  group('⋮ menu — Copy to clipboard', () {
    String? mockClipboard(WidgetTester tester) {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      _copied = copied;
      return null;
    }

    testWidgets('copies the letter and says so', (tester) async {
      mockClipboard(tester);
      final app = await _open(tester);
      await _generate(tester);

      await _tap(tester, find.byTooltip(AppStrings.coverLetterMoreOptions));
      await _tap(tester, find.text(AppStrings.coverLetterCopyToClipboard));

      expect(_copied, hasLength(1));
      expect(
        _copied.single,
        app.container.read(coverLetterControllerProvider).generatedContent,
      );
      expect(_copied.single, contains('Dear Hiring Manager,'));
      expect(find.text('Copied to clipboard.'), findsOneWidget);
    });

    testWidgets('copies what the user edited', (tester) async {
      mockClipboard(tester);
      await _open(tester);
      await _generate(tester);
      await _tap(tester, find.text(AppStrings.coverLetterEdit));
      await tester.enterText(find.byType(TextField).last, 'My own letter.');
      await tester.pumpAndSettle();
      await _tap(tester, find.text(AppStrings.coverLetterDoneEditing));

      await _tap(tester, find.byTooltip(AppStrings.coverLetterMoreOptions));
      await _tap(tester, find.text(AppStrings.coverLetterCopyToClipboard));

      expect(_copied.single, 'My own letter.');
    });
  });

  group('tailored CV', () {
    testWidgets('a tailored profile is used to write the letter', (
      tester,
    ) async {
      final app = await _open(tester);
      final letters = app.container.read(
        coverLetterControllerProvider.notifier,
      );
      await letters.initialize();
      letters
        ..selectCv('cv-frontend')
        ..updateTargetCompany('Acme')
        ..updateJobTitle('Frontend Developer')
        ..updateJobDetails(_jobPost)
        ..useTailoredProfile(
          designCv().copyWith(professionalSummary: 'Tailored summary.'),
        );

      await letters.generateContent();

      expect(
        app.ai.lastCoverLetterProfile!.professionalSummary,
        'Tailored summary.',
      );
    });

    testWidgets('a new draft, another CV or a saved draft drop it', (
      tester,
    ) async {
      final app = await _open(
        tester,
        letters: FakeCoverLetterRepository([_draft()]),
      );
      final letters = app.container.read(
        coverLetterControllerProvider.notifier,
      );
      bool uses() =>
          app.container.read(coverLetterControllerProvider).usesTailoredProfile;

      await letters.initialize();
      letters.useTailoredProfile(designCv());
      expect(uses(), isTrue);
      letters.startNewDraft();
      expect(uses(), isFalse);

      letters.useTailoredProfile(designCv());
      letters.selectCv(null);
      expect(uses(), isFalse);

      letters.useTailoredProfile(designCv());
      letters.loadDraft('draft-1');
      expect(uses(), isFalse);
    });
  });
}
