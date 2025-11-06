import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/features/profile/presentation/bloc/profile_state.dart';
import 'package:zye/features/profile/presentation/widgets/card_container.dart';
import 'package:zye/features/profile/presentation/widgets/info_row.dart';
import 'package:zye/features/profile/presentation/widgets/profile_tile.dart';
import '../../../core/helpers/database_helper.dart';
import '../../../core/helpers/responsive_fonts.dart';
import '../../home/presentation/screens/HomePage.dart';
import '../../booking/presentation/bookings_page.dart';
import 'bloc/profile_bloc.dart';
import 'bloc/profile_event.dart';
import 'saved_addresses_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(LoadProfileData());
  }

  // Future<void> _logout(BuildContext context) async {
  //   try {
  //     await _databaseHelper.clearAllUsers();
  //     await _databaseHelper.clearAuthToken();
  //
  //     if (mounted) {
  //       context.go('/onboarding');
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('Error logging out: $e'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   }
  // }
  //
  // String _getUserDisplayName() {
  //   if (_userData != null &&
  //       _userData!['name'] != null &&
  //       _userData!['name'].toString().isNotEmpty) {
  //     return _userData!['name'];
  //   }
  //   return 'User';
  // }
  //
  // String _getUserPhone() {
  //   if (_userData != null && _userData!['phone_number'] != null) {
  //     return _userData!['phone_number'];
  //   }
  //   return '+91 0000000000';
  // }
  //
  // String _getUserEmail() {
  //   if (_userData != null &&
  //       _userData!['email'] != null &&
  //       _userData!['email'].toString().isNotEmpty) {
  //     return _userData!['email'];
  //   }
  //   return 'email@example.com';
  // }
  //
  // String _getUserAddress() {
  //   if (_userData != null) {
  //     List<String> addressParts = [];
  //
  //     if (_userData!['address'] != null &&
  //         _userData!['address'].toString().isNotEmpty) {
  //       addressParts.add(_userData!['address']);
  //     }
  //     if (_userData!['city'] != null &&
  //         _userData!['city'].toString().isNotEmpty) {
  //       addressParts.add(_userData!['city']);
  //     }
  //     if (_userData!['state'] != null &&
  //         _userData!['state'].toString().isNotEmpty) {
  //       addressParts.add(_userData!['state']);
  //     }
  //     if (_userData!['pin_code'] != null &&
  //         _userData!['pin_code'].toString().isNotEmpty) {
  //       addressParts.add(_userData!['pin_code']);
  //     }
  //     if (_userData!['country'] != null &&
  //         _userData!['country'].toString().isNotEmpty) {
  //       addressParts.add(_userData!['country']);
  //     }
  //
  //     if (addressParts.isNotEmpty) {
  //       return addressParts.join(', ');
  //     }
  //   }
  //   return 'Address not available';
  // }

  String _formatAddress(Map<String, dynamic> data) {
    final parts = [
      data['address'],
      data['city'],
      data['state'],
      data['pin_code'],
      data['country'],
    ].where((v) => v != null && v.toString().isNotEmpty).toList();

    return parts.isNotEmpty ? parts.join(', ') : AppStrings.addressNotAvailable;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state.status == ProfileStatus.logoutSuccess) {
            context.go("/onboarding");
          } else if (state.status == ProfileStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text(state.errorMessage ?? AppStrings.somethingWentWrong),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          final userData = state.userData ?? {};
          String displayName =
              (userData['name']?.toString().isNotEmpty ?? false)
                  ? userData['name']
                  : "User";
          String phone = userData['phone_number'] ?? '+91 0000000000';
          String email = userData['email'] ?? 'email@example.com';
          String address = _formatAddress(userData);
          return Container(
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
              child: state.status == ProfileStatus.loading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Bar
                            Row(
                              children: [
                                IconButton(
                                  icon: Image.asset(
                                    AppImages.arrowCircleLeft,
                                    width: 32,
                                    height: 32,
                                  ),
                                  onPressed: () => context.go('/home'),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  AppStrings.myAccount,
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
                                  margin: const EdgeInsets.only(top: 20),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const SizedBox(width: 90),
                                          Expanded(
                                            child: Text(
                                              displayName,
                                              style: ResponsiveFonts
                                                      .headlineMedium(context)
                                                  .copyWith(
                                                color: const Color(0xFF22223B),
                                              ),
                                            ),
                                          ),
                                          Image.asset(
                                            AppImages.edit,
                                            width: 24,
                                            height: 24,
                                            color: const Color(0xFFB0B0C3),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const SizedBox(width: 90),
                                          Expanded(
                                            child: Text(
                                              phone,
                                              style: ResponsiveFonts.bodyLarge(
                                                      context)
                                                  .copyWith(
                                                color: const Color(0xFF6C6C80),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 24),
                                      InfoRow(icon: Icons.email, value: email),
                                      const SizedBox(height: 16),
                                      InfoRow(
                                          icon: Icons.location_on,
                                          value: address),
                                    ],
                                  ),
                                ),
                                Positioned(
                                  left: 0,
                                  top: -20,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: Image.asset(
                                      AppImages.person,
                                      width: 120,
                                      height: 130,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 28),

                            CardContainer(
                              title: AppStrings.accountInfo,
                              tiles: [
                                const ProfileTile(
                                  label: AppStrings.profileInfo,
                                  trailing: Icon(
                                    Icons.chevron_right_rounded,
                                    color: Color(0xFFB0B0C3),
                                  ),
                                ),
                                ProfileTile(
                                  fallbackIcon: Icons.location_on,
                                  label: AppStrings.savedAddress,
                                  onTap: () {
                                    context.push("/profile/savedAddressesScreen");
                                    // Navigator.push(
                                    //   context,
                                    //   MaterialPageRoute(
                                    //     builder: (context) =>
                                    //         const SavedAddressesScreen(),
                                    //   ),
                                    // );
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
                                          borderRadius:
                                              BorderRadius.circular(12),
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
                                ProfileTile(
                                  fallbackIcon: Icons.account_balance_wallet,
                                  label: AppStrings.myWallet,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFD7F4DD),
                                          borderRadius:
                                              BorderRadius.circular(12),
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
                                const ProfileTile(
                                  fallbackIcon: Icons.settings,
                                  label: AppStrings.settings,
                                  trailing: Icon(Icons.chevron_right_rounded,
                                      color: Color(0xFFB0B0C3)),
                                  showDivider: false,
                                ),
                              ],
                            ),
                            const SizedBox(height: 28),
                            const CardContainer(
                              title: AppStrings.helpAndSupport,
                              tiles: [
                                ProfileTile(
                                  icon: AppImages.question,
                                  label: AppStrings.support,
                                  trailing: Icon(
                                    Icons.chevron_right_rounded,
                                    color: Color(0xFFB0B0C3),
                                  ),
                                ),
                                ProfileTile(
                                  icon: AppImages.terms,
                                  label: AppStrings.termsAndConditions,
                                  trailing: Icon(Icons.chevron_right_rounded,
                                      color: Color(0xFFB0B0C3)),
                                  showDivider: false,
                                ),
                              ],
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
                                          title: const Text(AppStrings.logout),
                                          content: const Text(
                                              AppStrings.sureForLogout),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  context.pop(false),
                                              // Navigator.of(context)
                                              //     .pop(false),
                                              child: const Text(AppStrings.cancel),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                            context.pop(true),
                                                  // Navigator.of(context)
                                                  //     .pop(true),
                                              child: const Text(AppStrings.logout),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    if (shouldLogout == true) {
                                      context
                                          .read<ProfileBloc>()
                                          .add(LogoutRequested());
                                    }
                                  },
                                  icon: const Icon(Icons.logout,
                                      color: Colors.white),
                                  label: Text(
                                    AppStrings.logout.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF8F8F),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 18),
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
          );
        },
      ),
    );
  }
}
