import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zye/core/constants/app_strings.dart';

import '../../../../core/helpers/responsive_fonts.dart';

class ServiceCard extends StatelessWidget {
  final Color color;
  final double rating;
  final int reviews;
  final String title;
  final String subtitle;
  final bool isHighlighted;
  final Color? bookmarkColor;
  final String? imagePath; // Add image path parameter
  final bool showBookmark;
  final bool isComingSoon;

  const ServiceCard({
    super.key,
    required this.color,
    required this.rating,
    required this.reviews,
    required this.title,
    required this.subtitle,
    this.isHighlighted = false,
    this.bookmarkColor,
    this.imagePath, // Add this parameter
    this.showBookmark = true,
    this.isComingSoon = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none, // Allow children to overflow
      children: [
        Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              if (isHighlighted)
                BoxShadow(
                  color: color.withOpacity(0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                )
              else
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(18),
                ),
                child: imagePath != null
                    ? ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    imagePath!,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                )
                    : null,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: Colors.amber, size: 22),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
                          style: ResponsiveFonts.bodyMedium(context).copyWith(
                            color:
                            isHighlighted ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${reviews.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")} reviews)',
                          style: ResponsiveFonts.bodyMedium(context).copyWith(
                            color: isHighlighted
                                ? Colors.white70
                                : Colors.grey[500],
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      title,
                      style: ResponsiveFonts.bodyMedium(context).copyWith(
                        color: isHighlighted ? Colors.white : Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: ResponsiveFonts.bodySmall(context).copyWith(
                        color: isHighlighted ? Colors.white : Colors.grey[600],
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (showBookmark)
          Positioned(
            top: 8,
            right: 8,
            child: Icon(
              Icons.bookmark_rounded,
              color: bookmarkColor ??
                  const Color(0xFF167489), // Use custom color if provided
              size: 32,
            ),
          ),
        if (isComingSoon)
          Positioned(
            top: -4,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF167489),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                    spreadRadius: 1,
                  ),
                  BoxShadow(
                    color: const Color(0xFF167489).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                    spreadRadius: -2,
                  ),
                ],
              ),
              child: Text(
                AppStrings.comingSoon,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
