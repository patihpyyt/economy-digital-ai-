import 'package:flutter/material.dart';

import '../components/superadmin_module_placeholder.dart';

class SuperAdminSellerApplicationsScreen extends StatelessWidget {
  const SuperAdminSellerApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SuperAdminModulePlaceholder(
      title: 'Pengajuan Seller',
      icon: Icons.storefront_outlined,
    );
  }
}
