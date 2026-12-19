import 'package:aplikasi_economy_digital_ai/presentation/superadmin/screens/superadmin_users_screen.dart';
import 'package:aplikasi_economy_digital_ai/presentation/superadmin/models/admin_user.dart';
import 'package:aplikasi_economy_digital_ai/presentation/superadmin/repositories/admin_users_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('silently refreshes users every three seconds without a button', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeAdminUsersRepository();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SuperAdminUsersScreen(
            backendApiUrl: 'http://localhost:8000',
            accessTokenProvider: () => 'admin-token',
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.fetchCalls, 1);
    expect(find.byTooltip('Muat ulang pengguna'), findsNothing);
    expect(find.byIcon(Icons.refresh), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsNothing);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(repository.fetchCalls, 2);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('loads Buyer and Seller profiles and filters by Seller', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeAdminUsersRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SuperAdminUsersScreen(
            backendApiUrl: 'http://localhost:8000',
            accessTokenProvider: () => 'admin-token',
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Buyer Sample'), findsOneWidget);
    expect(find.text('Seller Sample'), findsOneWidget);
    expect(find.text('Buyer'), findsWidgets);
    expect(find.text('BS'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);

    await tester.tap(find.byTooltip('Unduh daftar pengguna'));
    await tester.pumpAndSettle();
    expect(find.text('Unduh PDF'), findsOneWidget);
    expect(find.text('Unduh DOCX'), findsOneWidget);
    expect(find.text('Unduh CSV'), findsOneWidget);
    await tester.tapAt(const Offset(1500, 1000));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(MenuItemButton).last);
    await tester.pumpAndSettle();

    expect(repository.requestedRoles, ['all', 'seller']);
    expect(find.text('Buyer Sample'), findsNothing);
    expect(find.text('Seller Sample'), findsOneWidget);
  });

  testWidgets('paginates users in batches of fifteen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeAdminUsersRepository()..totalOverride = 31;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SuperAdminUsersScreen(
            backendApiUrl: 'http://localhost:8000',
            accessTokenProvider: () => 'admin-token',
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.requestedLimits, [15]);
    expect(find.text('Jumlah users: 31'), findsOneWidget);
    final tableBottom = tester.getRect(find.byType(DataTable)).bottom;
    final paginationGap = tester.getRect(
      find.byKey(const ValueKey('users-table-pagination-gap')),
    );
    expect(paginationGap.top, closeTo(tableBottom, 0.1));
    expect(paginationGap.height, 10);
    await tester.tap(find.byTooltip('Halaman berikutnya'));
    await tester.pumpAndSettle();

    expect(repository.requestedOffsets, [0, 15]);
    expect(repository.requestedLimits, [15, 15]);
  });

  testWidgets('shows account creation date and initials without a photo', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeAdminUsersRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SuperAdminUsersScreen(
            backendApiUrl: 'http://localhost:8000',
            accessTokenProvider: () => 'admin-token',
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('02/01/2025'), findsOneWidget);
    expect(find.text('BS'), findsWidgets);
  });

  testWidgets('searches and deletes only selected page users', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _FakeAdminUsersRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SuperAdminUsersScreen(
            backendApiUrl: 'http://localhost:8000',
            accessTokenProvider: () => 'admin-token',
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Cari nama atau email',
      ),
      'buyer@',
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(repository.requestedSearches.last, 'buyer@');
    expect(repository.requestedCreatedAfter.last, isNotNull);

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All time').last);
    await tester.pumpAndSettle();
    expect(repository.requestedCreatedAfter.last, isNull);

    await tester.tap(find.byTooltip('Pilih semua akun pada halaman ini'));
    await tester.pumpAndSettle();
    expect(find.text('2 akun dipilih pada halaman ini'), findsOneWidget);

    await tester.tap(find.text('Hapus pilihan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus permanen'));
    await tester.pumpAndSettle();

    expect(repository.deletedIds, ['buyer-id', 'seller-id']);
  });
}

class _FakeAdminUsersRepository extends AdminUsersRepository {
  _FakeAdminUsersRepository()
    : super(
        backendApiUrl: 'http://localhost:8000',
        accessTokenProvider: () => 'admin-token',
      );

  final requestedRoles = <String>[];
  final requestedSearches = <String>[];
  final requestedCreatedAfter = <DateTime?>[];
  final requestedLimits = <int>[];
  final requestedOffsets = <int>[];
  final deletedIds = <String>[];
  int fetchCalls = 0;
  int? totalOverride;

  @override
  Future<AdminUsersPageData> fetch({
    required String role,
    required int offset,
    int limit = 15,
    String search = '',
    DateTime? createdAfter,
  }) async {
    fetchCalls++;
    requestedRoles.add(role);
    requestedSearches.add(search);
    requestedCreatedAfter.add(createdAfter);
    requestedLimits.add(limit);
    requestedOffsets.add(offset);
    final users = role == 'seller' ? [_seller] : [_buyer, _seller];
    return AdminUsersPageData(
      items: users,
      total: totalOverride ?? users.length,
      limit: limit,
      offset: offset,
    );
  }

  @override
  Future<void> delete(String userId) async {
    deletedIds.add(userId);
  }

  @override
  Future<AdminBulkDeleteResult> deleteMany(List<String> userIds) async {
    deletedIds.addAll(userIds);
    return AdminBulkDeleteResult(deletedIds: userIds);
  }

  static final _buyer = AdminUser(
    id: 'buyer-id',
    fullName: 'Buyer Sample',
    email: 'buyer@example.com',
    phone: null,
    accountStatus: 'ACTIVE',
    isBuyer: true,
    isSeller: false,
    createdAt: DateTime(2025, 1, 2),
    avatarUrl: null,
  );

  static const _seller = AdminUser(
    id: 'seller-id',
    fullName: 'Seller Sample',
    email: 'seller@example.com',
    phone: null,
    accountStatus: 'ACTIVE',
    isBuyer: false,
    isSeller: true,
    createdAt: null,
    avatarUrl: null,
  );
}
