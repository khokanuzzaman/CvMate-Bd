import 'dart:io';

import 'package:careermatebd/features/auth/domain/entities/auth_user.dart';
import 'package:careermatebd/features/auth/domain/repositories/auth_repository.dart';
import 'package:careermatebd/features/cv_builder/data/datasources/cv_local_data_source.dart';
import 'package:careermatebd/features/cv_builder/data/datasources/cv_remote_data_source.dart';
import 'package:careermatebd/features/cv_builder/data/dtos/cv_profile_dto.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

const _boxName = 'cv_profiles_box';

CvProfile _cv(String id) => CvProfile.empty().copyWith(
  id: id,
  title: 'CV $id',
  createdAt: DateTime(2024, 1, 1),
  updatedAt: DateTime(2024, 5, 1),
);

Future<void> _flushMirror() =>
    Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  late Directory tempDir;
  late _FakeRemote remote;
  late _SwitchableAuth auth;
  late CvRepositoryImpl repo;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('cv_owner_test');
    Hive.init(tempDir.path);
  });

  setUp(() async {
    await (await Hive.openBox<String>(_boxName)).clear();
    remote = _FakeRemote();
    auth = _SwitchableAuth();
    repo = CvRepositoryImpl(
      localDataSource: const CvLocalDataSource(),
      remoteDataSource: remote,
      authRepository: auth,
    );
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  Future<List<String>> visibleIds() async =>
      (await repo.getAllCvs()).map((cv) => cv.id).toList();

  test('an account CV is hidden from the guest after logout, is not adopted '
      'by the next account, and comes back for its owner', () async {
    auth.uid = 'account-a';
    await repo.saveCv(_cv('a1'));
    await _flushMirror();

    auth.uid = null; // log out
    expect(await visibleIds(), isEmpty);
    expect(await repo.getCvById('a1'), isNull);

    auth.uid = 'account-b'; // next account signs in on the same device
    await repo.pullAndReconcile();
    expect(await visibleIds(), isEmpty);
    expect(remote.store['account-b'] ?? const {}, isNot(contains('a1')));

    auth.uid = 'account-a';
    expect(await visibleIds(), ['a1']);
  });

  test('a guest CV is adopted by the first account and then belongs to '
      'it', () async {
    await repo.saveCv(_cv('g1')); // guest, signed out
    expect(await visibleIds(), ['g1']);

    auth.uid = 'account-a';
    await repo.pullAndReconcile();
    expect(await visibleIds(), ['g1']);
    expect(remote.store['account-a'], contains('g1'));

    auth.uid = null;
    expect(await visibleIds(), isEmpty);

    auth.uid = 'account-b';
    await repo.pullAndReconcile();
    expect(await visibleIds(), isEmpty);
    expect(remote.store['account-b'] ?? const {}, isNot(contains('g1')));
  });

  test('after an account switch the pull reads only the new account and '
      'never shows or uploads the previous account CVs', () async {
    remote.store['account-a'] = {'a1': CvProfileDto(_cv('a1'))};
    remote.store['account-b'] = {'b1': CvProfileDto(_cv('b1'))};

    auth.uid = 'account-a';
    await repo.pullAndReconcile();
    expect(await visibleIds(), ['a1']);

    auth.uid = null; // log out
    auth.uid = 'account-b';
    remote.reads.clear();
    await repo.pullAndReconcile();
    await _flushMirror();

    expect(remote.reads, ['account-b']);
    expect(await visibleIds(), ['b1']);
    expect(remote.store['account-b']!.keys, ['b1']);
    expect(remote.store['account-a']!.keys, ['a1']);
  });
}

class _SwitchableAuth implements AuthRepository {
  String? uid;

  @override
  AuthUser? get currentUser {
    final id = uid;
    return id == null ? null : AuthUser(uid: id, email: '$id@example.com');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRemote implements CvRemoteDataSource {
  final Map<String, Map<String, CvProfileDto>> store = {};
  final List<String> reads = [];

  @override
  Future<void> upsert(String uid, CvProfileDto dto) async {
    (store[uid] ??= {})[dto.profile.id] = dto;
  }

  @override
  Future<List<CvProfileDto>> fetchAll(String uid) async {
    reads.add(uid);
    return store[uid]?.values.toList() ?? const [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
