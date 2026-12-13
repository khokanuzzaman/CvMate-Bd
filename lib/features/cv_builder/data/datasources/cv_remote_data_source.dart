import 'package:careermatebd/features/cv_builder/data/dtos/cv_profile_dto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

final cvRemoteDataSourceProvider = Provider<CvRemoteDataSource>((ref) {
  return CvRemoteDataSource(ref.watch(firebaseFirestoreProvider));
});

/// Cloud mirror for CV profiles, stored per user at `users/{uid}/cvs/{cvId}`.
///
/// Reuses [CvProfileDto] for (de)serialization so the cloud copy uses the exact
/// same field format as the local Hive copy. All access is namespaced by uid;
/// callers must pass the signed-in user's uid and never a shared/other uid.
///
/// TODO(sync): cover letters and job-tracker data are NOT synced yet. When they
/// are, add sibling collections under `users/{uid}/` (e.g. `cover_letters`,
/// `job_applications`) rather than widening this CV-only source.
class CvRemoteDataSource {
  const CvRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _cvCollection(String uid) {
    // An empty uid would point at another path (or Firestore's auto-id doc):
    // fail loudly rather than read or write CVs that are not this user's.
    if (uid.trim().isEmpty) {
      throw ArgumentError.value(uid, 'uid', 'must be the signed-in user uid');
    }
    return _firestore.collection('users').doc(uid).collection('cvs');
  }

  Future<void> upsert(String uid, CvProfileDto dto) {
    return _cvCollection(uid).doc(dto.profile.id).set(dto.toMap());
  }

  Future<void> delete(String uid, String id) {
    return _cvCollection(uid).doc(id).delete();
  }

  /// Deletes every CV backup of [uid] and the `users/{uid}` document
  /// (account deletion).
  Future<void> deleteAllForUser(String uid) async {
    await deleteAllCvs(uid);
    await _firestore.collection('users').doc(uid).delete();
  }

  /// Deletes every CV backup of [uid] ("Clear all data" with the cloud
  /// backup). Batches stay under Firestore's 500-write limit.
  Future<void> deleteAllCvs(String uid) async {
    final docs = (await _cvCollection(uid).get()).docs;
    const chunk = 400;
    for (var start = 0; start < docs.length; start += chunk) {
      final batch = _firestore.batch();
      for (final doc in docs.skip(start).take(chunk)) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }

  Future<List<CvProfileDto>> fetchAll(String uid) async {
    final snapshot = await _cvCollection(uid).get();
    return snapshot.docs
        .map((doc) => CvProfileDto.fromMap(doc.data()))
        .toList();
  }
}
