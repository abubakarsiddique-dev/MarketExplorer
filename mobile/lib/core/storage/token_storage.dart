import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Stored authentication values read from secure storage.
class StoredSession {
  const StoredSession({
    required this.accessToken,
    required this.userId,
    this.businessId,
    this.email,
  });

  final String accessToken;
  final int userId;
  final int? businessId;
  final String? email;
}

/// Persists the active auth session in platform secure storage.
class TokenStorage {
  TokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'access_token';
  static const _userIdKey = 'user_id';
  static const _businessIdKey = 'business_id';
  static const _emailKey = 'user_email';

  Future<void> save({
    required String accessToken,
    required int userId,
    int? businessId,
    String? email,
  }) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _userIdKey, value: userId.toString());
    if (businessId != null) {
      await _storage.write(key: _businessIdKey, value: businessId.toString());
    } else {
      await _storage.delete(key: _businessIdKey);
    }
    if (email != null && email.isNotEmpty) {
      await _storage.write(key: _emailKey, value: email);
    } else {
      await _storage.delete(key: _emailKey);
    }
  }

  Future<String?> readAccessToken() {
    return _storage.read(key: _accessTokenKey);
  }

  Future<StoredSession?> readSession() async {
    final token = await _storage.read(key: _accessTokenKey);
    final userIdRaw = await _storage.read(key: _userIdKey);
    if (token == null || token.isEmpty || userIdRaw == null) {
      return null;
    }

    final userId = int.tryParse(userIdRaw);
    if (userId == null) return null;

    final businessIdRaw = await _storage.read(key: _businessIdKey);
    final businessId =
        businessIdRaw != null ? int.tryParse(businessIdRaw) : null;
    final email = await _storage.read(key: _emailKey);

    return StoredSession(
      accessToken: token,
      userId: userId,
      businessId: businessId,
      email: email,
    );
  }

  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _userIdKey);
    await _storage.delete(key: _businessIdKey);
    await _storage.delete(key: _emailKey);
  }
}

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(const FlutterSecureStorage());
});
