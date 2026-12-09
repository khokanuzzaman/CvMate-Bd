import 'package:careermatebd/core/errors/app_exception.dart';
import 'package:careermatebd/core/utils/result.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/experience_info.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/personal_info.dart';
import 'package:careermatebd/shared/services/ai/ai_response_parser.dart';
import 'package:careermatebd/shared/services/ai/ai_server_client.dart';
import 'package:careermatebd/shared/services/ai/server_ai_career_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_ai_server.dart';

CvProfile _cv() => CvProfile.empty().copyWith(
  personalInfo: const PersonalInfo(
    fullName: 'Nusrat Jahan',
    desiredRole: 'Flutter Developer',
    email: 'nusrat@example.com',
    phone: '01700000000',
  ),
  experiences: const [
    ExperienceInfo(
      id: 'exp-1',
      companyName: 'Tech Studio BD',
      jobTitle: 'Flutter Intern',
      highlights: ['Built a Flutter app.'],
    ),
  ],
);

const _summary = {
  'title': 'Summary',
  'originalText': '',
  'suggestedText': 'Flutter developer who ships.',
  'guidancePoints': <String>[],
  'language': 'english',
};

void main() {
  late List<bool> tokenRefreshes;
  late List<int> remaining;

  ServerAiCareerService serviceFor(FakeAiServer server) {
    return ServerAiCareerService(
      client: AiServerClient(
        dio: server.dio(),
        retryDelays: const [Duration.zero, Duration.zero, Duration.zero],
        readIdToken: ({bool forceRefresh = false}) async {
          tokenRefreshes.add(forceRefresh);
          return forceRefresh ? 'fresh-token' : 'old-token';
        },
      ),
      responseParser: const AiResponseParser(),
      onRemainingActions: remaining.add,
    );
  }

  setUp(() {
    tokenRefreshes = [];
    remaining = [];
  });

  test('sends the payload with the experience id, app id and token', () async {
    final server = FakeAiServer([
      FakeAiReply(
        200,
        aiSuccessBody('tailorCvForJob', {
          'tailoredSummary': 'Tailored.',
          'emphasizedSkills': ['Flutter'],
          'rewrittenBullets': [
            {
              'experienceId': 'exp-1',
              'original': 'Built a Flutter app.',
              'suggested': 'Built and shipped a Flutter app.',
            },
          ],
        }, remainingActions: 2),
      ),
    ]);

    final result = await serviceFor(server).tailorCvForJob(
      profile: _cv(),
      jobPostText: 'Flutter developer wanted.',
      jobTitle: 'Flutter Developer',
    );

    expect(result, isA<Success<Object?>>());
    final request = server.requests.single;
    expect(request.path, '/v1/ai/generate');
    expect(request.method, 'POST');
    expect(request.headers['X-App-Id'], 'cvmate');
    expect(request.headers['Authorization'], 'Bearer old-token');

    final body = server.sentBodies.single;
    expect(body['action'], 'tailorCvForJob');
    expect(body['jobPost'], 'Flutter developer wanted.');
    expect(body['metadata'], containsPair('jobTitle', 'Flutter Developer'));
    final experiences = (body['cvData'] as Map)['experiences'] as List;
    expect((experiences.single as Map)['id'], 'exp-1');
    expect(remaining, [2]);
  });

  test('on 401 it refreshes the token and retries exactly once', () async {
    final server = FakeAiServer([
      FakeAiReply(401, aiErrorBody('unauthenticated')),
      FakeAiReply(200, aiSuccessBody('generateProfessionalSummary', _summary)),
    ]);

    final result = await serviceFor(
      server,
    ).generateProfessionalSummary(profile: _cv());

    expect(result, isA<Success<Object?>>());
    expect(tokenRefreshes, [false, true]);
    expect(server.requests.last.headers['Authorization'], 'Bearer fresh-token');

    final stillDenied = FakeAiServer([
      FakeAiReply(401, aiErrorBody('unauthenticated')),
    ]);
    final denied = await serviceFor(
      stillDenied,
    ).generateProfessionalSummary(profile: _cv());

    expect(stillDenied.requests, hasLength(2), reason: 'one retry only');
    expect(_code(denied), AiFailureCodes.authRequired);
  });

  test('401 reauth_required (account deletion) maps to its own code', () async {
    final server = FakeAiServer([
      FakeAiReply(401, aiErrorBody('reauth_required')),
      FakeAiReply(401, aiErrorBody('reauth_required')),
    ]);
    final client = AiServerClient(
      dio: server.dio(),
      readIdToken: ({bool forceRefresh = false}) async => 'token',
    );

    await expectLater(
      client.deleteJson('/v1/me'),
      throwsA(
        isA<AppException>().having(
          (error) => error.code,
          'code',
          AiFailureCodes.reauthRequired,
        ),
      ),
    );
    expect(server.requests.first.method, 'DELETE');
  });

  test('maps 402, 429, 503 and network errors to app failure codes', () async {
    final cases = {
      FakeAiReply(402, aiErrorBody('ai_quota')): AiFailureCodes.quotaExceeded,
      FakeAiReply(429, aiErrorBody('rate_limit')): AiFailureCodes.rateLimited,
      FakeAiReply(503, aiErrorBody('budget_exceeded')):
          AiFailureCodes.unavailable,
      const FakeAiReply.offline(): AiFailureCodes.offline,
      FakeAiReply(413, aiErrorBody('payload_too_large')):
          AiFailureCodes.tooLong,
    };

    for (final entry in cases.entries) {
      final result = await serviceFor(
        FakeAiServer([entry.key]),
      ).generateProfessionalSummary(profile: _cv());
      expect(_code(result), entry.value, reason: '${entry.key.status}');
    }
    expect(
      _message(
        await serviceFor(
          FakeAiServer([const FakeAiReply.offline()]),
        ).generateProfessionalSummary(profile: _cv()),
      ),
      AiFailureMessages.offline,
    );
    expect(remaining, [0], reason: 'a 402 sets the counter to zero');
  });

  test(
    'an over-limit job post fails fast with the limit and no request',
    () async {
      final server = FakeAiServer([
        FakeAiReply(200, aiSuccessBody('tailorCvForJob', const {})),
      ]);

      final result = await serviceFor(
        server,
      ).tailorCvForJob(profile: _cv(), jobPostText: 'a' * 135200);

      expect(_code(result), AiFailureCodes.tooLong);
      expect(
        _message(result),
        'This job post is too long: max 12,000 characters, yours is 135,200. '
        'Please cut about 123,200 characters.',
      );
      expect(server.requests, isEmpty);
      expect(tokenRefreshes, isEmpty, reason: 'no token read, no quota used');
    },
  );

  test(
    'a dropped connection is retried with the same idempotency key',
    () async {
      final server = FakeAiServer([
        const FakeAiReply.offline(),
        FakeAiReply(
          200,
          aiSuccessBody('generateProfessionalSummary', _summary),
        ),
      ]);
      final service = serviceFor(server);

      final result = await service.generateProfessionalSummary(profile: _cv());

      expect(result, isA<Success<Object?>>());
      expect(server.requests, hasLength(2));
      final keys = [
        for (final request in server.requests)
          request.headers['Idempotency-Key'],
      ];
      expect(keys.first, matches(RegExp(r'^[0-9a-f]{32}$')));
      expect(keys.last, keys.first, reason: 'the retry reuses the key');
      expect(remaining, [2]);

      await service.generateProfessionalSummary(profile: _cv());
      expect(
        server.requests.last.headers['Idempotency-Key'],
        isNot(keys.first),
        reason: 'a new request gets a new key',
      );
    },
  );

  test('HTTP errors are not retried; a lost connection gives up after 3 '
      'retries', () async {
    for (final reply in [
      FakeAiReply(503, aiErrorBody('ai_unavailable')),
      FakeAiReply(500, aiErrorBody('internal')),
    ]) {
      final server = FakeAiServer([reply]);
      await serviceFor(server).generateProfessionalSummary(profile: _cv());
      expect(server.requests, hasLength(1), reason: '${reply.status}');
    }

    final offline = FakeAiServer([const FakeAiReply.offline()]);
    final result = await serviceFor(
      offline,
    ).generateProfessionalSummary(profile: _cv());
    expect(offline.requests, hasLength(4));
    expect(_code(result), AiFailureCodes.offline);
    expect(_message(result), AiFailureMessages.offline);
  });

  test('a retry that gets through once the connection is back shows its result '
      'in place', () async {
    final server = FakeAiServer([
      const FakeAiReply.offline(),
      const FakeAiReply.offline(),
      const FakeAiReply.offline(),
      FakeAiReply(200, aiSuccessBody('generateProfessionalSummary', _summary)),
    ]);

    final result = await serviceFor(
      server,
    ).generateProfessionalSummary(profile: _cv());

    expect(
      result.when(
        success: (suggestion) => suggestion.suggestedText,
        failure: (failure) => failure.message,
      ),
      'Flutter developer who ships.',
    );
    expect(server.requests, hasLength(4));
    final keys = {
      for (final request in server.requests) request.headers['Idempotency-Key'],
    };
    expect(keys, hasLength(1), reason: 'one key across every retry');
  });

  test('a request that may have reached the server is never reported as '
      'offline', () async {
    final cases = {
      'dropped, then offline': [
        const FakeAiReply.dropped(),
        const FakeAiReply.offline(),
      ],
      'offline, then dropped on the last retry': [
        const FakeAiReply.offline(),
        const FakeAiReply.offline(),
        const FakeAiReply.offline(),
        const FakeAiReply.dropped(),
      ],
    };

    for (final entry in cases.entries) {
      final server = FakeAiServer(entry.value);
      final result = await serviceFor(
        server,
      ).generateProfessionalSummary(profile: _cv());

      expect(server.requests, hasLength(4), reason: entry.key);
      expect(_code(result), AiFailureCodes.unconfirmed, reason: entry.key);
      expect(
        _message(result),
        AiFailureMessages.unconfirmed,
        reason: entry.key,
      );
    }
  });
}

String? _code(Result<Object?> result) =>
    result.when(success: (_) => 'success', failure: (failure) => failure.code);

String _message(Result<Object?> result) => result.when(
  success: (_) => 'success',
  failure: (failure) => failure.message,
);
