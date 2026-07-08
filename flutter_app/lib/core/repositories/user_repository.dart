import 'package:service_marketplace/core/models/user_model.dart';
import 'package:service_marketplace/core/services/firestore_service.dart';

class UserRepository {
  final FirestoreService _db;
  static const _col = 'users';

  UserRepository(this._db);

  Future<User?> getUser(String uid) async {
    final doc = await _db.getDoc(_col, uid);
    return doc != null ? User.fromFirestore(doc) : null;
  }

  Future<void> updateProfile(String uid, Map<String, dynamic> fields) async {
    await _db.updateDoc(_col, uid, {
      ...fields,
      'updatedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<void> saveFcmToken(String uid, String token) async {
    await _db.updateDoc(_col, uid, {'fcmToken': token});
  }

  Stream<User?> streamUser(String uid) {
    return _db.streamDoc(_col, uid).map(
          (doc) => doc != null ? User.fromFirestore(doc) : null,
        );
  }
}
