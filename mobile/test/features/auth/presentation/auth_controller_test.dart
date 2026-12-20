import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile/core/api/api_exception.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/features/auth/data/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_session.dart';
import 'package:mobile/features/auth/presentation/auth_controller.dart';

class _InMemoryTokenStorage extends TokenStorage {
  _InMemoryTokenStorage([this._session]) : super(const FlutterSecureStorage());

  StoredSession? _session;

  @override
  Future<void> save({
    required String accessToken,
    required int userId,
    int? businessId,
    String? email,
  }) async {
    _session = StoredSession(
      accessToken: accessToken,
      userId: userId,
      businessId: businessId,
      email: email,
    );
  }

  @override
  Future<StoredSession?> readSession() async => _session;

  @override
  Future<String?> readAccessToken() async => _session?.accessToken;

  @override
  Future<void> clear() async {
    _session = null;
  }
}

class _FakeAuthRepository extends AuthRepository {
  _FakeAuthRepository({this.sessionToReturn, this.errorToThrow})
      : super(Dio());

  final AuthSession? sessionToReturn;
  final Object? errorToThrow;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return sessionToReturn!;
  }
}

void main() {
  group('AuthController', () {
    test('restores a saved session on build', () async {
      final storage = _InMemoryTokenStorage(
        const StoredSession(
          accessToken: 'saved-token',
          userId: 1,
          businessId: 2,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
        ],
      );
      addTearDown(container.dispose);

      final session = await container.read(authControllerProvider.future);

      expect(session, isNotNull);
      expect(session!.accessToken, 'saved-token');
      expect(session.userId, 1);
      expect(session.businessId, 2);
    });

    test('login saves session and logout clears it', () async {
      final storage = _InMemoryTokenStorage();
      final repo = _FakeAuthRepository(
        sessionToReturn: const AuthSession(
          accessToken: 'new-token',
          userId: 7,
          businessId: 9,
        ),
      );
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      expect(await container.read(authControllerProvider.future), isNull);

      final controller = container.read(authControllerProvider.notifier);
      await controller.login(email: 'a@b.com', password: 'secret');

      final loggedIn = container.read(authControllerProvider).value;
      expect(loggedIn?.accessToken, 'new-token');
      expect((await storage.readSession())?.accessToken, 'new-token');

      await controller.logout();

      expect(container.read(authControllerProvider).value, isNull);
      expect(await storage.readSession(), isNull);
    });

    test('failed login keeps state unauthenticated and exposes error',
        () async {
      final storage = _InMemoryTokenStorage();
      final repo = _FakeAuthRepository(
        errorToThrow: const ApiException('Invalid credentials', statusCode: 401),
      );
      final container = ProviderContainer(
        overrides: [
          tokenStorageProvider.overrideWithValue(storage),
          authRepositoryProvider.overrideWithValue(repo),
        ],
      );
      addTearDown(container.dispose);

      expect(await container.read(authControllerProvider.future), isNull);

      final controller = container.read(authControllerProvider.notifier);
      await expectLater(
        () => controller.login(email: 'a@b.com', password: 'wrong'),
        throwsA(isA<ApiException>()),
      );

      expect(container.read(authControllerProvider).value, isNull);
      expect(await storage.readSession(), isNull);
    });
  });
}
