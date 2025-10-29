import 'package:flutter/material.dart';

import '../../../../core/config/navigation/all_direction_navigator.dart';
import '../../../../core/helpers/responsive_fonts.dart';
import '../../../notifications/presentation/screens/notification_page.dart';
import '../painters/purple_tail_painter.dart';
import '../painters/simple_header_painter.dart';

class HomePageHeader extends StatelessWidget {
  final double height;
  final String? userName;
  final String? userPhone;

  const HomePageHeader({
    super.key,
    this.height = 218,
    this.userName,
    this.userPhone,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height + 30, // Add extra height for the purple tail
      child: Stack(
        children: [
          // Purple gradient tail positioned behind
          Positioned(
            bottom: 26, // Align at the bottom
            left: 0,
            right: 0,
            child: SizedBox(
              height: 135, // Height from SVG
              child: CustomPaint(
                painter: PurpleTailPainter(),
              ),
            ),
          ),
          // Blue header container on top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: height,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(12),
                ),
                child: Stack(
                  children: [
                    CustomPaint(
                      painter: SimpleHeaderPainter(),
                      child: Container(),
                    ),
                    // Welcome row (profile + text)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 16,
                      left: 20,
                      right: 70, // leave space for notification icon
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const CircleAvatar(
                              radius: 22,
                              backgroundImage:
                              AssetImage('assets/images/user (3) 1.png'),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'Welcome to ZYE',
                                  style: ResponsiveFonts.whiteText(
                                    context,
                                    ResponsiveFonts.bodySmall(context),
                                  ),
                                ),
                                Text(
                                  userName ?? 'User',
                                  style: ResponsiveFonts.whiteText(
                                    context,
                                    ResponsiveFonts.headlineSmall(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Notification icon (top right)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 16,
                      right: 20,
                      child: IconButton(
                        icon: const Icon(
                          Icons.notifications_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                        onPressed: () {
                          GeneralNavigator(
                              context: context,
                              page: const NotificationPage()).navigateFromRight();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
