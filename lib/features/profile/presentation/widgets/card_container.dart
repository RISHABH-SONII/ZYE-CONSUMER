import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:zye/core/helpers/responsive_fonts.dart';
import 'package:zye/features/profile/presentation/widgets/profile_tile.dart';

class CardContainer extends StatelessWidget {
  final String title;
  final List<ProfileTile> tiles;

  const CardContainer({super.key, required this.title, required this.tiles});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: ResponsiveFonts.headlineLarge(context).copyWith(
              color: const Color(0xFF2D2F32),
              fontWeight: FontWeight.w400,
              fontSize: 16,
              letterSpacing: 1),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(children: tiles),
        ),
      ],
    );
  }
}
