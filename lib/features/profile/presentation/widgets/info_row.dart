import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:zye/core/helpers/responsive_fonts.dart';

class InfoRow extends StatelessWidget {
  final IconData icon;
  final String value;

  const InfoRow({super.key, required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFB5B5DB),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Icon(icon, size: 20, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            style: ResponsiveFonts.titleLarge(context).copyWith(
              color: const Color(0xFF2D2F32),
              fontWeight: FontWeight.w400,
              fontSize: 14,
              letterSpacing: 1,
            ),
          ),
        ),
      ],
    );
  }
}
