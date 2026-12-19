class AdminUsersPageData {
  const AdminUsersPageData({
    required this.items,
    required this.total,
    required this.limit,
    required this.offset,
  });

  final List<AdminUser> items;
  final int total;
  final int limit;
  final int offset;

  factory AdminUsersPageData.fromJson(Map<String, dynamic> json) {
    final itemsValue = json['items'];
    final totalValue = json['total'];
    final limitValue = json['limit'];
    final offsetValue = json['offset'];
    if (itemsValue is! List<dynamic> ||
        totalValue is! num ||
        limitValue is! num ||
        offsetValue is! num) {
      throw const FormatException('Data daftar pengguna tidak lengkap.');
    }
    return AdminUsersPageData(
      items: itemsValue
          .map((item) {
            if (item is! Map<String, dynamic>) {
              throw const FormatException('Data akun pengguna tidak valid.');
            }
            return AdminUser.fromJson(item);
          })
          .toList(growable: false),
      total: totalValue.toInt(),
      limit: limitValue.toInt(),
      offset: offsetValue.toInt(),
    );
  }
}

class AdminUser {
  const AdminUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.accountStatus,
    required this.isBuyer,
    required this.isSeller,
    required this.createdAt,
    this.avatarUrl,
  });

  final String id;
  final String fullName;
  final String email;
  final String? phone;
  final String accountStatus;
  final bool isBuyer;
  final bool isSeller;
  final DateTime? createdAt;
  final String? avatarUrl;

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final fullName = json['full_name'];
    final email = json['email'];
    final phone = json['phone'];
    final accountStatus = json['account_status'];
    final isBuyer = json['is_buyer'];
    final isSeller = json['is_seller'];
    final createdAt = json['created_at'];
    final avatarUrl = json['avatar_url'];
    if (id is! String ||
        (fullName != null && fullName is! String) ||
        (email != null && email is! String) ||
        (phone != null && phone is! String) ||
        (avatarUrl != null && avatarUrl is! String) ||
        (accountStatus != null && accountStatus is! String) ||
        isBuyer is! bool ||
        isSeller is! bool ||
        (createdAt != null && createdAt is! String)) {
      throw const FormatException('Data akun pengguna tidak valid.');
    }
    return AdminUser(
      id: id,
      fullName: fullName as String? ?? '',
      email: email as String? ?? '',
      phone: phone as String?,
      accountStatus: accountStatus as String? ?? 'UNKNOWN',
      isBuyer: isBuyer,
      isSeller: isSeller,
      createdAt: createdAt == null ? null : DateTime.parse(createdAt as String),
      avatarUrl: avatarUrl as String?,
    );
  }
}
