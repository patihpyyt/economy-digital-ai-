import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../auth/auth_service.dart';
import '../components/superadmin_ai_chat_popup.dart';
import '../components/superadmin_module_placeholder.dart';
import '../repositories/admin_dashboard_repository.dart';
import '../repositories/admin_users_repository.dart';
import 'superadmin_ai_approvals_screen.dart';
import 'superadmin_ai_monitoring_screen.dart';
import 'superadmin_ai_policies_screen.dart';
import 'superadmin_audit_log_screen.dart';
import 'superadmin_complaints_screen.dart';
import 'superadmin_products_screen.dart';
import 'superadmin_seller_applications_screen.dart';
import 'superadmin_system_health_screen.dart';
import 'superadmin_transactions_screen.dart';
import 'superadmin_users_screen.dart';

part '../components/dashboard/superadmin_dashboard_components.dart';

const _navy = Color(0xFF003399);
const _blue = Color(0xFF2563EB);
const _background = Color(0xFFFFFFFF);
const _surface = Color(0xFFF2F6FF);
const _border = Color(0xFFE5EAF3);
const _textPrimary = Color(0xFF172033);
const _textSecondary = Color(0xFF64748B);
const _dangerRed = Color(0xFFB42318);

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({
    super.key,
    required this.identity,
    required this.authService,
    required this.backendApiUrl,
    this.repository,
    this.usersRepository,
  });

  final AuthIdentity identity;
  final AuthService authService;
  final String backendApiUrl;
  final DashboardRepository? repository;
  final AdminUsersRepository? usersRepository;

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  late final DashboardRepository _repository;
  AdminDashboardData? _dashboard;
  String? _errorMessage;
  bool _isLoading = true;
  bool _isSigningOut = false;
  bool _isSidebarCollapsed = false;
  bool _isAiChatOpen = false;
  String _selectedSection = 'Dashboard';
  bool _isDashboardRequestInProgress = false;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _repository =
        widget.repository ??
        DashboardRepository(
          backendApiUrl: widget.backendApiUrl,
          accessTokenProvider: () => widget.authService.currentAccessToken,
        );
    _loadDashboard();
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted ||
          _selectedSection != 'Dashboard' ||
          _isSigningOut ||
          _isDashboardRequestInProgress) {
        return;
      }
      _loadDashboard(silent: true);
    });
  }

  Future<void> _loadDashboard({bool silent = false}) async {
    if (_isDashboardRequestInProgress) return;
    _isDashboardRequestInProgress = true;
    if (!silent) {
      setState(() {
        _isLoading = _dashboard == null;
        _errorMessage = null;
      });
    }
    try {
      final dashboard = await _repository.fetch();
      if (mounted) {
        setState(() {
          _dashboard = dashboard;
          _errorMessage = null;
        });
      }
    } on DashboardApiException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } on FormatException catch (error) {
      if (mounted) {
        setState(() => _errorMessage = 'Respons dashboard tidak valid: $error');
      }
    } finally {
      if (mounted) {
        setState(() {
          if (!silent) _isLoading = false;
        });
      }
      _isDashboardRequestInProgress = false;
    }
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _signOut() async {
    setState(() {
      _isSigningOut = true;
      _errorMessage = null;
    });
    try {
      await widget.authService.signOut();
      if (!mounted) return;
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/admin/login', (_) => false);
    } on AuthServiceException catch (error) {
      if (mounted) setState(() => _errorMessage = error.message);
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  void _selectSection(String section) {
    setState(() => _selectedSection = section);
    if (MediaQuery.sizeOf(context).width < 1050) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 1050;
    final navigation = _DashboardNavigation(
      identity: widget.identity,
      isSigningOut: _isSigningOut,
      selectedSection: _selectedSection,
      isCollapsed: isWide && _isSidebarCollapsed,
      showCollapseButton: isWide,
      onToggleCollapse: () {
        setState(() => _isSidebarCollapsed = !_isSidebarCollapsed);
      },
      onSelectSection: _selectSection,
      onSignOut: _signOut,
    );

    return Scaffold(
      backgroundColor: _background,
      appBar: isWide
          ? null
          : AppBar(
              backgroundColor: _background,
              foregroundColor: _textPrimary,
              title: Text(_selectedSection),
            ),
      drawer: isWide
          ? null
          : Drawer(
              width: 260,
              backgroundColor: _navy,
              child: SafeArea(
                child: _DashboardNavigation(
                  identity: widget.identity,
                  isSigningOut: _isSigningOut,
                  selectedSection: _selectedSection,
                  isCollapsed: false,
                  showCollapseButton: false,
                  onToggleCollapse: () {},
                  onSelectSection: _selectSection,
                  onSignOut: _signOut,
                ),
              ),
            ),
      floatingActionButton: _isAiChatOpen
          ? null
          : FloatingActionButton(
              tooltip: 'Buka AI Assistant',
              backgroundColor: _navy,
              foregroundColor: Colors.white,
              onPressed: () => setState(() => _isAiChatOpen = true),
              child: const Icon(Icons.auto_awesome_outlined),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: Stack(
        children: [
          Row(
            children: [
              if (isWide) navigation,
              Expanded(child: _buildContent(isWide)),
            ],
          ),
          if (_isAiChatOpen)
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) => Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: SizedBox(
                      width: math.min(380, constraints.maxWidth - 24),
                      height: math.min(560, constraints.maxHeight - 24),
                      child: SuperAdminAiChatPopup(
                        onClose: () => setState(() => _isAiChatOpen = false),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isWide) {
    return Column(
      children: [
        if (isWide) _DashboardTopBar(email: widget.identity.email),
        Expanded(
          child: _selectedSection == 'Dashboard'
              ? SingleChildScrollView(
                  padding: EdgeInsets.all(isWide ? 28 : 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isWide) ...[
                        const Text(
                          'Ringkasan platform',
                          style: TextStyle(
                            color: _textPrimary,
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Data operasional yang tersedia dari backend.',
                          style: TextStyle(color: _textSecondary, fontSize: 14),
                        ),
                        const SizedBox(height: 22),
                      ],
                      if (_errorMessage != null) ...[
                        _ErrorBanner(
                          message: _errorMessage!,
                          onRetry: _loadDashboard,
                        ),
                        const SizedBox(height: 18),
                      ],
                      if (_isLoading && _dashboard == null)
                        const _DashboardSkeleton()
                      else if (_dashboard != null)
                        _DashboardOverview(
                          data: _dashboard!,
                          identityName: widget.identity.displayName,
                        )
                      else if (_errorMessage != null)
                        _NoDashboardData(onRetry: _loadDashboard)
                      else
                        const SizedBox.shrink(),
                    ],
                  ),
                )
              : _buildModuleScreen(),
        ),
      ],
    );
  }

  Widget _buildModuleScreen() => switch (_selectedSection) {
    'Pengguna' => SuperAdminUsersScreen(
      backendApiUrl: widget.backendApiUrl,
      accessTokenProvider: () => widget.authService.currentAccessToken,
      repository: widget.usersRepository,
    ),
    'Pengajuan Seller' => const SuperAdminSellerApplicationsScreen(),
    'Produk' => const SuperAdminProductsScreen(),
    'Transaksi' => const SuperAdminTransactionsScreen(),
    'Komplain' => const SuperAdminComplaintsScreen(),
    'Monitoring AI' => const SuperAdminAiMonitoringScreen(),
    'Persetujuan AI' => const SuperAdminAiApprovalsScreen(),
    'Kebijakan AI' => const SuperAdminAiPoliciesScreen(),
    'Audit Log' => const SuperAdminAuditLogScreen(),
    'Kesehatan Sistem' => const SuperAdminSystemHealthScreen(),
    _ => SuperAdminModulePlaceholder(
      title: _selectedSection,
      icon: _DashboardNavigation.iconFor(_selectedSection),
    ),
  };
}
