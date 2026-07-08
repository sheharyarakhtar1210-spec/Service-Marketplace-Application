import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Single document ────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> getDoc(String collection, String id) async {
    final snap = await _db.collection(collection).doc(id).get();
    if (!snap.exists) return null;
    return {'id': snap.id, ...snap.data()!};
  }

  Future<void> setDoc(
    String collection,
    String id,
    Map<String, dynamic> data, {
    bool merge = true,
  }) async {
    await _db
        .collection(collection)
        .doc(id)
        .set(data, SetOptions(merge: merge));
  }

  Future<String> addDoc(String collection, Map<String, dynamic> data) async {
    final ref = await _db.collection(collection).add(data);
    return ref.id;
  }

  Future<void> updateDoc(
    String collection,
    String id,
    Map<String, dynamic> data,
  ) async {
    await _db.collection(collection).doc(id).update(data);
  }

  Future<void> deleteDoc(String collection, String id) async {
    await _db.collection(collection).doc(id).delete();
  }

  // ── Collection query ───────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getCollection(
    String collection, {
    List<({String field, dynamic value})> where = const [],
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    Query<Map<String, dynamic>> q = _db.collection(collection);

    for (final w in where) {
      q = q.where(w.field, isEqualTo: w.value);
    }
    if (orderBy != null) q = q.orderBy(orderBy, descending: descending);
    if (limit != null) q = q.limit(limit);

    final snap = await q.get();
    return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  /// Same as [getCollection] but supports multiple field filters with
  /// different operators (isEqualTo, isGreaterThan, arrayContains, etc.)
  Future<List<Map<String, dynamic>>> queryCollection(
    String collection, {
    Query<Map<String, dynamic>> Function(
            CollectionReference<Map<String, dynamic>>)?
        builder,
  }) async {
    final col = _db.collection(collection);
    final q = builder != null ? builder(col) : col;
    final snap = await q.get();
    return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  // ── Real-time streams ──────────────────────────────────────────────────────

  Stream<Map<String, dynamic>?> streamDoc(String collection, String id) {
    return _db.collection(collection).doc(id).snapshots().map((snap) {
      if (!snap.exists) return null;
      return {'id': snap.id, ...snap.data()!};
    });
  }

  Stream<List<Map<String, dynamic>>> streamCollection(
    String collection, {
    List<({String field, dynamic value})> where = const [],
    String? orderBy,
    bool descending = false,
    int? limit,
  }) {
    Query<Map<String, dynamic>> q = _db.collection(collection);
    for (final w in where) {
      q = q.where(w.field, isEqualTo: w.value);
    }
    if (orderBy != null) q = q.orderBy(orderBy, descending: descending);
    if (limit != null) q = q.limit(limit);

    return q.snapshots().map(
          (snap) =>
              snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
        );
  }

  // ── Sub-collections ────────────────────────────────────────────────────────

  Future<List<Map<String, dynamic>>> getSubCollection(
    String collection,
    String docId,
    String subCollection, {
    String? orderBy,
    bool descending = false,
    int? limit,
  }) async {
    Query<Map<String, dynamic>> q =
        _db.collection(collection).doc(docId).collection(subCollection);
    if (orderBy != null) q = q.orderBy(orderBy, descending: descending);
    if (limit != null) q = q.limit(limit);
    final snap = await q.get();
    return snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
  }

  Future<String> addSubDoc(
    String collection,
    String docId,
    String subCollection,
    Map<String, dynamic> data,
  ) async {
    final ref = await _db
        .collection(collection)
        .doc(docId)
        .collection(subCollection)
        .add(data);
    return ref.id;
  }

  Stream<List<Map<String, dynamic>>> streamSubCollection(
    String collection,
    String docId,
    String subCollection, {
    String? orderBy,
    bool descending = false,
  }) {
    Query<Map<String, dynamic>> q =
        _db.collection(collection).doc(docId).collection(subCollection);
    if (orderBy != null) q = q.orderBy(orderBy, descending: descending);
    return q.snapshots().map(
          (snap) =>
              snap.docs.map((d) => {'id': d.id, ...d.data()}).toList(),
        );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Firestore server timestamp.
  static FieldValue get serverTimestamp => FieldValue.serverTimestamp();

  /// Increment a numeric field atomically.
  static FieldValue increment(num value) => FieldValue.increment(value);

  /// Add elements to an array field atomically.
  static FieldValue arrayUnion(List<dynamic> elements) =>
      FieldValue.arrayUnion(elements);

  /// Remove elements from an array field atomically.
  static FieldValue arrayRemove(List<dynamic> elements) =>
      FieldValue.arrayRemove(elements);
}
