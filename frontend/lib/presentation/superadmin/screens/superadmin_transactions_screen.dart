import 'package:flutter/material.dart';

import '../components/superadmin_module_placeholder.dart';

class SuperAdminTransactionsScreen extends StatelessWidget {
  const SuperAdminTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SuperAdminModulePlaceholder(
      title: 'Transaksi',
      icon: Icons.receipt_long_outlined,
    );
  }
}
