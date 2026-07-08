import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseStorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // ── Upload ─────────────────────────────────────────────────────────────────

  /// Uploads [file] to [storagePath] and returns its public download URL.
  ///
  /// [onProgress] is called with a 0.0–1.0 fraction as the upload proceeds.
  Future<String> uploadFile(
    String storagePath,
    File file, {
    void Function(double progress)? onProgress,
  }) async {
    final ref = _storage.ref(storagePath);
    final task = ref.putFile(file);

    if (onProgress != null) {
      task.snapshotEvents.listen((snapshot) {
        if (snapshot.totalBytes > 0) {
          onProgress(snapshot.bytesTransferred / snapshot.totalBytes);
        }
      });
    }

    await task;
    return ref.getDownloadURL();
  }

  /// Uploads raw bytes (e.g. from image picker web / memory).
  Future<String> uploadBytes(
    String storagePath,
    List<int> bytes, {
    String? contentType,
  }) async {
    final ref = _storage.ref(storagePath);
    final metadata = contentType != null
        ? SettableMetadata(contentType: contentType)
        : null;
    await ref.putData(Uint8List.fromList(bytes), metadata);
    return ref.getDownloadURL();
  }

  // ── Delete ─────────────────────────────────────────────────────────────────

  Future<void> deleteFile(String storagePath) async {
    try {
      await _storage.ref(storagePath).delete();
    } on FirebaseException catch (e) {
      // Ignore "object not found" errors — file may already be gone.
      if (e.code != 'object-not-found') rethrow;
    }
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  /// Constructs a unique storage path for a user's profile photo.
  static String profilePhotoPath(String uid) => 'users/$uid/profile.jpg';

  /// Constructs a storage path for a service image.
  static String serviceImagePath(String serviceId, String fileName) =>
      'services/$serviceId/$fileName';
}
