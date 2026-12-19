import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_service.dart';

class SupabaseAuthService implements AuthService {
  SupabaseAuthService({
    required SupabaseClient client,
    required String backendApiUrl,
    this.passwordResetRedirect,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client() {
    _client = client;
    _backendApiUrl = backendApiUrl;
  }

  late final SupabaseClient _client;
  late final String _backendApiUrl;
  final String? passwordResetRedirect;
  final http.Client _httpClient;

  @override
  Stream<AuthServiceEvent> get authEvents => _client.auth.onAuthStateChange
      .where((state) => state.event == AuthChangeEvent.passwordRecovery)
      .map((_) => AuthServiceEvent.passwordRecovery);

  @override
  AuthIdentity? get currentIdentity {
    final user = _client.auth.currentUser;
    return user == null ? null : _identityFrom(user);
  }

  @override
  String? get currentAccessToken => _client.auth.currentSession?.accessToken;

  @override
  Future<AuthIdentity> signIn({
    required String email,
    required String password,
    required bool asAdmin,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      final user = response.user;
      if (user == null || response.session == null) {
        throw const AuthServiceException(
          'Supabase tidak mengembalikan sesi login.',
        );
      }

      final identity = _identityFrom(user);
      if (asAdmin) {
        try {
          await verifyAdminSession();
        } on AuthServiceException {
          await signOut();
          rethrow;
        }
      } else if (identity.isAdmin) {
        await signOut();
        throw const AuthServiceException(
          'Gunakan halaman login Admin untuk akun ini.',
        );
      }

      return identity;
    } on AuthException catch (error) {
      throw AuthServiceException(_authErrorMessage(error));
    }
  }

  @override
  Future<RegistrationResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
      final user = response.user;
      if (user == null) {
        throw const AuthServiceException(
          'Supabase tidak mengembalikan data akun.',
        );
      }

      return RegistrationResult(
        identity: _identityFrom(user),
        requiresEmailConfirmation: response.session == null,
      );
    } on AuthException catch (error) {
      throw AuthServiceException(_authErrorMessage(error));
    }
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email,
        redirectTo: passwordResetRedirect,
      );
    } on AuthException catch (error) {
      throw AuthServiceException(_authErrorMessage(error));
    }
  }

  @override
  Future<void> updatePassword(String password) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: password));
    } on AuthException catch (error) {
      throw AuthServiceException(_authErrorMessage(error));
    }
  }

  @override
  Future<void> verifyAdminSession() async {
    final accessToken = _client.auth.currentSession?.accessToken;
    if (accessToken == null) {
      throw const AuthServiceException('Sesi login tidak ditemukan.');
    }

    final uri = Uri.parse(_backendApiUrl).resolve('/api/v1/auth/admin/verify');
    late final http.Response response;
    try {
      response = await _httpClient
          .get(uri, headers: {'Authorization': 'Bearer $accessToken'})
          .timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const AuthServiceException(
        'Verifikasi admin melewati batas waktu.',
      );
    } on http.ClientException {
      throw const AuthServiceException(
        'Backend tidak dapat dihubungi untuk memverifikasi admin.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) return;

    final detail = _responseDetail(response.body);
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw AuthServiceException(
        detail ?? 'Akun ini tidak memiliki akses Super Admin.',
        statusCode: response.statusCode,
      );
    }
    throw AuthServiceException(
      detail ?? 'Verifikasi admin gagal (HTTP ${response.statusCode}).',
    );
  }

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on AuthException catch (error) {
      throw AuthServiceException(_authErrorMessage(error));
    }
  }

  AuthIdentity _identityFrom(User user) {
    final metadata = user.userMetadata ?? const <String, dynamic>{};
    final fullName = metadata['full_name'] ?? metadata['name'];
    return AuthIdentity(
      id: user.id,
      email: user.email ?? '',
      displayName: fullName is String ? fullName : '',
      isAdmin: user.appMetadata['role'] == 'superadmin',
    );
  }

  String? _responseDetail(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['detail'] is String) {
        return decoded['detail'] as String;
      }
    } on FormatException {
      return null;
    }
    return null;
  }

  String _authErrorMessage(AuthException error) {
    final message = error.message.toLowerCase();
    if (message.contains('invalid login credentials')) {
      return 'Email atau password salah.';
    }
    if (message.contains('email not confirmed')) {
      return 'Verifikasi email Anda sebelum login.';
    }
    if (message.contains('user already registered')) {
      return 'Email sudah terdaftar.';
    }
    if (message.contains('password should be at least')) {
      return 'Password tidak memenuhi batas minimum.';
    }
    return error.message;
  }
}
