import 'dart:typed_data';

import 'package:aplikasi_economy_digital_ai/presentation/superadmin/repositories/admin_users_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('requests the filtered export with the admin access token', () async {
    late http.Request capturedRequest;
    final repository = AdminUsersRepository(
      backendApiUrl: 'https://api.example.com',
      accessTokenProvider: () => 'admin-token',
      client: MockClient((request) async {
        capturedRequest = request;
        return http.Response.bytes(Uint8List.fromList([37, 80, 68, 70]), 200);
      }),
    );

    final bytes = await repository.exportUsers(
      role: 'seller',
      fileFormat: 'pdf',
      search: 'contoh@example.com',
      createdAfter: DateTime.utc(2026, 12, 10),
    );

    expect(bytes, [37, 80, 68, 70]);
    expect(capturedRequest.url.path, '/api/v1/admin/users/export');
    expect(capturedRequest.url.queryParameters, {
      'role': 'seller',
      'format': 'pdf',
      'search': 'contoh@example.com',
      'created_after': '2026-12-10T00:00:00.000Z',
    });
    expect(capturedRequest.headers['Authorization'], 'Bearer admin-token');
  });

  test('reports an empty export response instead of saving it', () async {
    final repository = AdminUsersRepository(
      backendApiUrl: 'https://api.example.com',
      accessTokenProvider: () => 'admin-token',
      client: MockClient((_) async => http.Response.bytes(Uint8List(0), 200)),
    );

    await expectLater(
      repository.exportUsers(role: 'all', fileFormat: 'csv'),
      throwsFormatException,
    );
  });
}
