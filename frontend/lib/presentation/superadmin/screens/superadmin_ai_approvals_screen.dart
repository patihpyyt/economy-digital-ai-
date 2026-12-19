import 'package:flutter/material.dart';

import '../components/superadmin_module_placeholder.dart';

class SuperAdminAiApprovalsScreen extends StatelessWidget {
  const SuperAdminAiApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SuperAdminModulePlaceholder(
      title: 'Persetujuan AI',
      icon: Icons.fact_check_outlined,
    );
  }
}
