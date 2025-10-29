import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/features/booking/presentation/bookings_page.dart';
import 'package:zye/features/home/presentation/screens/HomePage.dart';
import 'package:zye/features/main_navigation/bloc/navigation_bloc.dart';
import 'package:zye/features/main_navigation/bloc/navigation_event.dart';
import 'package:zye/features/main_navigation/bloc/navigation_state.dart';
import 'package:zye/features/profile/presentation/profile_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  final List<Widget> _pages = const [
    HomePage(),
    BookingsPage(),
    Center(child: Text('Feed coming soon')),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NavigationBloc(),
      child: BlocBuilder<NavigationBloc, NavigationState>(
        builder: (context, state) {
          return Scaffold(
            body: IndexedStack(
              index: state.currentIndex,
              children: _pages,
            ),
            bottomNavigationBar: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x11000000),
                    blurRadius: 12,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: BottomNavigationBar(
                type: BottomNavigationBarType.fixed,
                backgroundColor: Colors.white,
                selectedItemColor: const Color(0xFF167489),
                unselectedItemColor: Colors.grey[400],
                showSelectedLabels: false,
                showUnselectedLabels: false,
                currentIndex: state.currentIndex,
                onTap: (index) {
                  context
                      .read<NavigationBloc>()
                      .add(NavigationTabChanged(index));
                },
                items: [
                  _buildNavItem('assets/images/icons/homeicon.png', 'Home',
                      state.currentIndex == 0),
                  _buildNavItem('assets/images/icons/copy.png', 'Orders',
                      state.currentIndex == 1),
                  _buildNavItem('assets/images/icons/text.png', 'Feed',
                      state.currentIndex == 2),
                  _buildNavItem('assets/images/icons/user.png', 'Profile',
                      state.currentIndex == 3),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
      String asset, String label, bool isActive) {
    return BottomNavigationBarItem(
      icon: Image.asset(
        asset,
        width: 22,
        height: 22,
        color: isActive ? const Color(0xFF167489) : Colors.grey[400],
      ),
      label: label,
    );
  }
}
