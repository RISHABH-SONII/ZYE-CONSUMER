import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/features/travel/presentation/bloc/travel_bloc.dart';
import 'package:zye/features/travel/presentation/bloc/travel_event.dart';
import 'package:zye/features/travel/presentation/bloc/travel_state.dart';
import '../../../core/helpers/database_helper.dart';
import '../../../core/helpers/responsive_fonts.dart';
import '../../../core/widgets/app_background.dart';
import '../../booking/presentation/cab_booking_screen.dart';
import '../../booking/presentation/auto_booking_screen.dart';
import '../../notifications/presentation/screens/notification_page.dart';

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

  @override
  void initState() {
    super.initState();
    context.read<TravelBloc>().add(LoadUserData());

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

  @override
  void dispose() {
    _cabAnimationController.dispose();
    _autoAnimationController.dispose();
    super.dispose();
  }

  void _navigateToCab(BuildContext context) {
    _cabAnimationController.forward().then((_) {
      _cabAnimationController.reverse().then((_) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CabBookingScreen(),
          ),
        );
      });
    });
  }

  void _navigateToAuto(BuildContext context) {
    _autoAnimationController.forward().then((_) {
      _autoAnimationController.reverse().then((_) {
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
    return Scaffold(
      backgroundColor: Colors.transparent, // Let AppBackground show
      body: BlocConsumer<TravelBloc, TravelState>(
        listener: (context, state) {},
        builder: (context, state) {
          return AppBackground(
            child: SafeArea(
              child: state.status == TravelStatus.loading
                  ? Center(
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
                    )
                  : Column(
                      children: [
                        // Scrollable Content
                        Expanded(
                          child: SingleChildScrollView(
                            physics: const BouncingScrollPhysics(),
                            child: Column(
                              children: [
                                // Header Section - Now part of scrollable content
                                _buildHeader(context, state),
                                // Content
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const SizedBox(height: 20),
                                      _buildSpecialOffersSection(),
                                      const SizedBox(height: 24),
                                      _buildServiceListings(state),
                                      const SizedBox(height: 100),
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
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, TravelState state) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Image.asset(
          'assets/images/icons/upper.png',
          width: double.infinity,
          height: 400,
          fit: BoxFit.cover,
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
                          state.userName.toString(),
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
                      fontSize: 20),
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
                      fontSize: 14),
                ),
              ),
              const SizedBox(height: 32),
              _buildSearchBar(context),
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

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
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
                    hintStyle: ResponsiveFonts.bodySmall(context).copyWith(
                      color: Colors.grey[600],
                      height: 1.0,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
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

  Widget _buildServiceListings(TravelState state) {
    return Column(
      children: [
        _buildServiceCard(
          title: 'Cab',
          subtitle: 'Choose your destination & take a ride',
          rating: 4.8,
          reviews: 1743,
          backgroundColor: const Color.fromARGB(154, 22, 116, 137),
          isHighlighted: state.isCabPressed || state.selectedService == 'Cab',
          // Highlighted when Cab is selected
          onTap: () {
            context.read<TravelBloc>().add(CabPressed());
            context.read<TravelBloc>().add(SelectService('Cab'));
            _navigateToCab(context);
          },
        ),
        const SizedBox(height: 16),
        _buildServiceCard(
          title: 'Auto',
          subtitle: 'Choose your destination and book',
          rating: 4.6,
          reviews: 1287,
          backgroundColor: const Color(0xFFF3F4F6),
          isHighlighted: state.isAutoPressed || state.selectedService == 'Auto',
          // Highlighted when Auto is selected
          onTap: () {
            context.read<TravelBloc>().add(AutoPressed());
            context.read<TravelBloc>().add(SelectService('Auto'));
            _navigateToAuto(context);
          },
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
    required Color backgroundColor,
    required double rating,
    required int reviews,
    required bool isHighlighted,
    required VoidCallback onTap,
  }) {
    final controller =
        title == 'Cab' ? _cabAnimationController : _autoAnimationController;
    final scaleAnimation =
        title == 'Cab' ? _cabScaleAnimation : _autoScaleAnimation;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Transform.scale(
          scale: scaleAnimation.value,
          child: GestureDetector(
              onTapDown: (_) => controller.forward(),
              onTapUp: (_) => controller.reverse(),
              onTapCancel: () => controller.reverse(),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isHighlighted
                  ? backgroundColor.withOpacity(0.8)
                    : const Color(0xFFF3F4F6),
                // Use gray when not highlighted
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: isHighlighted
                        ? backgroundColor.withOpacity(0.4)
                            : Colors.black.withOpacity(0.08),
                    blurRadius: isHighlighted ? 16 : 8,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: _buildServiceCardContent(
                title: title,
                subtitle: subtitle,
                rating: rating,
                reviews: reviews,
                isHighlighted: isHighlighted, // Highlighted when pressed or when isHighlighted is true
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildServiceCardContent({
    required String title,
    required String subtitle,
    required double rating,
    required int reviews,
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
