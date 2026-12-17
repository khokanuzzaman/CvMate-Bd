import 'package:careermatebd/features/auth/data/repositories/firebase_auth_repository_impl.dart';
import 'package:careermatebd/shared/services/ai/ai_server_client.dart';
import 'package:careermatebd/shared/services/entitlement/ai_entitlement.dart';
import 'package:careermatebd/shared/services/entitlement/ai_entitlement_controller.dart';
import 'package:careermatebd/shared/services/entitlement/ai_entitlement_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_auth_repository.dart';
import '../../../helpers/fake_ai_server.dart';

class _Cache implements AiEntitlementCache {
  final Map<String, AiEntitlement> values = {};
  final Map<String, DateTime> checked = {};

  @override
  Future<AiEntitlement?> read(String uid) async => values[uid];

  @override
  Future<void> write(String uid, AiEntitlement entitlement) async =>
      values[uid] = entitlement;

  @override
  Future<DateTime?> readCheckedAt(String uid) async => checked[uid];

  @override
  Future<void> writeCheckedAt(String uid, DateTime at) async =>
      checked[uid] = at;

  @override
  Future<void> clear() async {
    values.clear();
    checked.clear();
  }
}

const _free = {'plan': 'free', 'actionsLeft': 5};
const _pro = {'plan': 'pro', 'proExpiresAt': 1795000000000, 'actionsLeft': 100};

/// One "app run": its own container over a shared server, cache and clock,
/// like closing and reopening the app.
class _Run {
  _Run(this.server, this.cache, this.auth, this.clock) {
    container = ProviderContainer(
      overrides: <Override>[
        entitlementFirebaseReadyProvider.overrideWithValue(true),
        entitlementClockProvider.overrideWithValue(() => clock.value),
        authRepositoryProvider.overrideWithValue(auth),
        aiEntitlementRepositoryProvider.overrideWithValue(
          AiEntitlementRepository(
            client: AiServerClient(
              dio: server.dio(),
              readIdToken: ({bool forceRefresh = false}) async => 'token',
            ),
            cache: cache,
          ),
        ),
      ],
    );
    container.listen(aiEntitlementProvider, (_, _) {});
  }

  final FakeAiServer server;
  final _Cache cache;
  final FakeAuthRepository auth;
  final _Clock clock;
  late final ProviderContainer container;

  /// Sync calls the shared server has seen so far, across runs.
  int get syncCalls => server.requests
      .where((r) => r.path == AiEntitlementRepository.syncPath)
      .length;

  Future<void> settle() async {
    for (var i = 0; i < 5; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  bool? get isPro => container.read(aiEntitlementProvider).asData?.value?.isPro;
}

class _Clock {
  DateTime value = DateTime.utc(2026, 12, 17, 8);
}

void main() {
  late FakeAiServer server;
  late _Cache cache;
  late FakeAuthRepository auth;
  late _Clock clock;

  setUp(() {
    // The plain read says free until a purchase sync makes the server grant
    // Pro, like a plan the store webhook never delivered.
    var granted = false;
    server = FakeAiServer.handler((request) {
      if (request.path == AiEntitlementRepository.syncPath) {
        granted = true;
      }
      return FakeAiReply(200, granted ? _pro : _free);
    });
    cache = _Cache();
    auth = FakeAuthRepository();
    clock = _Clock();
  });
  tearDown(() => auth.dispose());

  test(
    'signing in checks the purchase and shows Pro without Restore',
    () async {
      final run = _Run(server, cache, auth, clock);
      addTearDown(run.container.dispose);
      await run.settle();
      expect(run.syncCalls, 0, reason: 'nobody is signed in');

      await auth.signInWithEmailAndPassword(
        email: 'a@b.co',
        password: 'secret12',
      );
      await run.settle();

      expect(run.syncCalls, 1);
      expect(run.isPro, isTrue);
      expect(cache.checked['signed-in-user'], clock.value);
    },
  );

  test('app start repeats the check at most every 6 hours', () async {
    await auth.signInWithEmailAndPassword(
      email: 'a@b.co',
      password: 'secret12',
    );

    final first = _Run(server, cache, auth, clock);
    await first.settle();
    first.container.dispose();
    expect(first.syncCalls, 1);

    clock.value = clock.value.add(const Duration(hours: 5));
    final tooSoon = _Run(server, cache, auth, clock);
    addTearDown(tooSoon.container.dispose);
    await tooSoon.settle();
    expect(tooSoon.syncCalls, 1, reason: 'no new check inside the window');
    expect(tooSoon.isPro, isTrue, reason: 'the cached plan still shows');
    tooSoon.container.dispose();

    clock.value = clock.value.add(const Duration(hours: 2)); // 7 h after #1
    final later = _Run(server, cache, auth, clock);
    addTearDown(later.container.dispose);
    await later.settle();
    expect(later.syncCalls, 2, reason: 'a second check once 6 h passed');
  });
}
