import 'package:aplikasi_economy_digital_ai/auth/auth_service.dart';
import 'package:aplikasi_economy_digital_ai/presentation/superadmin/screens/superadmin_login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('uses black underline inputs without back or header icon', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: SuperAdminLoginScreen(authService: _FakeAuthService())),
    );

    expect(find.byType(Icon), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(find.byIcon(Icons.mail_outline), findsNothing);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
    expect(find.byIcon(Icons.admin_panel_settings_outlined), findsNothing);
    expect(find.text('Kembali'), findsNothing);

    for (final field in [_emailField(tester), _passwordField(tester)]) {
      final decoration = field.decoration!;
      expect(decoration.labelText, isNull);
      expect(decoration.prefixIcon, isNull);
      expect(decoration.border, isA<UnderlineInputBorder>());
      expect(decoration.enabledBorder, isA<UnderlineInputBorder>());
      expect(
        (decoration.enabledBorder! as UnderlineInputBorder).borderSide.color,
        Colors.black,
      );
    }

    final loginButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Login'),
    );
    expect(
      loginButton.style!.overlayColor!.resolve({WidgetState.hovered}),
      Colors.transparent,
    );
  });

  testWidgets('requires a valid email and a non-empty password', (
    WidgetTester tester,
  ) async {
    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: SuperAdminLoginScreen(authService: authService)),
    );

    expect(find.text('Email wajib diisi.'), findsNothing);
    expect(find.text('Password wajib diisi.'), findsNothing);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(find.text('Password wajib diisi.'), findsOneWidget);
    expect(authService.signInCalls, 0);

    await tester.enterText(find.byType(TextFormField).first, 'bukan-email');
    await tester.enterText(
      find.byKey(const Key('superadmin-password')),
      'password',
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('Masukkan email akun Super Admin yang valid.'),
      findsOneWidget,
    );
    expect(authService.signInCalls, 0);
  });

  testWidgets('does not continue when the signed-in identity is not admin', (
    WidgetTester tester,
  ) async {
    final authService = _FakeAuthService(
      identity: const AuthIdentity(
        id: 'user-id',
        email: 'user@example.com',
        displayName: 'User',
        isAdmin: false,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(home: SuperAdminLoginScreen(authService: authService)),
    );

    await tester.enterText(
      find.byType(TextFormField).first,
      'user@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('superadmin-password')),
      'password',
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('Akun ini tidak memiliki akses Super Admin.'),
      findsOneWidget,
    );
    expect(authService.signInCalls, 1);
    expect(authService.signOutCalls, 1);
  });

  testWidgets('successful Super Admin login opens the dashboard page', (
    WidgetTester tester,
  ) async {
    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: SuperAdminLoginScreen(authService: authService)),
    );
    await tester.enterText(
      find.byType(TextFormField).first,
      'admin@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('superadmin-password')),
      'correct-password',
    );

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsOneWidget);
    expect(authService.signInCalls, 1);
  });

  testWidgets('shows auth errors inline and retains both inputs', (
    WidgetTester tester,
  ) async {
    final authService = _FakeAuthService(
      loginError: const AuthServiceException('Email atau password salah.'),
    );
    await tester.pumpWidget(
      MaterialApp(home: SuperAdminLoginScreen(authService: authService)),
    );
    const email = 'admin@example.com';
    const password = 'wrong-password';
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(
      find.byKey(const Key('superadmin-password')),
      password,
    );

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('Email atau password salah. Periksa kembali kredensial Anda.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller!
          .text,
      email,
    );
    expect(
      tester
          .widget<TextFormField>(find.byKey(const Key('superadmin-password')))
          .controller!
          .text,
      password,
    );

    await tester.enterText(
      find.byKey(const Key('superadmin-password')),
      'corrected-password',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Email atau password salah. Periksa kembali kredensial Anda.'),
      findsNothing,
    );
  });

  testWidgets('show and hide password does not clear the entered value', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: SuperAdminLoginScreen(authService: _FakeAuthService())),
    );
    const password = 'keep-this-password';
    await tester.enterText(
      find.byKey(const Key('superadmin-password')),
      password,
    );

    var passwordField = _passwordField(tester);
    expect(passwordField.obscureText, isTrue);
    await tester.tap(find.byTooltip('Tampilkan password'));
    await tester.pump();

    passwordField = _passwordField(tester);
    expect(passwordField.obscureText, isFalse);
    expect(passwordField.controller!.text, password);

    await tester.tap(find.byTooltip('Sembunyikan password'));
    await tester.pump();
    passwordField = _passwordField(tester);
    expect(passwordField.obscureText, isTrue);
    expect(passwordField.controller!.text, password);
  });

  testWidgets('password recovery validates email and reports inline status', (
    WidgetTester tester,
  ) async {
    final authService = _FakeAuthService();
    await tester.pumpWidget(
      MaterialApp(home: SuperAdminLoginScreen(authService: authService)),
    );

    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();
    expect(find.text('Email wajib diisi.'), findsOneWidget);
    expect(authService.passwordResetCalls, 0);

    await tester.enterText(
      find.byType(TextFormField).first,
      'admin@example.com',
    );
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();

    expect(
      find.text('Jika email dapat menerima pemulihan, tautan akan dikirim.'),
      findsOneWidget,
    );
    expect(authService.passwordResetCalls, 1);
  });
}

TextField _passwordField(WidgetTester tester) {
  return tester.widget<TextField>(
    find.descendant(
      of: find.byKey(const Key('superadmin-password')),
      matching: find.byType(TextField),
    ),
  );
}

TextField _emailField(WidgetTester tester) {
  return tester.widget<TextField>(
    find.descendant(
      of: find.byType(TextFormField).first,
      matching: find.byType(TextField),
    ),
  );
}

class _FakeAuthService implements AuthService {
  _FakeAuthService({
    this.identity = const AuthIdentity(
      id: 'admin-id',
      email: 'admin@example.com',
      displayName: 'Admin',
      isAdmin: true,
    ),
    this.loginError,
  });

  final AuthIdentity identity;
  final AuthServiceException? loginError;
  int signInCalls = 0;
  int signOutCalls = 0;
  int passwordResetCalls = 0;

  @override
  AuthIdentity? get currentIdentity => identity;

  @override
  String? get currentAccessToken => null;

  @override
  Stream<AuthServiceEvent> get authEvents => const Stream.empty();

  @override
  Future<AuthIdentity> signIn({
    required String email,
    required String password,
    required bool asAdmin,
  }) async {
    signInCalls++;
    if (loginError != null) throw loginError!;
    return identity;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
  }

  @override
  Future<RegistrationResult> register({
    required String name,
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<void> requestPasswordReset(String email) async {
    passwordResetCalls++;
  }

  @override
  Future<void> updatePassword(String password) => throw UnimplementedError();

  @override
  Future<void> verifyAdminSession() => throw UnimplementedError();
}
