import 'package:flutter/material.dart';

import '../components/superadmin_module_placeholder.dart';

class SuperAdminComplaintsScreen extends StatelessWidget {
  const SuperAdminComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SuperAdminModulePlaceholder(
      title: 'Komplain',
      icon: Icons.support_agent_outlined,
    );
  }
}
