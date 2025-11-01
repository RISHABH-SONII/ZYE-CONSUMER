import 'package:flutter/material.dart';

class ProfileTile extends StatelessWidget {
  final String? icon;
  final IconData? fallbackIcon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool showDivider;

  const ProfileTile({
    super.key,
    this.icon,
    this.fallbackIcon,
    required this.label,
    required this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFB5B5DB),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: icon != null
                  ? Image.asset(icon!, width: 24, height: 24, color: Colors.white)
                  : Icon(fallbackIcon ?? Icons.info_outline,
                  color: Colors.white, size: 18),
            ),
          ),
          title: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Color(0xFF2D2F32),
            ),
          ),
          trailing: trailing,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        ),
        if (showDivider)
          const Divider(
            height: 0,
            thickness: 1,
            color: Color(0xFFEFEFEF),
            indent: 16,
            endIndent: 16,
          ),
      ],
    );
  }
}
