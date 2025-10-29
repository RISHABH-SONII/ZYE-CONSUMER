import 'package:flutter/material.dart';
import '../../../core/helpers/database_helper.dart';
import '../../../core/helpers/responsive_fonts.dart';
import '../../home/presentation/screens/HomePage.dart';
import '../../booking/presentation/bookings_page.dart';
import 'saved_addresses_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  Map<String, dynamic>? _userData;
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
          _userData = user;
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
    if (_userData != null &&
        _userData!['name'] != null &&
        _userData!['name'].toString().isNotEmpty) {
      return _userData!['name'];
    }
    return 'User';
  }

  String _getUserPhone() {
    if (_userData != null && _userData!['phone_number'] != null) {
      return _userData!['phone_number'];
    }
    return '+91 0000000000';
  }

  String _getUserEmail() {
    if (_userData != null &&
        _userData!['email'] != null &&
        _userData!['email'].toString().isNotEmpty) {
      return _userData!['email'];
    }
    return 'email@example.com';
  }

  String _getUserAddress() {
    if (_userData != null) {
      List<String> addressParts = [];

      if (_userData!['address'] != null &&
          _userData!['address'].toString().isNotEmpty) {
        addressParts.add(_userData!['address']);
      }
      if (_userData!['city'] != null &&
          _userData!['city'].toString().isNotEmpty) {
        addressParts.add(_userData!['city']);
      }
      if (_userData!['state'] != null &&
          _userData!['state'].toString().isNotEmpty) {
        addressParts.add(_userData!['state']);
      }
      if (_userData!['pin_code'] != null &&
          _userData!['pin_code'].toString().isNotEmpty) {
        addressParts.add(_userData!['pin_code']);
      }
      if (_userData!['country'] != null &&
          _userData!['country'].toString().isNotEmpty) {
        addressParts.add(_userData!['country']);
      }

      if (addressParts.isNotEmpty) {
        return addressParts.join(', ');
      }
    }
    return 'Address not available';
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Color(0xFFcdcdeb),
                Colors.white,
              ],
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Color(0xFFcdcdeb), // bottom
              Colors.white, // top
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Bar
                  Row(
                    children: [
                      IconButton(
                        icon: Image.asset(
                          'assets/images/icons/Arrow circle left.png',
                          width: 32,
                          height: 32,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'My Account',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF22223B),
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Profile Card with overlapping image - exactly matching image layout
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Main profile card
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(
                            top: 20), // Moved up by 50px from previous 50px
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top row with name and edit icon
                            Row(
                              children: [
                                const SizedBox(
                                    width: 90), // Adjusted for better alignment
                                Expanded(
                                  child: Text(
                                    _getUserDisplayName(),
                                    style:
                                        ResponsiveFonts.headlineMedium(context)
                                            .copyWith(
                                      color: const Color(0xFF22223B),
                                    ),
                                  ),
                                ),
                                Image.asset(
                                  'assets/images/icons/edit.png',
                                  width: 24,
                                  height: 24,
                                  color: const Color(0xFFB0B0C3),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            // Phone number row
                            Row(
                              children: [
                                const SizedBox(width: 90), // Aligned with name
                                Expanded(
                                  child: Text(
                                    _getUserPhone(),
                                    style: ResponsiveFonts.bodyLarge(context)
                                        .copyWith(
                                      color: const Color(0xFF6C6C80),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            // Email section
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFB5B5DB),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.email,
                                      size: 20,
                                      color: Color(0xFFFFFFFF),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _getUserEmail(),
                                    style: ResponsiveFonts.titleLarge(context)
                                        .copyWith(
                                            color: const Color(0xFF2D2F32),
                                            fontWeight: FontWeight.w400,
                                            fontSize: 14,
                                            letterSpacing: 1),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Address section
                            Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFB5B5DB),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.location_on,
                                      size: 20,
                                      color: Color(0xFFFFFFFF),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _getUserAddress(),
                                    style: ResponsiveFonts.titleLarge(context)
                                        .copyWith(
                                            color: const Color(0xFF2D2F32),
                                            fontWeight: FontWeight.w400,
                                            fontSize: 14,
                                            letterSpacing: 1),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Overlapping Profile Image - positioned to match the image exactly
                      Positioned(
                        left: 0, // Moved closer to left edge
                        top:
                            -20, // Moved up more to maintain overlap with raised card
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              'assets/images/person.png',
                              width:
                                  120, // Reduced from 150 for better proportion
                              height:
                                  130, // Reduced from 160 for better proportion
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  // Account Info
                  Text(
                    'Account Info',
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
                    child: Column(
                      children: [
                        const _ProfileTile(
                          fallbackIcon: Icons.person,
                          label: 'Profile Info',
                          trailing: Icon(Icons.chevron_right_rounded,
                              color: Color(0xFFB0B0C3)),
                        ),
                        _ProfileTile(
                          fallbackIcon: Icons.location_on,
                          label: 'Saved Address',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const SavedAddressesScreen(),
                              ),
                            );
                          },
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 32,
                                height: 32,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD7F4DD),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  '3',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right_rounded,
                                  color: Color(0xFFB0B0C3)),
                            ],
                          ),
                        ),
                        _ProfileTile(
                          fallbackIcon: Icons.account_balance_wallet,
                          label: 'My Wallet',
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD7F4DD),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  '433.00',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.w400,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.chevron_right_rounded,
                                  color: Color(0xFFB0B0C3)),
                            ],
                          ),
                        ),
                        const _ProfileTile(
                          fallbackIcon: Icons.settings,
                          label: 'Settings',
                          trailing: Icon(Icons.chevron_right_rounded,
                              color: Color(0xFFB0B0C3)),
                          showDivider: false, // Last item, no divider
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  // Help & Support
                  Text(
                    'Help & Support',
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
                    child: const Column(
                      children: [
                        _ProfileTile(
                          icon: 'assets/images/icons/question.png',
                          label: 'Support',
                          trailing: Icon(Icons.chevron_right_rounded,
                              color: Color(0xFFB0B0C3)),
                        ),
                        _ProfileTile(
                          icon: 'assets/images/icons/terms.png',
                          label: 'Terms & Conditions',
                          trailing: Icon(Icons.chevron_right_rounded,
                              color: Color(0xFFB0B0C3)),
                          showDivider: false, // Last item, no divider
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Logout Button
                  Center(
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          // Show confirmation dialog
                          final shouldLogout = await showDialog<bool>(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: const Text('Logout'),
                                content: const Text(
                                    'Are you sure you want to logout?'),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(true),
                                    child: const Text('Logout'),
                                  ),
                                ],
                              );
                            },
                          );

                          if (shouldLogout == true) {
                            try {
                              // Clear all user data from database
                              await _databaseHelper.clearAuthToken();
                              await _databaseHelper.clearAllUsers();
                              if (mounted) {
                                // Navigate to onboarding screen
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  '/onboarding',
                                  (route) => false,
                                );
                              }
                            } catch (e) {
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Error logging out: $e'),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                              }
                            }
                          }
                        },
                        icon: const Icon(Icons.logout, color: Colors.white),
                        label: const Text(
                          'LOGOUT',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF8F8F),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
      // bottomNavigationBar: Container(
      //   decoration: const BoxDecoration(
      //     color: Colors.white,
      //     borderRadius: BorderRadius.vertical(top: Radius.circular(0)),
      //     boxShadow: [
      //       BoxShadow(
      //         color: Color(0x11000000),
      //         blurRadius: 12,
      //         offset: Offset(0, -2),
      //       ),
      //     ],
      //   ),
      //   child: BottomNavigationBar(
      //     type: BottomNavigationBarType.fixed,
      //     backgroundColor: Colors.transparent,
      //     elevation: 0,
      //     selectedItemColor: const Color(0xFF167489),
      //     unselectedItemColor: Colors.grey[400],
      //     showSelectedLabels: false,
      //     showUnselectedLabels: false,
      //     items: [
      //       BottomNavigationBarItem(
      //         icon: Image.asset(
      //           'assets/images/icons/homeicon.png',
      //           width: 22,
      //           height: 22,
      //           color: Colors.grey[400],
      //         ),
      //         activeIcon: Image.asset(
      //           'assets/images/icons/homeicon.png',
      //           width: 22,
      //           height: 22,
      //           color: const Color(0xFF167489),
      //         ),
      //         label: 'Home',
      //       ),
      //       BottomNavigationBarItem(
      //         icon: Image.asset(
      //           'assets/images/icons/copy.png',
      //           width: 22,
      //           height: 22,
      //           color: Colors.grey[400],
      //         ),
      //         activeIcon: Image.asset(
      //           'assets/images/icons/copy.png',
      //           width: 22,
      //           height: 22,
      //           color: const Color(0xFF167489),
      //         ),
      //         label: 'Orders',
      //       ),
      //       BottomNavigationBarItem(
      //         icon: Image.asset(
      //           'assets/images/icons/text.png',
      //           width: 22,
      //           height: 22,
      //           color: Colors.grey[400],
      //         ),
      //         activeIcon: Image.asset(
      //           'assets/images/icons/text.png',
      //           width: 22,
      //           height: 22,
      //           color: const Color(0xFF167489),
      //         ),
      //         label: 'Feed',
      //       ),
      //       BottomNavigationBarItem(
      //         icon: Container(
      //           decoration: BoxDecoration(
      //             shape: BoxShape.circle,
      //           ),
      //           child: Image.asset(
      //             'assets/images/icons/user.png',
      //             width: 22,
      //             height: 22,
      //             color: const Color(0xFF167489),
      //           ),
      //         ),
      //         label: 'Profile',
      //       ),
      //     ],
      //     currentIndex: 3, // Profile selected
      //     onTap: (index) {
      //       if (index == 0) {
      //         Navigator.of(context).pushAndRemoveUntil(
      //           MaterialPageRoute(builder: (context) => const HomePage()),
      //           (route) => false,
      //         );
      //       } else if (index == 1) {
      //         Navigator.of(context).push(
      //           MaterialPageRoute(
      //             builder: (context) => const BookingsPage(),
      //           ),
      //         );
      //       } else if (index == 3) {
      //         // Already on profile page, do nothing
      //         // No action needed when already on profile page
      //       } else {
      //         // For other navigation items, you can add navigation logic here
      //         // For now, they do nothing
      //       }
      //     },
      //   ),
      // ),
    );
  }
}

class _ProfileTile extends StatelessWidget {
  final String? icon; // asset path or null
  final IconData? fallbackIcon; // Flutter icon if asset is not available
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;
  final bool showDivider;
  const _ProfileTile({
    this.icon,
    this.fallbackIcon,
    required this.label,
    required this.trailing,
    this.onTap,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFB5B5DB),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: icon != null
                  ? Image.asset(
                      icon!,
                      width: 24,
                      height: 24,
                      color: Colors.white,
                    )
                  : Icon(
                      fallbackIcon ?? Icons.info_outline,
                      color: Colors.white,
                      size: 18,
                    ),
            ),
          ),
          title: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Color(0xFF2D2F32),
            ),
          ),
          trailing: trailing,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
        ),
        if (showDivider)
          const Divider(
            height: 0,
            thickness: 1,
            color: Color(0xFFEFEFEF),
            indent: 16,
            endIndent: 16,
          ),
      ],
    );
  }
}
