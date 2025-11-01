import 'package:flutter/material.dart';

class CustomRadioSelector extends StatelessWidget {
  final bool selected;
  const CustomRadioSelector({super.key, required this.selected});

  @override
  Widget build(BuildContext context) {
    final Color color =
    selected ? const Color(0xFF167489) : Colors.grey.shade400;
    return SizedBox(
      width: 32,
      height: 32,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer colored ring
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: color,
                  width: 4,
                ),
              ),
            ),
            // Middle white ring
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                border: Border.all(
                  color: Colors.white,
                  width: 2,
                ),
              ),
            ),
            // Inner colored dot
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}