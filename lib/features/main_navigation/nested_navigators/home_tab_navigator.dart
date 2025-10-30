import 'package:flutter/material.dart';
import 'package:zye/features/home/presentation/screens/HomePage.dart';
import 'package:zye/features/notifications/presentation/screens/notification_page.dart';
import 'package:zye/features/travel/presentation/travels_page.dart';

class HomeTabNavigator extends StatefulWidget {
  final GlobalKey<NavigatorState>? navigatorKey;
  const HomeTabNavigator({Key? key, this.navigatorKey}) : super(key: key);

  @override
  State<HomeTabNavigator> createState() => HomeTabNavigatorState();
}

class HomeTabNavigatorState extends State<HomeTabNavigator> {
  // final GlobalKey<NavigatorState> _homeNavigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: widget.navigatorKey,
      onGenerateRoute: (settings) {
        Widget page = const HomePage();

        if (settings.name == '/travels') {
          page = const TravelsPage(); // imported from your travel feature
        }

        if (settings.name == '/notifications') {
          page = const NotificationPage(); // imported from your travel feature
        }

        return MaterialPageRoute(
          builder: (_) => page,
          settings: settings,
        );
      },
    );
  }
}
