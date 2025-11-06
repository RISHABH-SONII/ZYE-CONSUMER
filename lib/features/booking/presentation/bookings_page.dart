import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import '../../../core/helpers/database_helper.dart';
import '../../../core/helpers/responsive_fonts.dart';

class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key});

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  bool isFirstCardExpanded = true;
  bool isSecondCardExpanded = false;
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
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Color(0xFFE6E6FA), // Light purple at bottom
                Color(0xFFF8F8FF), // Lighter purple at top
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
                    AppStrings.loadYourBookings,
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Color(0xFFE6E6FA), // Light purple at bottom
              Color(0xFFF8F8FF), // Lighter purple at top
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header Section
              _buildHeader(),
              // Main Content
              Expanded(
                child: _buildMainContent(),
              ),
            ],
          ),
        ),
      ),
      // bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          // Custom back button with Arrow circle left.png
          GestureDetector(
            onTap: () {
              context.go('/home');
            },
            child: Image.asset(
              AppImages.arrowCircleLeft,
              width: 40,
              height: 40,
            ),
          ),
          const SizedBox(width: 16),
          Text(
            AppStrings.myBookings,
            style: ResponsiveFonts.headlineMedium(context).copyWith(
              color: Colors.black87,
              fontSize: 20,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16), // Added more space above "All Rides"
          Text(
            AppStrings.allRides,
            style: ResponsiveFonts.headlineSmall(context).copyWith(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                _buildBookingCard(
                  driverName: 'Sushant Singh',
                  vehicleType: 'Toyota Calya',
                  vehicleNumber: 'WB18P5834',
                  status: 'Active',
                  statusColor: const Color(0xFF4CAF50), // Bright green
                  distance: '8.9 km',
                  duration: '22 mins',
                  price: '₹ 164.00',
                  date: 'Jul 07, 2025',
                  time: '11:20 AM',
                  pickupLocation: 'Current Location',
                  pickupAddress: 'P19 Motijheel Avenue, WB',
                  dropLocation: 'Astra Tower',
                  dropAddress: '432 Rajarhat Main Road, WB',
                  driverImage: 'assets/images/paji.png', // Sushant Singh image
                  isExpanded: isFirstCardExpanded,
                  onTap: () {
                    setState(() {
                      isFirstCardExpanded = !isFirstCardExpanded;
                    });
                  },
                  isSecondCard: false,
                ),
                const SizedBox(height: 16),
                _buildBookingCard(
                  driverName: 'Ranbir Kapur',
                  vehicleType: 'Toyota Calya',
                  vehicleNumber: 'WB18P2234',
                  status: 'Completed',
                  statusColor: const Color(0xFF167489), // Dark teal/blue color
                  distance: '5.2 km',
                  duration: '15 mins',
                  price: '₹ 120.00',
                  date: 'Jul 06, 2025',
                  time: '09:45 AM',
                  pickupLocation: 'Home',
                  pickupAddress: '123 Park Street, WB',
                  dropLocation: 'Office',
                  dropAddress: '456 Business District, WB',
                  driverImage:
                      'assets/images/user (3) 1.png', // Ranbir Kapur with white turban and red vest
                  isExpanded: isSecondCardExpanded,
                  onTap: () {
                    setState(() {
                      isSecondCardExpanded = !isSecondCardExpanded;
                    });
                  },
                  isSecondCard: false,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildBookingCard({
    required String driverName,
    required String vehicleType,
    required String vehicleNumber,
    required String status,
    required Color statusColor,
    required String distance,
    required String duration,
    required String price,
    required String date,
    required String time,
    required String pickupLocation,
    required String pickupAddress,
    required String dropLocation,
    required String dropAddress,
    required String driverImage,
    required bool isExpanded,
    required VoidCallback onTap,
    required bool isSecondCard, // New parameter to identify second card
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Driver and vehicle info section
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Driver image - square with rounded corners
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: AssetImage(driverImage),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Driver and vehicle details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driverName,
                        style: ResponsiveFonts.primaryText(
                          context,
                          ResponsiveFonts.titleLarge(context),
                        ).copyWith(
                          color:
                              const Color(0xFF165E80), // Dark teal/blue color
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        vehicleType,
                        style: ResponsiveFonts.mutedText(
                          context,
                          ResponsiveFonts.bodyMedium(context),
                        ).copyWith(
                            color: const Color(0xFF095867), // Muted grey color
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.88),
                      ),
                    ],
                  ),
                ),
                // Status and vehicle number
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status,
                        style: ResponsiveFonts.whiteText(
                          context,
                          ResponsiveFonts.labelMedium(context),
                        ).copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      vehicleNumber,
                      style: ResponsiveFonts.labelMedium(context).copyWith(
                        color: const Color(0xFF095867), // Muted grey color
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Only show statistics and date/time for first card
          if (!isSecondCard) ...[
            // Separator line
            Container(
              height: 1,
              color: Colors.grey[200],
              margin: const EdgeInsets.symmetric(horizontal: 20),
            ),
            // Ride summary statistics
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(Icons.location_on, distance,
                      const Color(0xFFB4B4DA)), // Light purple
                  _buildStatItem(Icons.access_time, duration,
                      const Color(0xFFB4B4DA)), // Light purple
                  _buildStatItem(Icons.account_balance_wallet, price,
                      const Color(0xFFB4B4DA)), // Light purple
                ],
              ),
            ),
            // Date and time
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppStrings.dateAndTime,
                    style: ResponsiveFonts.mutedText(
                      context,
                      ResponsiveFonts.bodyMedium(context),
                    ).copyWith(
                      color: const Color(0xFF787878), // Muted grey color
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '$date | $time',
                    style: ResponsiveFonts.bodyMedium(context).copyWith(
                      color: const Color(0xFF787878), // Muted grey color
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            // Separator line
            Container(
              height: 1,
              color: const Color(0xFFEBEBEB),
              margin: const EdgeInsets.symmetric(horizontal: 20),
            ),
            // Expandable location details
            if (isExpanded) ...[
              _buildLocationSection(
                  pickupLocation, pickupAddress, dropLocation, dropAddress),
              const SizedBox(height: 20),
            ],
            // Expand/collapse button
            GestureDetector(
              onTap: onTap,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: Colors.grey[600],
                  size: 20,
                ),
              ),
            ),
          ],
          // For second card: show separator and downward chevron
          if (isSecondCard) ...[
            // Separator line
            Container(
              height: 1,
              color: Colors.grey[200],
              margin: const EdgeInsets.symmetric(horizontal: 20),
            ),
            // Downward chevron indicator
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Icon(
                Icons.keyboard_arrow_down,
                color: Colors.grey[600],
                size: 20,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String text, Color color) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          child: Icon(
            icon,
            color: const Color(0xFFB5B5DB), // Dark teal/blue color
            size: 21,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: ResponsiveFonts.labelMedium(context).copyWith(
            color: const Color(0xFF787878), // Muted grey color
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationItem(IconData icon, String title, String address,
      {required bool isPickup}) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFB4B4DA),
            shape: BoxShape.circle,
            border: Border.all(
              color: const Color(0xFFEBEBF6),
              width: 7,
            ),
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: ResponsiveFonts.bodyMedium(context).copyWith(
                  color: const Color(0xFF5D5D5D),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                address,
                style: ResponsiveFonts.bodySmall(context).copyWith(
                  color: const Color(0xFFA7A7A7),
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection(String pickupLocation, String pickupAddress,
      String dropLocation, String dropAddress) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        children: [
          // Pickup location
          _buildLocationItem(
            Icons.my_location,
            pickupLocation,
            pickupAddress,
            isPickup: true,
          ),
          // Dashed line connector - centered between the two icons
          Container(
            margin: const EdgeInsets.only(top: 8, bottom: 8),
            height: 24,
            child: Row(
              children: [
                const SizedBox(
                    width: 25), // Center align with the icons (50/2 = 25)
                CustomPaint(
                  painter: DashedLinePainter(),
                  size: const Size(1, 30), // 1px wide, 24px tall
                ),
              ],
            ),
          ),
          // Drop location
          _buildLocationItem(
            Icons.location_on,
            dropLocation,
            dropAddress,
            isPickup: false,
          ),
        ],
      ),
    );
  }

  // Widget _buildBottomNavigationBar() {
  //   return BottomNavigationBar(
  //     type: BottomNavigationBarType.fixed,
  //     backgroundColor: Colors.white,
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
  //         label: 'Home',
  //       ),
  //       BottomNavigationBarItem(
  //         icon: Image.asset(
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
  //         label: 'Feed',
  //       ),
  //       BottomNavigationBarItem(
  //         icon: Image.asset(
  //           'assets/images/icons/user.png',
  //           width: 22,
  //           height: 22,
  //           color: Colors.grey[400],
  //         ),
  //         label: 'Profile',
  //       ),
  //     ],
  //     currentIndex: 1, // Orders selected
  //     onTap: (index) {
  //       if (index == 0) {
  //         Navigator.of(context).pushAndRemoveUntil(
  //           MaterialPageRoute(builder: (context) => const HomePage()),
  //           (route) => false,
  //         );
  //       } else if (index == 1) {
  //         // Already on bookings page, do nothing
  //       } else if (index == 3) {
  //         Navigator.of(context).push(
  //           MaterialPageRoute(
  //             builder: (context) => const ProfilePage(),
  //           ),
  //         );
  //       }
  //     },
  //   );
  // }
}

// Custom painter for dashed line
class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey[400]!
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const dashWidth = 4;
    const dashSpace = 4;
    double startY = 0;

    while (startY < size.height) {
      canvas.drawLine(
        Offset(size.width / 2, startY),
        Offset(size.width / 2, startY + dashWidth),
        paint,
      );
      startY += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
