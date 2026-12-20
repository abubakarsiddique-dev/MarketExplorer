/// Authenticated user session returned by POST /auth/login.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.userId,
    this.businessId,
    this.email,
  });

  final String accessToken;
  final int userId;
  final int? businessId; // null for customer accounts
  final String? email;

  AuthSession copyWith({
    String? email,
  }) {
    return AuthSession(
      accessToken: accessToken,
      userId: userId,
      businessId: businessId,
      email: email ?? this.email,
    );
  }

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['access_token'] as String,
      userId: json['user_id'] as int,
      businessId: json['business_id'] as int?,
    );
  }
}
