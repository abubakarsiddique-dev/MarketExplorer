import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/token_storage.dart';
import '../data/auth_repository.dart';
import '../domain/auth_session.dart';

/// Manages the current authentication session and persists it in TokenStorage.
class AuthController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final storage = ref.watch(tokenStorageProvider);
    final stored = await storage.readSession();
    if (stored == null) return null;

    return AuthSession(
      accessToken: stored.accessToken,
      userId: stored.userId,
      businessId: stored.businessId,
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final storage = ref.read(tokenStorageProvider);

    final session = await repo.login(email: email, password: password);
    await storage.save(
      accessToken: session.accessToken,
      userId: session.userId,
      businessId: session.businessId,
    );
    state = AsyncData(session);
  }

  Future<void> logout() async {
    final storage = ref.read(tokenStorageProvider);
    await storage.clear();
    state = const AsyncData(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(
  AuthController.new,
);
