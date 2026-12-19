import 'package:flutter/material.dart';

import '../components/superadmin_module_placeholder.dart';

class SuperAdminProductsScreen extends StatelessWidget {
  const SuperAdminProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SuperAdminModulePlaceholder(
      title: 'Produk',
      icon: Icons.inventory_2_outlined,
    );
  }
}
