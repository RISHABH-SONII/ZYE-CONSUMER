import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/helpers/responsive_fonts.dart';

class PaymentHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF167489),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
              iconSize: 22,
            ),
          ),
          Text(
            AppStrings.paymentMethod,
            style: ResponsiveFonts.headlineMedium(context).copyWith(
              color: Colors.black87,
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFF167489),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () {},
              iconSize: 22,
            ),
          ),
        ],
      ),
    );
  }
}
