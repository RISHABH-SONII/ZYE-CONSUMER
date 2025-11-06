import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_strings.dart';

class Dashboard extends StatefulWidget {
  final Widget child;

  const Dashboard({super.key, required this.child});

  static const tabs = ['/home', '/bookings', '/feed', '/profile'];

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  DateTime? lastPressed;

  int _locationToTabIndex(String location) {
    final index = Dashboard.tabs.indexWhere((t) => location.startsWith(t));
    return index < 0 ? 0 : index;
  }

  Future<bool> _onWillPop(BuildContext context, int currentIndex) async {
    if (currentIndex != 0) {
      context.go(Dashboard.tabs[0]);
      return false;
    }

    final now = DateTime.now();
    if (lastPressed == null ||
        now.difference(lastPressed!) > const Duration(seconds: 2)) {
      lastPressed = now;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Press back again to exit')),
      );
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    final int currentIndex = _locationToTabIndex(location);

    return WillPopScope(
      onWillPop: () => _onWillPop(context, currentIndex),
      child: Scaffold(
        body: widget.child,
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: (index) {
            if (index != currentIndex) {
              context.go(Dashboard.tabs[index]);
            }
          },
          selectedItemColor: const Color(0xFF167489),
          unselectedItemColor: Colors.grey[400],
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: AppStrings.home),
            BottomNavigationBarItem(icon: Icon(Icons.copy), label: AppStrings.orders),
            BottomNavigationBarItem(icon: Icon(Icons.notes), label: AppStrings.feed),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: AppStrings.profile),
          ],
        ),
      ),
    );
  }
}
