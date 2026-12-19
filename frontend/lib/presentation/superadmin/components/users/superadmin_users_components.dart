part of '../../screens/superadmin_users_screen.dart';

class _AdminUsersTable extends StatelessWidget {
  const _AdminUsersTable({
    required this.users,
    required this.selectedIds,
    required this.enabled,
    required this.onToggleUser,
    required this.onTogglePage,
    required this.onEdit,
    required this.onDelete,
    required this.onDetails,
  });

  final List<AdminUser> users;
  final Set<String> selectedIds;
  final bool enabled;
  final void Function(String userId, bool selected) onToggleUser;
  final void Function(List<AdminUser> users, bool selected) onTogglePage;
  final Future<void> Function(AdminUser user) onEdit;
  final Future<void> Function(AdminUser user) onDelete;
  final Future<void> Function(AdminUser user) onDetails;

  @override
  Widget build(BuildContext context) {
    final selectedCount = users
        .where((user) => selectedIds.contains(user.id))
        .length;
    final allSelected = users.isNotEmpty && selectedCount == users.length;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: const WidgetStatePropertyAll(_usersSurface),
        columns: [
          DataColumn(
            label: Tooltip(
              message: 'Pilih semua akun pada halaman ini',
              child: Checkbox(
                value: allSelected,
                onChanged: enabled
                    ? (selected) {
                        if (selected != null) onTogglePage(users, selected);
                      }
                    : null,
              ),
            ),
          ),
          const DataColumn(label: Text('Profil')),
          const DataColumn(label: Text('Email')),
          const DataColumn(label: Text('Telepon')),
          const DataColumn(label: Text('Tipe akun')),
          const DataColumn(label: Text('Status')),
          const DataColumn(label: Text('Dibuat')),
          const DataColumn(label: Text('Aksi')),
        ],
        rows: [
          for (final user in users)
            DataRow(
              selected: selectedIds.contains(user.id),
              cells: [
                DataCell(
                  Checkbox(
                    value: selectedIds.contains(user.id),
                    onChanged: enabled
                        ? (selected) {
                            if (selected != null) {
                              onToggleUser(user.id, selected);
                            }
                          }
                        : null,
                  ),
                ),
                DataCell(
                  SizedBox(
                    width: 190,
                    child: Row(
                      children: [
                        _UserAvatar(user: user, size: 36),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _displayName(user),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                DataCell(
                  SizedBox(
                    width: 210,
                    child: Text(
                      user.email.isEmpty ? 'Email tidak tersedia' : user.email,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(
                  Text(user.phone?.isNotEmpty == true ? user.phone! : '—'),
                ),
                DataCell(
                  Wrap(
                    spacing: 6,
                    children: [
                      if (user.isBuyer) const _RoleBadge(label: 'Buyer'),
                      if (user.isSeller) const _RoleBadge(label: 'Seller'),
                    ],
                  ),
                ),
                DataCell(_StatusBadge(status: user.accountStatus)),
                DataCell(Text(_formatCreatedAt(user.createdAt))),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _IconOnlyAction(
                        tooltip: 'Edit akun',
                        icon: Icons.edit_outlined,
                        color: _usersPrimary,
                        onPressed: enabled ? () => onEdit(user) : null,
                      ),
                      _IconOnlyAction(
                        tooltip: 'Hapus akun',
                        icon: Icons.delete_outline,
                        color: _usersDanger,
                        onPressed: enabled ? () => onDelete(user) : null,
                      ),
                      PopupMenuButton<_UserAction>(
                        tooltip: 'Aksi lainnya',
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.more_vert,
                          color: _usersSecondary,
                        ),
                        onSelected: enabled
                            ? (action) {
                                if (action == _UserAction.details) {
                                  onDetails(user);
                                }
                              }
                            : null,
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: _UserAction.details,
                            child: ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: Icon(Icons.visibility_outlined),
                              title: Text('Detail akun'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

enum _UserAction { details }

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({required this.user, required this.size});

  final AdminUser user;
  final double size;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = user.avatarUrl?.trim();
    final initials = _initialsFor(user);
    final fallback = _InitialsAvatar(initials: initials, size: size);
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: _usersSurface,
      child: avatarUrl == null || avatarUrl.isEmpty
          ? fallback
          : ClipOval(
              child: SizedBox(
                width: size,
                height: size,
                child: Image.network(
                  avatarUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => fallback,
                ),
              ),
            ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  const _InitialsAvatar({required this.initials, required this.size});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initials,
        style: TextStyle(
          color: _usersPrimary,
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

String _initialsFor(AdminUser user) {
  final source = user.fullName.trim().isNotEmpty
      ? user.fullName.trim()
      : user.email.trim().split('@').first;
  final parts = source.split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
  final initials = parts.take(2).map((part) => part[0].toUpperCase()).join();
  return initials.isEmpty ? 'U' : initials;
}

class _IconOnlyAction extends StatelessWidget {
  const _IconOnlyAction({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 19),
      style: IconButton.styleFrom(
        foregroundColor: color,
        backgroundColor: Colors.transparent,
        overlayColor: Colors.transparent,
        padding: EdgeInsets.zero,
        minimumSize: const Size(34, 34),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

class _UsersToolbar extends StatelessWidget {
  const _UsersToolbar({
    required this.joinedRange,
    required this.role,
    required this.isExporting,
    required this.onJoinedRangeChanged,
    required this.onRoleChanged,
    required this.onExport,
  });

  final String joinedRange;
  final String role;
  final bool isExporting;
  final ValueChanged<String?> onJoinedRangeChanged;
  final ValueChanged<String?> onRoleChanged;
  final ValueChanged<_UsersExportFormat> onExport;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          width: 230,
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFE5EAF3)),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                size: 19,
                color: _usersText,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: joinedRange,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down),
                    items: const [
                      DropdownMenuItem(
                        value: 'last24h',
                        child: Text('Last 24 hours'),
                      ),
                      DropdownMenuItem(
                        value: 'last7',
                        child: Text('Last 7 days'),
                      ),
                      DropdownMenuItem(
                        value: 'last30',
                        child: Text('Last 30 days'),
                      ),
                      DropdownMenuItem(
                        value: 'last90',
                        child: Text('Last 90 days'),
                      ),
                      DropdownMenuItem(value: 'all', child: Text('All time')),
                    ],
                    onChanged: onJoinedRangeChanged,
                  ),
                ),
              ),
            ],
          ),
        ),
        MenuAnchor(
          menuChildren: [
            for (final option in const [
              ('all', 'Semua tipe akun'),
              ('buyer', 'Buyer'),
              ('seller', 'Seller'),
            ])
              MenuItemButton(
                onPressed: () => onRoleChanged(option.$1),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 26,
                      child: role == option.$1
                          ? const Icon(Icons.check, size: 18)
                          : null,
                    ),
                    Text(option.$2),
                  ],
                ),
              ),
          ],
          builder: (context, controller, child) => OutlinedButton.icon(
            onPressed: () =>
                controller.isOpen ? controller.close() : controller.open(),
            icon: const Icon(Icons.filter_list),
            label: const Text('Filters'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _usersText,
              side: const BorderSide(color: Color(0xFFE5EAF3)),
              backgroundColor: Colors.white,
              minimumSize: const Size(140, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 28,
          child: VerticalDivider(
            width: 1,
            color: const Color(0xFFE5EAF3),
            indent: 2,
            endIndent: 2,
          ),
        ),
        PopupMenuButton<_UsersExportFormat>(
          enabled: !isExporting,
          tooltip: 'Unduh daftar pengguna',
          onSelected: onExport,
          itemBuilder: (context) => [
            for (final format in _UsersExportFormat.values)
              PopupMenuItem(
                value: format,
                child: Row(
                  children: [
                    Icon(format.icon, size: 19, color: _usersPrimary),
                    const SizedBox(width: 10),
                    Text('Unduh ${format.label}'),
                  ],
                ),
              ),
          ],
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFE5EAF3)),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Center(
              child: isExporting
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(
                      Icons.download_outlined,
                      color: _usersText,
                      size: 21,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

enum _UsersExportFormat {
  pdf('PDF', 'pdf', MimeType.pdf, Icons.picture_as_pdf_outlined),
  docx('DOCX', 'docx', MimeType.microsoftWord, Icons.description_outlined),
  csv('CSV', 'csv', MimeType.csv, Icons.table_chart_outlined);

  const _UsersExportFormat(
    this.label,
    this.extension,
    this.mimeType,
    this.icon,
  );

  final String label;
  final String extension;
  final MimeType mimeType;
  final IconData icon;
}

class _UsersSelectionBar extends StatelessWidget {
  const _UsersSelectionBar({required this.count, required this.onDelete});

  final int count;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: _usersSurface,
        border: Border.all(color: const Color(0xFFE5EAF3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '$count akun dipilih pada halaman ini',
              style: const TextStyle(
                color: _usersText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: onDelete,
            style: FilledButton.styleFrom(backgroundColor: _usersDanger),
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('Hapus pilihan'),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 105,
            child: Text(
              label,
              style: const TextStyle(color: _usersSecondary, fontSize: 12),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(color: _usersText, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleBadge extends StatelessWidget {
  const _RoleBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: _usersSurface,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _usersPrimary,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final active = status.toUpperCase() == 'ACTIVE';
    final color = active ? const Color(0xFF16835D) : _usersSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFE8F5EF) : const Color(0xFFF1F3F5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _UsersPagination extends StatelessWidget {
  const _UsersPagination({required this.page, this.onPrevious, this.onNext});

  final AdminUsersPageData page;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final start = page.total == 0 ? 0 : page.offset + 1;
    final end = (page.offset + page.items.length).clamp(0, page.total);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Jumlah users: ${page.total}',
                style: const TextStyle(
                  color: _usersText,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Menampilkan $start–$end',
                style: const TextStyle(color: _usersSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Halaman sebelumnya',
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
        ),
        IconButton(
          tooltip: 'Halaman berikutnya',
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

class _UsersError extends StatelessWidget {
  const _UsersError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onRetry, child: const Text('Coba lagi')),
        ],
      ),
    );
  }
}

class _UsersInlineError extends StatelessWidget {
  const _UsersInlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        message,
        style: const TextStyle(color: Color(0xFFB54747), fontSize: 12),
      ),
    );
  }
}
