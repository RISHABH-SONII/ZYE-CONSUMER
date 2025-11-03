import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_images.dart';

// import 'package:zye/features/booking/presentation/bloc/booking_event.dart';
import 'package:zye/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:zye/features/notifications/presentation/bloc/notification_events.dart';
import 'package:zye/features/notifications/presentation/bloc/notification_state.dart';
import '../../../../core/helpers/database_helper.dart';
import '../../../../core/helpers/responsive_fonts.dart';
import '../../../booking/presentation/bookings_page.dart' as page;
import '../../../profile/presentation/profile_page.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  // final DatabaseHelper _databaseHelper = DatabaseHelper();
  // String? _userName;
  // bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // _loadUserData();
    context.read<NotificationBloc>().add(LoadUserData());
  }

  // Future<void> _loadUserData() async {
  //   try {
  //     final user = await _databaseHelper.getCurrentUser();
  //     if (mounted) {
  //       setState(() {
  //         _userName = user?['name'];
  //         _isLoading = false;
  //       });
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       setState(() {
  //         _isLoading = false;
  //       });
  //     }
  //   }
  // }
  //
  // String _getUserDisplayName() {
  //   if (_userName != null && _userName!.isNotEmpty) {
  //     return _userName!;
  //   }
  //   return 'User';
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BlocConsumer<NotificationBloc, NotificationState>(
        listener: (context, state) {
          if (state is NotificationError) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          if (state is NotificationLoading || state is NotificationInitial) {
            return _buildLoading(context);
          } else if (state is NotificationLoaded) {
            return _buildMainUI(context, state.userName);
          } else if (state is NotificationError) {
            return _buildError(context, state.message);
          }
          return const SizedBox();
        },
      ),
    );
  }

// if (_isLoading) {
//   return Scaffold(
//     backgroundColor: Colors.transparent,
//     body: Container(
//       width: double.infinity,
//       height: double.infinity,
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [
//             Color(0xFFF5F4FB), // top soft purple
//             Color(0xFFE3E0F7), // bottom soft purple
//           ],
//         ),
//       ),
//       child: SafeArea(
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               const CircularProgressIndicator(),
//               const SizedBox(height: 16),
//               Text(
//                 'Loading notifications...',
//                 style: ResponsiveFonts.mutedText(
//                   context,
//                   ResponsiveFonts.bodyLarge(context),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     ),
//   );
// }

  Widget _buildLoading(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF5F4FB), Color(0xFFE3E0F7)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              "Loading notifications...",
              style: ResponsiveFonts.mutedText(
                context,
                ResponsiveFonts.bodyLarge(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.center,
      child: Text(
        message,
        style: ResponsiveFonts.bodyLarge(context),
      ),
    );
  }

  Widget _buildMainUI(BuildContext context, String message) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF5F4FB), Color(0xFFE3E0F7)],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Image.asset(
                        AppImages.arrowCircleLeft,
                        width: 40,
                        height: 40,
                      ),
                      onPressed: () => context.go('/home'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Notification",
                        style: ResponsiveFonts.headlineLarge(context),
                      ),
                    ),
                    const CircleAvatar(
                      radius: 24,
                      backgroundImage: AssetImage(AppImages.user),
                    )
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  "Today",
                  style: ResponsiveFonts.headlineSmall(context),
                ),
                const SizedBox(height: 16),
                const _NotificationCardGroup(
                  notifications: [
                    _NotificationItem(
                      iconAsset: AppImages.percent,
                      title: "Today's Special Offers",
                      subtitle: "Book your first ride & get 40% discount",
                    ),
                    _NotificationItem(
                      iconAsset: AppImages.pay,
                      title: 'PaymentSuccessfull',
                      subtitle: 'Payment through Debit Card is successful',
                    ),
                    _NotificationItem(
                      iconAsset: AppImages.booked,
                      title: 'Cab booked Successfully',
                      subtitle: 'Your booking is successful and confirmed',
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  "Yesterday",
                  style: ResponsiveFonts.headlineSmall(context).copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                const _NotificationCardGroup(
                  notifications: [
                    _NotificationItem(
                      iconAsset: AppImages.percent,
                      title: "Today's Special Offers",
                      subtitle: 'Extra 25% Off on first booking',
                    ),
                    _NotificationItem(
                      iconAsset: AppImages.booked,
                      title: 'New Category Services',
                      subtitle: 'New Service category added',
                    ),
                    _NotificationItem(
                      iconAsset: AppImages.credit,
                      title: 'Credit Card Connected',
                      subtitle: 'New payment method added',
                    ),
                    _NotificationItem(
                      iconAsset: AppImages.mail,
                      title: 'Your Email Address Confirmed',
                      subtitle: 'Email ID updated',
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  "August 21,2022",
                  style: ResponsiveFonts.titleLarge(context).copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationCardGroup extends StatelessWidget {
  final List<_NotificationItem> notifications;

  const _NotificationCardGroup({required this.notifications});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: List.generate(notifications.length, (index) {
          final item = notifications[index];
          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    (item.iconAsset != null &&
                            item.iconAsset!.contains('percent.png'))
                        ? Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF0EFFB),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Center(
                              child: Image.asset(
                                item.iconAsset!,
                                width: 28,
                                height: 28,
                              ),
                            ),
                          )
                        : SizedBox(
                            width: 60,
                            height: 60,
                            child: Center(
                              child: item.iconAsset != null
                                  ? Image.asset(
                                      item.iconAsset!,
                                      width: 50,
                                      height: 50,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: ResponsiveFonts.titleLarge(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.subtitle,
                            style: ResponsiveFonts.bodyMedium(context).copyWith(
                              color: const Color(0xFFB0B1B6),
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (index != notifications.length - 1)
                const Divider(
                    height: 1, thickness: 1, color: Color(0xFFF0F0F0)),
            ],
          );
        }),
      ),
    );
  }
}

class _NotificationItem {
  final String? iconAsset;
  final String title;
  final String subtitle;

  const _NotificationItem({
    this.iconAsset,
    required this.title,
    required this.subtitle,
  });
}
