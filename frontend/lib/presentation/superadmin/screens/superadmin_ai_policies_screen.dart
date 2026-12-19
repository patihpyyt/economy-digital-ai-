import 'package:flutter/material.dart';

import '../components/superadmin_module_placeholder.dart';

class SuperAdminAiPoliciesScreen extends StatelessWidget {
  const SuperAdminAiPoliciesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SuperAdminModulePlaceholder(
      title: 'Kebijakan AI',
      icon: Icons.tune_outlined,
    );
  }
}
