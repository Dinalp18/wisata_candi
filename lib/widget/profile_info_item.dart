import 'package:flutter/material.dart';

class ProfileInfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final bool showEditIcon;
  final VoidCallback? onEditPressed;

  const ProfileInfoItem({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    this.showEditIcon = false,
    this.onEditPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width / 3,
          child: Row(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Text(
            ': $value',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        if (showEditIcon)
          IconButton(
            onPressed: onEditPressed,
            icon: const Icon(Icons.edit),
            tooltip: 'Ubah $label',
          ),
      ],
    );
  }
}
