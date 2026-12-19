import 'package:flutter/material.dart';

import '../components/superadmin_module_placeholder.dart';

class SuperAdminAiMonitoringScreen extends StatelessWidget {
  const SuperAdminAiMonitoringScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SuperAdminModulePlaceholder(
      title: 'Monitoring AI',
      icon: Icons.monitor_heart_outlined,
    );
  }
}
