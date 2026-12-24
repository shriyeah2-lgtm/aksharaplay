import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class SecureStore {
  static const _storage = FlutterSecureStorage();
  static const _kToken = 'ak_jwt_token';
  static const _kRole = 'ak_role';
  static const _kBaseUrl = 'ak_base_url';
  static const _kDeviceId = 'ak_device_id';
  static const _kChildId = 'ak_child_id';

  /// Default backend URL: localhost:8000 on Web, 10.0.2.2:8000 on Android emulator.
  static const defaultBaseUrl = kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';

  Future<void> saveSession({required String token, required String role, String? childId}) async {
    await _storage.write(key: _kToken, value: token);
    await _storage.write(key: _kRole, value: role);
    if (childId != null) {
      await _storage.write(key: _kChildId, value: childId);
    }
  }

  Future<String?> getToken() => _storage.read(key: _kToken);
  Future<String?> getRole() => _storage.read(key: _kRole);
  Future<String?> getChildId() => _storage.read(key: _kChildId);

  Future<void> clearSession() async {
    await _storage.delete(key: _kToken);
    await _storage.delete(key: _kRole);
    await _storage.delete(key: _kChildId);
  }

  Future<String> getBaseUrl() async {
    final saved = await _storage.read(key: _kBaseUrl);
    return (saved != null && saved.trim().isNotEmpty) ? saved.trim() : defaultBaseUrl;
  }

  Future<void> setBaseUrl(String url) => _storage.write(key: _kBaseUrl, value: url.trim());

  Future<String> getOrCreateDeviceId() async {
    final existing = await _storage.read(key: _kDeviceId);
    if (existing != null && existing.isNotEmpty) return existing;
    final id = 'device-${const Uuid().v4().substring(0, 12)}';
    await _storage.write(key: _kDeviceId, value: id);
    return id;
  }
}
