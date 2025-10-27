import 'package:flutter/material.dart';
import '../../../core/helpers/database_helper.dart';
import '../../../core/helpers/responsive_fonts.dart';
import '../../booking/presentation/bookings_page.dart';
import '../../profile/presentation/profile_page.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  String? _userName;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final user = await _databaseHelper.getCurrentUser();
      if (mounted) {
        setState(() {
          _userName = user?['name'];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  String _getUserDisplayName() {
    if (_userName != null && _userName!.isNotEmpty) {
      return _userName!;
    }
    return 'User';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFF5F4FB), // top soft purple
                Color(0xFFE3E0F7), // bottom soft purple
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading notifications...',
                    style: ResponsiveFonts.mutedText(
                      context,
                      ResponsiveFonts.bodyLarge(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF5F4FB), // top soft purple
              Color(0xFFE3E0F7), // bottom soft purple
            ],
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
                  // Header Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Image.asset(
                          'assets/images/icons/Arrow circle left.png',
                          width: 40,
                          height: 40,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Notification',
                          style: ResponsiveFonts.headlineLarge(context),
                        ),
                      ),
                      const CircleAvatar(
                        radius: 24,
                        backgroundImage:
                            AssetImage('assets/images/user (3) 1.png'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Today Section
                  Text(
                    'Today',
                    style: ResponsiveFonts.headlineSmall(context),
                  ),
                  const SizedBox(height: 16),
                  const _NotificationCardGroup(
                    notifications: [
                      _NotificationItem(
                        iconAsset: 'assets/images/icons/percent.png',
                        title: "Today's Special Offers",
                        subtitle: 'Book your first ride & get 40% discount',
                      ),
                      _NotificationItem(
                        iconAsset: 'assets/images/icons/pay.png',
                        title: 'PaymentSuccessfull',
                        subtitle: 'Payment through Debit Card is successful',
                      ),
                      _NotificationItem(
                        iconAsset: 'assets/images/icons/booked.png',
                        title: 'Cab booked Successfully',
                        subtitle: 'Your booking is successful and confirmed',
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Yesterday Section
                  Text(
                    'Yesterday',
                    style: ResponsiveFonts.headlineSmall(context).copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const _NotificationCardGroup(
                    notifications: [
                      _NotificationItem(
                        iconAsset: 'assets/images/icons/percent.png',
                        title: "Today's Special Offers",
                        subtitle: 'Extra 25% Off on first booking',
                      ),
                      _NotificationItem(
                        iconAsset: 'assets/images/icons/booked.png',
                        title: 'New Category Services',
                        subtitle: 'New Service category added',
                      ),
                      _NotificationItem(
                        iconAsset: 'assets/images/icons/credit.png',
                        title: 'Credit Card Connected',
                        subtitle: 'New payment method added',
                      ),
                      _NotificationItem(
                        iconAsset: 'assets/images/icons/mail.png',
                        title: 'Your Email Address Confirmed',
                        subtitle: 'Email ID updated',
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  // Date Section
                  Text(
                    'August 21,2022',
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
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF167489),
        unselectedItemColor: const Color(0xFFBFC3C9),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        currentIndex: 2, // Notification page index
        elevation: 0,
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else if (index == 1) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const BookingsPage(),
              ),
            );
          } else if (index == 2) {
            // Already on Notification page
          } else if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const ProfilePage(),
              ),
            );
          }
        },
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icons/homeicon.png',
              width: 28,
              height: 28,
              color: const Color(0xFFBFC3C9),
            ),
            activeIcon: Image.asset(
              'assets/images/icons/homeicon.png',
              width: 28,
              height: 28,
              color: const Color(0xFF167489),
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icons/copy.png',
              width: 28,
              height: 28,
              color: const Color(0xFFBFC3C9),
            ),
            activeIcon: Image.asset(
              'assets/images/icons/copy.png',
              width: 28,
              height: 28,
              color: const Color(0xFF167489),
            ),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icons/text.png',
              width: 28,
              height: 28,
              color: const Color(0xFFBFC3C9),
            ),
            activeIcon: Image.asset(
              'assets/images/icons/text.png',
              width: 28,
              height: 28,
              color: const Color(0xFF167489),
            ),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icons/user.png',
              width: 28,
              height: 28,
              color: const Color(0xFFBFC3C9),
            ),
            activeIcon: Image.asset(
              'assets/images/icons/user.png',
              width: 28,
              height: 28,
              color: const Color(0xFF167489),
            ),
            label: 'Profile',
          ),
        ],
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
