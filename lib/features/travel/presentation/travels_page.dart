import 'package:flutter/material.dart';
import '../../../core/helpers/database_helper.dart';
import '../../../core/helpers/responsive_fonts.dart';
import '../../../core/widgets/app_background.dart';
import '../../booking/presentation/cab_booking_screen.dart';
import '../../booking/presentation/auto_booking_screen.dart';
import '../../notifications/presentation/screens/notification_page.dart';
import '../../booking/presentation/bookings_page.dart';
import '../../profile/presentation/profile_page.dart';
import '../../home/presentation/screens/HomePage.dart';

class TravelsPage extends StatefulWidget {
  const TravelsPage({super.key});

  @override
  State<TravelsPage> createState() => _TravelsPageState();
}

class _TravelsPageState extends State<TravelsPage>
    with TickerProviderStateMixin {
  late AnimationController _cabAnimationController;
  late AnimationController _autoAnimationController;
  late Animation<double> _cabScaleAnimation;
  late Animation<double> _autoScaleAnimation;
  bool _isCabPressed = false;
  bool _isAutoPressed = false;
  String _selectedService = 'Cab'; // Track which service is currently selected
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  String? _userName;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();

    _cabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _cabScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _cabAnimationController,
      curve: Curves.easeInOut,
    ));

    _autoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _autoScaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _autoAnimationController,
      curve: Curves.easeInOut,
    ));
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
  void dispose() {
    _cabAnimationController.dispose();
    _autoAnimationController.dispose();
    super.dispose();
  }

  void _onCabPressed() {
    setState(() {
      _isCabPressed = true;
      _isAutoPressed = false;
      _selectedService = 'Cab'; // Set Cab as selected
    });

    // Simplified animation and navigation to prevent freezing
    _cabAnimationController.forward().then((_) {
      _cabAnimationController.reverse().then((_) {
        setState(() {
          _isCabPressed = false;
        });

        // Use a simpler navigation approach
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CabBookingScreen(),
          ),
        );
      });
    });
  }

  void _onAutoPressed() {
    setState(() {
      _isAutoPressed = true;
      _isCabPressed = false;
      _selectedService = 'Auto'; // Set Auto as selected
    });

    // Similar animation and navigation to cab
    _autoAnimationController.forward().then((_) {
      _autoAnimationController.reverse().then((_) {
        setState(() {
          _isAutoPressed = false;
        });

        // Navigate to AutoBookingScreen
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const AutoBookingScreen(),
          ),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: AppBackground(
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading your travel options...',
                    style: ResponsiveFonts.bodySmall(context).copyWith(
                      color: Colors.grey[600],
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
      backgroundColor: Colors.transparent, // Let AppBackground show
      body: AppBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Scrollable Content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      // Header Section - Now part of scrollable content
                      _buildHeader(context),
                      // Content
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20),
                            // Special Offers Section
                            _buildSpecialOffersSection(),
                            const SizedBox(height: 24),
                            // Service Listings
                            _buildServiceListings(),
                            const SizedBox(
                                height: 100), // Bottom padding for navigation
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF167489),
        unselectedItemColor: Colors.grey[400],
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: [
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icons/homeicon.png',
              width: 22,
              height: 22,
              color: Colors.grey[400],
            ),
            activeIcon: Image.asset(
              'assets/images/icons/homeicon.png',
              width: 22,
              height: 22,
              color: const Color(0xFF167489),
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icons/copy.png',
              width: 22,
              height: 22,
              color: Colors.grey[400],
            ),
            activeIcon: Image.asset(
              'assets/images/icons/copy.png',
              width: 22,
              height: 22,
              color: const Color(0xFF167489),
            ),
            label: 'Travel',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icons/text.png',
              width: 28,
              height: 28,
              color: Colors.grey[400],
            ),
            label: 'Feed',
          ),
          BottomNavigationBarItem(
            icon: Image.asset(
              'assets/images/icons/user.png',
              width: 28,
              height: 28,
              color: Colors.grey[400],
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
        currentIndex: 1, // Highlight Travel
        onTap: (index) {
          if (index == 0) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const HomePage()),
              (route) => false,
            );
          } else if (index == 1) {
            // Already on TravelsPage, do nothing
          } else if (index == 2) {
            // Feed - not implemented
          } else if (index == 3) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const ProfilePage()),
            );
          }
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          height: 400,
          child: Image.asset(
            'assets/images/icons/upper.png',
            width: double.infinity,
            height: 400,
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Profile Row
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.amber, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const CircleAvatar(
                      radius: 20,
                      backgroundImage:
                          AssetImage('assets/images/user (3) 1.png'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome to ZYE',
                          style: ResponsiveFonts.bodySmall(context).copyWith(
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                        Text(
                          _getUserDisplayName(),
                          style:
                              ResponsiveFonts.headlineLarge(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.notifications_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const NotificationPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 110),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  'Travels',
                  style: ResponsiveFonts.displaySmall(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Text(
                  'Book Cab, Flights, Train, Hotels and more...',
                  style: ResponsiveFonts.bodyLarge(context).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                    fontSize: 14
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.845,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECECFF),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 20, top: 0),
                          child: TextField(
                            style: ResponsiveFonts.bodySmall(context).copyWith(
                              height: 1.0,
                              color: const Color(0xFF2D2D2D),
                            ),
                            decoration: InputDecoration(
                              hintText: "Search here",
                              hintStyle:
                                  ResponsiveFonts.bodySmall(context).copyWith(
                                color: Colors.grey[600],
                                height: 1.0,
                              ),
                              border: InputBorder.none,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 15),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.103,
                        height: 40,
                        margin: const EdgeInsets.only(right: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCECEE9),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Center(
                          child: Image.asset(
                            'assets/images/icons/search_icon.png',
                            width: 27,
                            height: 27,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        // Navigation row overlayed near the bottom of the banner
        Positioned(
          left: 0,
          right: 0,
          bottom: -10,
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildNavButton('Best Deals', true),
                  _buildNavButton('Offers', false),
                  _buildNavButton('Support', false),
                  _buildNavButton('Rewards', false),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNavButton(String text, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFECECFF) : Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        border: isSelected
            ? null
            : Border.all(
                color: Colors.grey.shade400,
                width: 1.5,
              ),
      ),
      child: Text(
        text,
        style: ResponsiveFonts.bodySmall(context).copyWith(
          color: isSelected ? const Color(0xFF056460) : Colors.grey[800],
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSpecialOffersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Special Offers',
              style: ResponsiveFonts.headlineLarge(context).copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            Text(
              'All Services',
              style: ResponsiveFonts.titleLarge(context).copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFF6B46C1),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6B46C1), Color(0xFF8B5CF6)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6B46C1).withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/images/icons/special.png',
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Special Offers",
                      style: ResponsiveFonts.titleLarge(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '50%',
                      style: ResponsiveFonts.displaySmall(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Book any car and get upto 50% off on your 1st ride.',
                      style: ResponsiveFonts.bodyMedium(context).copyWith(
                        color: Colors.white.withOpacity(0.9),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServiceListings() {
    return Column(
      children: [
        _buildServiceCard(
          title: 'Cab',
          subtitle: 'Choose your destination & take a ride',
          rating: 4.8,
          reviews: 1743,
          backgroundColor: const Color.fromARGB(154, 22, 116, 137),
          isHighlighted: _selectedService == 'Cab', // Highlighted when Cab is selected
        ),
        const SizedBox(height: 16),
        _buildServiceCard(
          title: 'Auto',
          subtitle: 'Choose your destination and book',
          rating: 4.6,
          reviews: 1287,
          backgroundColor: const Color(0xFFF3F4F6),
          isHighlighted: _selectedService == 'Auto', // Highlighted when Auto is selected
        ),
        // const SizedBox(height: 16),
        // _buildServiceCard(
        //   title: 'Bike',
        //   subtitle: 'Quick rides for short distances',
        //   rating: 4.9,
        //   reviews: 3284,
        //   backgroundColor: Colors.white,
        //   isHighlighted: false,
        // ),
      ],
    );
  }

  Widget _buildServiceCard({
    required String title,
    required String subtitle,
    required double rating,
    required int reviews,
    required Color backgroundColor,
    required bool isHighlighted,
  }) {
    // Special handling for Cab card
    if (title == 'Cab') {
      return AnimatedBuilder(
        animation: _cabScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _cabScaleAnimation.value,
            child: GestureDetector(
              onTapDown: (_) => _onCabPressed(),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _isCabPressed
                      ? backgroundColor.withOpacity(0.8)
                      : (isHighlighted 
                          ? backgroundColor // Use teal when highlighted
                          : const Color(0xFFF3F4F6)), // Use gray when not highlighted
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _isCabPressed
                          ? backgroundColor.withOpacity(0.4)
                          : (isHighlighted
                              ? backgroundColor.withOpacity(0.3)
                              : Colors.black.withOpacity(0.08)),
                      blurRadius: _isCabPressed ? 16 : (isHighlighted ? 12 : 8),
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: _buildServiceCardContent(
                  title: title,
                  subtitle: subtitle,
                  rating: rating,
                  reviews: reviews,
                  backgroundColor: backgroundColor,
                  isHighlighted: _isCabPressed || isHighlighted, // Highlighted when pressed or when isHighlighted is true
                ),
              ),
            ),
          );
        },
      );
    }

    // Special handling for Auto card
    if (title == 'Auto') {
      return AnimatedBuilder(
        animation: _autoScaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _autoScaleAnimation.value,
            child: GestureDetector(
              onTapDown: (_) => _onAutoPressed(),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _isAutoPressed
                      ? const Color.fromARGB(154, 22, 116, 137) // Same teal as cab when pressed
                      : (isHighlighted 
                          ? const Color.fromARGB(154, 22, 116, 137) // Same teal as cab when highlighted
                          : backgroundColor),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: _isAutoPressed
                          ? const Color.fromARGB(154, 22, 116, 137).withOpacity(0.4)
                          : (isHighlighted
                              ? const Color.fromARGB(154, 22, 116, 137).withOpacity(0.3)
                              : Colors.black.withOpacity(0.08)),
                      blurRadius: _isAutoPressed ? 16 : (isHighlighted ? 12 : 8),
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: _buildServiceCardContent(
                  title: title,
                  subtitle: subtitle,
                  rating: rating,
                  reviews: reviews,
                  backgroundColor: backgroundColor,
                  isHighlighted: _isAutoPressed || isHighlighted, // Highlighted when pressed or when isHighlighted is true
                ),
              ),
            ),
          );
        },
      );
    }

    // Regular cards (Bike)
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: isHighlighted
                ? backgroundColor.withOpacity(0.3)
                : Colors.black.withOpacity(0.08),
            blurRadius: isHighlighted ? 12 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: _buildServiceCardContent(
        title: title,
        subtitle: subtitle,
        rating: rating,
        reviews: reviews,
        backgroundColor: backgroundColor,
        isHighlighted: isHighlighted,
      ),
    );
  }

  Widget _buildServiceCardContent({
    required String title,
    required String subtitle,
    required double rating,
    required int reviews,
    required Color backgroundColor,
    required bool isHighlighted,
  }) {
    return Stack(
      children: [
        Row(
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: isHighlighted
                    ? Colors.white.withOpacity(0.2)
                    : Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Image.asset(
                title == 'Cab'
                    ? 'assets/images/icons/cab.png'
                    : title == 'Auto'
                        ? 'assets/images/icons/auto.png'
                        : 'assets/images/icons/cab.png', // fallback for Bike
                width: 50,
                height: 50,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: ResponsiveFonts.titleLarge(context).copyWith(
                          color: isHighlighted ? Colors.white : Colors.black87,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${reviews.toString().replaceAllMapped(RegExp(r"(\d{1,3})(?=(\d{3})+(?!\d))"), (Match m) => "${m[1]},")} reviews)',
                        style: ResponsiveFonts.bodyMedium(context).copyWith(
                          color: isHighlighted
                              ? Colors.white.withOpacity(0.8)
                              : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: ResponsiveFonts.headlineLarge(context).copyWith(
                      color: isHighlighted ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: ResponsiveFonts.bodyMedium(context).copyWith(
                      color: isHighlighted
                          ? Colors.white.withOpacity(0.8)
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Positioned(
          top: 0,
          right: 0,
          child: Icon(
            Icons.bookmark_rounded,
            color: Color(0xFF167489),
            size: 25,
          ),
        ),
      ],
    );
  }
}