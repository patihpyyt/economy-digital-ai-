import 'package:flutter/material.dart';

import '../components/superadmin_module_placeholder.dart';

class SuperAdminSystemHealthScreen extends StatelessWidget {
  const SuperAdminSystemHealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SuperAdminModulePlaceholder(
      title: 'Kesehatan Sistem',
      icon: Icons.monitor_outlined,
    );
  }
}
