import 'dart:io';

import 'package:careermatebd/features/auth/domain/entities/auth_user.dart';
import 'package:careermatebd/features/auth/domain/repositories/auth_repository.dart';
import 'package:careermatebd/features/cv_builder/data/datasources/cv_local_data_source.dart';
import 'package:careermatebd/features/cv_builder/data/datasources/cv_remote_data_source.dart';
import 'package:careermatebd/features/cv_builder/data/repositories/cv_repository_impl.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../helpers/memory_cv_layout_repository.dart';

const _layout = CvLayout(heading: StudioHeading.filled);

CvProfile _cv(String id) => CvProfile.empty().copyWith(id: id, title: id);

void main() {
  late Directory tempDir;
  late MemoryCvLayoutRepository layouts;
  late CvRepositoryImpl repo;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('cv_layout_link_test');
    Hive.init(tempDir.path);
  });

  setUp(() async {
    await (await Hive.openBox<String>('cv_profiles_box')).clear();
    layouts = MemoryCvLayoutRepository();
    repo = CvRepositoryImpl(
      localDataSource: const CvLocalDataSource(),
      remoteDataSource: _NoRemote(),
      authRepository: _SignedOut(),
      layoutRepository: layouts,
    );
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  test('deleting a CV deletes its layout and leaves the others', () async {
    await repo.saveCv(_cv('a'));
    await repo.saveCv(_cv('b'));
    await layouts.saveLayout('a', _layout);
    await layouts.saveLayout('b', _layout);

    await repo.deleteCv('a');

    expect(layouts.store.keys, ['b']);
  });

  test('clearing all CVs clears all layouts', () async {
    await repo.saveCv(_cv('a'));
    await layouts.saveLayout('a', _layout);

    await repo.clearAllCvs();

    expect(layouts.store, isEmpty);
  });

  test('a duplicated CV keeps the design', () async {
    await repo.saveCv(_cv('a'));
    await layouts.saveLayout('a', _layout);

    final copy = await repo.duplicateCv('a');

    expect(copy.id, isNot('a'));
    expect(layouts.store[copy.id], _layout);
  });

  test('a broken layout store never fails a CV delete, clear or '
      'duplicate', () async {
    await repo.saveCv(_cv('a'));
    await repo.saveCv(_cv('b'));
    layouts.failWrites = true;

    final copy = await repo.duplicateCv('a');
    expect(await repo.getCvById(copy.id), isNotNull);

    await repo.deleteCv('a');
    expect(await repo.getCvById('a'), isNull);

    await repo.clearAllCvs();
    expect(await repo.getAllCvs(), isEmpty);
  });
}

class _NoRemote implements CvRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _SignedOut implements AuthRepository {
  @override
  AuthUser? get currentUser => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
