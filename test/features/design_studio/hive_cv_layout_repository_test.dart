import 'dart:convert';
import 'dart:io';

import 'package:careermatebd/features/design_studio/data/repositories/hive_cv_layout_repository.dart';
import 'package:careermatebd/features/design_studio/domain/entities/cv_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';

const _layout = CvLayout(
  accent: 0x1F3A5F,
  heading: StudioHeading.leftBar,
  columns: StudioColumns.sidebarLeft,
  sidebar: ['skills', 'languages'],
  main: ['summary', 'experience'],
  skills: StudioSkills.chips,
);

void main() {
  late Directory tempDir;
  const repo = HiveCvLayoutRepository();

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('cv_layout_test');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    if (Hive.isBoxOpen(HiveCvLayoutRepository.boxName)) {
      await Hive.box<String>(HiveCvLayoutRepository.boxName).deleteFromDisk();
    }
  });

  tearDownAll(() async {
    await Hive.deleteFromDisk();
    await tempDir.delete(recursive: true);
  });

  test('a saved layout is read back equal, per CV id', () async {
    await HiveCvLayoutRepository.openBox();

    await repo.saveLayout('cv-1', _layout);

    expect(await repo.getLayout('cv-1'), _layout);
    expect(await repo.getLayout('cv-2'), isNull);
  });

  test('a corrupt or newer-schema record reads as no layout', () async {
    await HiveCvLayoutRepository.openBox();
    final box = Hive.box<String>(HiveCvLayoutRepository.boxName);
    await box.put('broken', '{not json');
    await box.put(
      'newer',
      jsonEncode({..._layout.toJson(), 'schemaVersion': 99}),
    );

    expect(await repo.getLayout('broken'), isNull);
    expect(await repo.getLayout('newer'), isNull);
  });

  test('copy, delete and clear all', () async {
    await HiveCvLayoutRepository.openBox();
    await repo.saveLayout('cv-1', _layout);

    await repo.copyLayout(from: 'cv-1', to: 'cv-2');
    await repo.copyLayout(from: 'none', to: 'cv-3');
    expect(await repo.getLayout('cv-2'), _layout);
    expect(await repo.getLayout('cv-3'), isNull);

    await repo.deleteLayout('cv-1');
    expect(await repo.getLayout('cv-1'), isNull);

    await repo.clearAll();
    expect(await repo.getLayout('cv-2'), isNull);
  });

  test('where the box is not open (release builds), nothing is stored or '
      'read', () async {
    await repo.saveLayout('cv-1', _layout);
    expect(await repo.getLayout('cv-1'), isNull);
    await repo.deleteLayout('cv-1');
    await repo.clearAll();

    // Not created by the calls above either.
    expect(Hive.isBoxOpen(HiveCvLayoutRepository.boxName), isFalse);
    expect(await Hive.boxExists(HiveCvLayoutRepository.boxName), isFalse);
  });
}
