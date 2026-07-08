import 'package:hive/hive.dart';

class StorageHelper {
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'user_id';
  static const String _userRoleKey = 'user_role';

  static Future<void> init() async {
    await Hive.openBox('auth');
  }

  static Future<void> saveToken(String token) async {
    final box = await Hive.openBox('auth');
    await box.put(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final box = await Hive.openBox('auth');
    return box.get(_tokenKey);
  }

  static Future<void> clearToken() async {
    final box = await Hive.openBox('auth');
    await box.delete(_tokenKey);
    await box.delete(_userIdKey);
    await box.delete(_userRoleKey);
  }

  static Future<void> saveUserId(String userId) async {
    final box = await Hive.openBox('auth');
    await box.put(_userIdKey, userId);
  }

  static Future<String?> getUserId() async {
    final box = await Hive.openBox('auth');
    return box.get(_userIdKey);
  }

  static Future<void> saveUserRole(String role) async {
    final box = await Hive.openBox('auth');
    await box.put(_userRoleKey, role);
  }

  static Future<String?> getUserRole() async {
    final box = await Hive.openBox('auth');
    return box.get(_userRoleKey);
  }
}
