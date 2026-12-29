import 'package:flutter/material.dart';

class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader({
    super.key,
    required this.label,
    required this.icon,
    required this.scheme,
  });

  final String label;
  final IconData icon;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 22, color: scheme.onSurface),
          const SizedBox(width: 10),
          Flexible(
            child: Text(label, style: Theme.of(context).textTheme.titleLarge),
          ),
        ],
      ),
    );
  }
}
