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
      email: stored.email,
    );
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final repo = ref.read(authRepositoryProvider);
    final storage = ref.read(tokenStorageProvider);

    final session = await repo.login(email: email, password: password);
    final sessionWithEmail = session.copyWith(email: email);
    await storage.save(
      accessToken: sessionWithEmail.accessToken,
      userId: sessionWithEmail.userId,
      businessId: sessionWithEmail.businessId,
      email: sessionWithEmail.email,
    );
    state = AsyncData(sessionWithEmail);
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
