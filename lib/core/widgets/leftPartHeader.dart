import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/helpers/responsive_fonts.dart';
import 'package:zye/features/notifications/presentation/screens/notification_page.dart';

class LeftPartHeader extends StatelessWidget {
  final String userName;
  final bool isNotificationVisible;

  const LeftPartHeader(
      {super.key, required this.userName, required this.isNotificationVisible});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          AppImages.personCircular,
          fit: BoxFit.fill,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                AppStrings.headLine,
                style: ResponsiveFonts.whiteText(
                  context,
                  ResponsiveFonts.bodySmall(context).copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ),
              Text(
                userName.toString(),
                style: ResponsiveFonts.whiteText(
                  context,
                  ResponsiveFonts.headlineSmall(context),
                ),
              ),
            ],
          ),
        ),
        isNotificationVisible
            ? IconButton(
                icon: const Icon(
                  Icons.notifications_rounded,
                  color: Colors.white,
                  size: 32,
                ),
                onPressed: () {
                  context.push("/home/notifications");
                },
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}
