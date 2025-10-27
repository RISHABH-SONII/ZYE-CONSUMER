import 'package:flutter/material.dart';

class ArrivalCircleWidget extends StatelessWidget {
  const ArrivalCircleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Main large teal circle
        Container(
          width: 140,
          height: 140,
          decoration: const BoxDecoration(
            color: Color(0xFF167489),
            shape: BoxShape.circle,
          ),
        ),
        // Top
        Positioned(
          top: 5,
          left :100,
          child: Container(
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: Color(0xFF167489),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Top-right
        Positioned(
          top: 10,
          right: 0,
          child: Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: Color(0xFF167489),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Right
        
        
        // Bottom-right
        Positioned(
          bottom: 18,
          right: 8,
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF167489),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Bottom
       
        // Bottom-left
        Positioned(
          bottom: 5,
          left: 28,
          child: Container(
            width: 15,
            height: 15,
            decoration: const BoxDecoration(
              color: Color(0xFF167489),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Left
        Positioned(
          left: 13,
          top: 130,
          child: Container(
            width: 6,
            height: 6,
            decoration: const BoxDecoration(
              color: Color(0xFF167489),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Top-left
        Positioned(
          top: 5,
          left: 5,
          child: Container(
            width: 12,
            height: 12,
            decoration: const BoxDecoration(
              color: Color(0xFF167489),
              shape: BoxShape.circle,
            ),
          ),
        ),
        // Location icon
        const Icon(
          Icons.location_on,
          size: 70,
          color: Colors.white,
        ),
      ],
    );
  }
} 