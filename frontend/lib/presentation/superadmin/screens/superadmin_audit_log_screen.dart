import 'package:flutter/material.dart';

import '../components/superadmin_module_placeholder.dart';

class SuperAdminAuditLogScreen extends StatelessWidget {
  const SuperAdminAuditLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SuperAdminModulePlaceholder(
      title: 'Audit Log',
      icon: Icons.history_outlined,
    );
  }
}
