import 'dart:async';

import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/admin_user.dart';
import '../repositories/admin_users_repository.dart';

part '../components/users/superadmin_users_components.dart';

const _usersPrimary = Color(0xFF003399);
const _usersSurface = Color(0xFFF2F6FF);
const _usersText = Color(0xFF172033);
const _usersSecondary = Color(0xFF64748B);
const _usersDanger = Color(0xFFCE3434);

class SuperAdminUsersScreen extends StatefulWidget {
  const SuperAdminUsersScreen({
    super.key,
    required this.backendApiUrl,
    required this.accessTokenProvider,
    this.repository,
  });

  final String backendApiUrl;
  final String? Function() accessTokenProvider;
  final AdminUsersRepository? repository;

  @override
  State<SuperAdminUsersScreen> createState() => _SuperAdminUsersScreenState();
}

class _SuperAdminUsersScreenState extends State<SuperAdminUsersScreen> {
  static const _pageSize = 15;

  late final AdminUsersRepository _repository;
  final _searchController = TextEditingController();
  final _selectedIds = <String>{};
  AdminUsersPageData? _page;
  String _role = 'all';
  String _joinedRange = 'last7';
  DateTime? _createdAfter;
  String _search = '';
  String? _errorMessage;
  int _requestId = 0;
  int _offset = 0;
  bool _isLoading = true;
  bool _isMutating = false;
  bool _isExporting = false;
  bool _isAutoRefreshing = false;
  Timer? _searchDebounce;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        AdminUsersRepository(
          backendApiUrl: widget.backendApiUrl,
          accessTokenProvider: widget.accessTokenProvider,
        );
    _createdAfter = _createdAfterFor(_joinedRange);
    _searchController.addListener(_onSearchChanged);
    _loadUsers();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted ||
          _isLoading ||
          _isMutating ||
          _isExporting ||
          _isAutoRefreshing) {
        return;
      }
      _loadUsers(silent: true);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _autoRefreshTimer?.cancel();
    _searchController
      ..removeListener(_onSearchChanged)
      ..dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      final search = _searchController.text.trim();
      if (_search == search) return;
      _search = search;
      _loadUsers(resetOffset: true);
    });
  }

  Future<void> _loadUsers({
    bool resetOffset = false,
    bool silent = false,
  }) async {
    if (resetOffset) _offset = 0;
    final requestId = ++_requestId;
    if (silent) _isAutoRefreshing = true;
    if (!silent) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _selectedIds.clear();
      });
    }
    try {
      final page = await _repository.fetch(
        role: _role,
        offset: _offset,
        limit: _pageSize,
        search: _search,
        createdAfter: _createdAfter,
      );
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _page = page;
        _errorMessage = null;
        if (silent) {
          final visibleIds = page.items.map((user) => user.id).toSet();
          _selectedIds.removeWhere((id) => !visibleIds.contains(id));
        }
      });
    } on AdminUsersApiException catch (error) {
      if (mounted && requestId == _requestId) {
        setState(() => _errorMessage = error.message);
      }
    } on FormatException {
      if (mounted && requestId == _requestId) {
        setState(() => _errorMessage = 'Respons daftar pengguna tidak valid.');
      }
    } finally {
      if (silent) _isAutoRefreshing = false;
      if (mounted && requestId == _requestId && !silent) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _selectRole(String? role) {
    if (role == null || _role == role) return;
    setState(() => _role = role);
    _loadUsers(resetOffset: true);
  }

  void _selectJoinedRange(String? range) {
    if (range == null || _joinedRange == range) return;
    setState(() {
      _joinedRange = range;
      _createdAfter = _createdAfterFor(range);
    });
    _loadUsers(resetOffset: true);
  }

  DateTime? _createdAfterFor(String range) {
    final now = DateTime.now().toUtc();
    return switch (range) {
      'last24h' => now.subtract(const Duration(hours: 24)),
      'last7' => now.subtract(const Duration(days: 7)),
      'last30' => now.subtract(const Duration(days: 30)),
      'last90' => now.subtract(const Duration(days: 90)),
      _ => null,
    };
  }

  void _toggleUser(String userId, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.add(userId);
      } else {
        _selectedIds.remove(userId);
      }
    });
  }

  void _togglePageSelection(List<AdminUser> users, bool selected) {
    setState(() {
      if (selected) {
        _selectedIds.addAll(users.map((user) => user.id));
      } else {
        _selectedIds.removeAll(users.map((user) => user.id));
      }
    });
  }

  Future<void> _editUser(AdminUser user) async {
    final nameController = TextEditingController(text: user.fullName);
    final phoneController = TextEditingController(text: user.phone ?? '');
    final formKey = GlobalKey<FormState>();
    try {
      final update = await showDialog<({String fullName, String? phone})>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Edit akun pengguna'),
          content: SizedBox(
            width: 420,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    autofocus: true,
                    maxLength: 120,
                    decoration: const InputDecoration(
                      labelText: 'Nama lengkap',
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nama tidak boleh kosong.'
                        : null,
                  ),
                  TextFormField(
                    controller: phoneController,
                    maxLength: 40,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Nomor telepon',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final phone = phoneController.text.trim();
                Navigator.pop(dialogContext, (
                  fullName: nameController.text.trim(),
                  phone: phone.isEmpty ? null : phone,
                ));
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      );
      if (update == null || !mounted) return;
      setState(() => _isMutating = true);
      try {
        await _repository.update(
          userId: user.id,
          fullName: update.fullName,
          phone: update.phone,
        );
        if (!mounted) return;
        await _loadUsers();
        _showMessage('Perubahan akun berhasil disimpan.');
      } on AdminUsersApiException catch (error) {
        if (mounted) _showMessage(error.message, isError: true);
      } on FormatException {
        if (mounted) {
          _showMessage('Respons backend tidak valid.', isError: true);
        }
      } finally {
        if (mounted) setState(() => _isMutating = false);
      }
    } finally {
      nameController.dispose();
      phoneController.dispose();
    }
  }

  Future<void> _showUserDetails(AdminUser user) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Detail akun'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: _UserAvatar(user: user, size: 64)),
              const SizedBox(height: 12),
              _DetailLine(label: 'Nama', value: _displayName(user)),
              _DetailLine(
                label: 'Email',
                value: user.email.isEmpty ? '—' : user.email,
              ),
              _DetailLine(label: 'Telepon', value: user.phone ?? '—'),
              _DetailLine(
                label: 'Tipe akun',
                value: [
                  if (user.isBuyer) 'Buyer',
                  if (user.isSeller) 'Seller',
                ].join(', '),
              ),
              _DetailLine(label: 'Status', value: user.accountStatus),
              _DetailLine(
                label: 'Akun dibuat',
                value: _formatCreatedAt(user.createdAt),
              ),
              _DetailLine(label: 'ID akun', value: user.id),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(AdminUser user) async {
    final confirmed = await _confirmPermanentDelete(1);
    if (confirmed != true || !mounted) return;
    setState(() => _isMutating = true);
    try {
      await _repository.delete(user.id);
      if (!mounted) return;
      await _loadUsers();
      _showMessage('Akun ${_displayName(user)} berhasil dihapus permanen.');
    } on AdminUsersApiException catch (error) {
      if (mounted) _showMessage(error.message, isError: true);
    } on FormatException {
      if (mounted) _showMessage('Respons backend tidak valid.', isError: true);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _confirmBulkDelete() async {
    final selectedIds = _selectedIds.toList(growable: false);
    if (selectedIds.isEmpty) return;
    final confirmed = await _confirmPermanentDelete(selectedIds.length);
    if (confirmed != true || !mounted) return;
    setState(() => _isMutating = true);
    try {
      final result = await _repository.deleteMany(selectedIds);
      if (!mounted) return;
      _selectedIds.removeAll(result.deletedIds);
      await _loadUsers();
      _showMessage(
        result.errorMessage ??
            '${result.deletedIds.length} akun berhasil dihapus permanen.',
        isError: result.errorMessage != null,
      );
    } on AdminUsersApiException catch (error) {
      if (mounted) _showMessage(error.message, isError: true);
    } on FormatException {
      if (mounted) _showMessage('Respons backend tidak valid.', isError: true);
    } finally {
      if (mounted) setState(() => _isMutating = false);
    }
  }

  Future<void> _exportUsers(_UsersExportFormat format) async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final bytes = await _repository.exportUsers(
        role: _role,
        search: _search,
        createdAfter: _createdAfter,
        fileFormat: format.extension,
      );
      await FileSaver.instance.saveFile(
        name: 'daftar-pengguna-${DateTime.now().millisecondsSinceEpoch}',
        bytes: bytes,
        fileExtension: format.extension,
        mimeType: format.mimeType,
      );
      if (mounted) _showMessage('File ${format.label} berhasil diunduh.');
    } on AdminUsersApiException catch (error) {
      if (mounted) _showMessage(error.message, isError: true);
    } on FormatException {
      if (mounted) {
        _showMessage('File ekspor dari backend tidak valid.', isError: true);
      }
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          error.message ?? 'File tidak dapat disimpan pada perangkat ini.',
          isError: true,
        );
      }
    } on UnsupportedError catch (error) {
      if (mounted) {
        _showMessage(error.message ?? 'Format tidak didukung.', isError: true);
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<bool?> _confirmPermanentDelete(int count) {
    final isBulk = count > 1;
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus akun secara permanen?'),
        content: Text(
          isBulk
              ? '$count akun yang dipilih pada halaman ini akan dihapus dari '
                    'Supabase Auth dan profilnya. Tindakan ini tidak dapat '
                    'dibatalkan.'
              : 'Akun ini akan dihapus dari Supabase Auth beserta profilnya. '
                    'Tindakan ini tidak dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _usersDanger),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus permanen'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? _usersDanger : _usersPrimary,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pengguna',
                      style: TextStyle(
                        color: _usersText,
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Daftar akun Buyer dan Seller dari Supabase.',
                      style: TextStyle(color: _usersSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _UsersToolbar(
            joinedRange: _joinedRange,
            role: _role,
            isExporting: _isExporting,
            onJoinedRangeChanged: _selectJoinedRange,
            onRoleChanged: _selectRole,
            onExport: _exportUsers,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            enabled: !_isMutating && !_isExporting,
            decoration: InputDecoration(
              labelText: 'Cari nama atau email',
              hintText: 'Username belum tersedia pada data akun',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: _searchController.clear,
                      icon: const Icon(Icons.close),
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE5EAF3)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE5EAF3)),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Skema saat ini tidak memiliki kolom username; pencarian memakai nama dan email.',
            style: TextStyle(color: _usersSecondary, fontSize: 11),
          ),
          const SizedBox(height: 12),
          if (_selectedIds.isNotEmpty)
            _UsersSelectionBar(
              count: _selectedIds.length,
              onDelete: _isMutating ? null : _confirmBulkDelete,
            ),
          if (_selectedIds.isNotEmpty) const SizedBox(height: 10),
          if (_isLoading && page == null)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_errorMessage != null && page == null)
            Expanded(
              child: _UsersError(message: _errorMessage!, onRetry: _loadUsers),
            )
          else if (page == null || page.items.isEmpty)
            Expanded(
              child: Center(
                child: Text(
                  _errorMessage ??
                      (_search.isEmpty
                          ? 'Belum ada akun Buyer atau Seller.'
                          : 'Tidak ada akun yang cocok dengan pencarian.'),
                  style: const TextStyle(color: _usersSecondary),
                ),
              ),
            )
          else ...[
            if (_errorMessage != null)
              _UsersInlineError(message: _errorMessage!),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Stack(
                      children: [
                        _AdminUsersTable(
                          users: page.items,
                          selectedIds: _selectedIds,
                          enabled: !_isMutating,
                          onToggleUser: _toggleUser,
                          onTogglePage: _togglePageSelection,
                          onEdit: _editUser,
                          onDelete: _confirmDelete,
                          onDetails: _showUserDetails,
                        ),
                        if (_isLoading || _isMutating)
                          const Align(
                            alignment: Alignment.topCenter,
                            child: LinearProgressIndicator(minHeight: 2),
                          ),
                      ],
                    ),
                    const SizedBox(
                      key: ValueKey('users-table-pagination-gap'),
                      height: 10,
                    ),
                    _UsersPagination(
                      page: page,
                      onPrevious: _isLoading || _isMutating
                          ? null
                          : () {
                              _offset = (_offset - _pageSize).clamp(0, _offset);
                              _loadUsers();
                            },
                      onNext:
                          _isLoading ||
                              _isMutating ||
                              _offset + _pageSize >= page.total
                          ? null
                          : () {
                              _offset += _pageSize;
                              _loadUsers();
                            },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String _displayName(AdminUser user) {
  final name = user.fullName.trim();
  if (name.isNotEmpty) return name;
  if (user.email.isNotEmpty) return user.email.split('@').first;
  return 'Nama belum diisi';
}

String _formatCreatedAt(DateTime? date) {
  if (date == null) return '—';
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}
