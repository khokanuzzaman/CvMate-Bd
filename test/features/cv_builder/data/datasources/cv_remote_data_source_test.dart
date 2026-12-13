// Test doubles for Firestore types the SDK marks @sealed (fake_cloud_firestore
// is not a dependency); they are never used outside this file.
// ignore_for_file: subtype_of_sealed_class


import 'package:careermatebd/features/cv_builder/data/datasources/cv_remote_data_source.dart';
import 'package:careermatebd/features/cv_builder/data/dtos/cv_profile_dto.dart';
import 'package:careermatebd/features/cv_builder/domain/entities/cv_profile.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

/// Regression for the QA finding where another account's CVs showed up in
/// `qa.pro`'s list after a cloud pull: the pull must only ever touch
/// `users/<uid>/cvs` of the uid it is given.
void main() {
  test('fetchAll reads only users/<uid>/cvs of the given uid', () async {
    final firestore = _RecordingFirestore({
      'users/account-a/cvs': [_dto('a1').toMap()],
      'users/account-b/cvs': [_dto('b1').toMap()],
    });

    final cvs = await CvRemoteDataSource(firestore).fetchAll('account-a');

    expect(cvs.map((dto) => dto.profile.id), ['a1']);
    expect(firestore.readPaths, ['users/account-a/cvs']);
  });

  test('fetchAll refuses an empty uid instead of reading another path', () {
    final firestore = _RecordingFirestore(const {});

    expect(
      () => CvRemoteDataSource(firestore).fetchAll(''),
      throwsArgumentError,
    );
    expect(firestore.readPaths, isEmpty);
  });
}

CvProfileDto _dto(String id) => CvProfileDto(
  CvProfile.empty().copyWith(
    id: id,
    title: 'CV $id',
    createdAt: DateTime(2026, 11, 19),
    updatedAt: DateTime(2026, 11, 19),
  ),
);

/// Minimal Firestore double: resolves `collection/doc/collection` chains to a
/// path and records every collection that is read.
class _RecordingFirestore implements FirebaseFirestore {
  _RecordingFirestore(this.collections);

  final Map<String, List<Map<String, dynamic>>> collections;
  final List<String> readPaths = [];

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _Collection(this, path);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Collection implements CollectionReference<Map<String, dynamic>> {
  _Collection(this._db, this.path);

  final _RecordingFirestore _db;

  @override
  final String path;

  @override
  DocumentReference<Map<String, dynamic>> doc([String? id]) =>
      _Doc(_db, '$path/$id');

  @override
  Future<QuerySnapshot<Map<String, dynamic>>> get([GetOptions? options]) async {
    _db.readPaths.add(path);
    return _Snapshot(_db.collections[path] ?? const []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Doc implements DocumentReference<Map<String, dynamic>> {
  _Doc(this._db, this.path);

  final _RecordingFirestore _db;

  @override
  final String path;

  @override
  CollectionReference<Map<String, dynamic>> collection(String name) =>
      _Collection(_db, '$path/$name');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Snapshot implements QuerySnapshot<Map<String, dynamic>> {
  _Snapshot(List<Map<String, dynamic>> rows)
    : docs = [for (final row in rows) _DocSnapshot(row)];

  @override
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _DocSnapshot implements QueryDocumentSnapshot<Map<String, dynamic>> {
  _DocSnapshot(this._data);

  final Map<String, dynamic> _data;

  @override
  Map<String, dynamic> data() => _data;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
