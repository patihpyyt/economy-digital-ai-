class AuthIdentity {
  const AuthIdentity({
    required this.id,
    required this.email,
    required this.displayName,
    required this.isAdmin,
  });

  final String id;
  final String email;
  final String displayName;
  final bool isAdmin;
}

class RegistrationResult {
  const RegistrationResult({
    required this.identity,
    required this.requiresEmailConfirmation,
  });

  final AuthIdentity identity;
  final bool requiresEmailConfirmation;
}

enum AuthServiceEvent { passwordRecovery }

abstract interface class AuthService {
  AuthIdentity? get currentIdentity;

  String? get currentAccessToken;

  Stream<AuthServiceEvent> get authEvents;

  Future<AuthIdentity> signIn({
    required String email,
    required String password,
    required bool asAdmin,
  });

  Future<RegistrationResult> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> requestPasswordReset(String email);

  Future<void> updatePassword(String password);

  Future<void> verifyAdminSession();

  Future<void> signOut();
}

class AuthServiceException implements Exception {
  const AuthServiceException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
