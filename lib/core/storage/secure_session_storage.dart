import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class SecureSessionStorage {
  Future<void> writeToken(String token);
  Future<String?> readToken();
  Future<void> clear();
}

final class FlutterSecureSessionStorage implements SecureSessionStorage {
  FlutterSecureSessionStorage(this._storage);

  final FlutterSecureStorage _storage;
  static const _tokenKey = 'session_token';

  @override
  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  @override
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  @override
  Future<void> clear() => _storage.delete(key: _tokenKey);
}
