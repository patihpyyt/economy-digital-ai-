import 'package:flutter/material.dart';

const _moduleText = Color(0xFF172033);
const _moduleSecondary = Color(0xFF64748B);
const _moduleBorder = Color(0xFFE5EAF3);

class SuperAdminModulePlaceholder extends StatelessWidget {
  const SuperAdminModulePlaceholder({
    super.key,
    required this.title,
    required this.icon,
  });

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: _moduleBorder),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 32, color: _moduleText),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _moduleText,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Halaman ini dapat dibuka, tetapi API pengelolaannya belum '
                  'tersedia. Data tidak ditampilkan sampai endpoint terhubung.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _moduleSecondary,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
