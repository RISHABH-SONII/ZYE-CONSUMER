// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';
// import 'package:zye/core/constants/app_images.dart';
// import 'dart:async';
// import '../../../../core/helpers/database_helper.dart';
// import '../../../../core/helpers/sync_service.dart';
// import '../../../home/presentation/screens/HomePage.dart';
// import 'onboarding_screen.dart';
//
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   late Animation<double> _scaleAnimation;
//   late Animation<double> _opacityAnimation;
//   final DatabaseHelper _databaseHelper = DatabaseHelper();
//
//   @override
//   void initState() {
//     super.initState();
//
//     print('SplashScreen: initState called');
//     print('SplashScreen: Starting splash screen...');
//
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 1500),
//     );
//
//     _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: Curves.easeOutBack,
//       ),
//     );
//
//     _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(
//         parent: _animationController,
//         curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
//       ),
//     );
//
//     _animationController.forward();
//     print('SplashScreen: Animation started');
//
//     // 🔹 Fire-and-forget background sync
//     SyncService.retryUserSync();
//
//     _checkUserAndNavigate();
//   }
//
//   Future<void> _checkUserAndNavigate() async {
//     try {
//       await Future.delayed(const Duration(seconds: 1000));
//
//       final token = await _databaseHelper.getAuthToken();
//       print("Bearer Token ::: $token");
//       if (!mounted) return;
//
//       if (token != null && token.isNotEmpty) {
//         context.go('/home');
//         // Navigator.pushReplacement(
//         //   context,
//         //   PageRouteBuilder(
//         //     pageBuilder: (context, animation, secondaryAnimation) => const MainNavigation(),
//         //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         //       return FadeTransition(
//         //         opacity: animation,
//         //         child: child,
//         //       );
//         //     },
//         //     transitionDuration: const Duration(milliseconds: 1000),
//         //   ),
//         // );
//       } else {
//         context.go('/onboarding');
//         // Navigator.pushReplacement(
//         //   context,
//         //   PageRouteBuilder(
//         //     pageBuilder: (context, animation, secondaryAnimation) => const OnboardingScreen(),
//         //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         //       return FadeTransition(
//         //         opacity: animation,
//         //         child: child,
//         //       );
//         //     },
//         //     transitionDuration: const Duration(milliseconds: 1000),
//         //   ),
//         // );
//       }
//     } catch (e) {
//       print('SplashScreen: Error during navigation: $e');
//       if (mounted) {
//         context.go('/onboarding');
//         // Navigator.pushReplacement(
//         //   context,
//         //   PageRouteBuilder(
//         //     pageBuilder: (context, animation, secondaryAnimation) => const OnboardingScreen(),
//         //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         //       return FadeTransition(
//         //         opacity: animation,
//         //         child: child,
//         //       );
//         //     },
//         //     transitionDuration: const Duration(milliseconds: 1000),
//         //   ),
//         // );
//       }
//     }
//   }
//
//   @override
//   void dispose() {
//     print('SplashScreen: dispose called');
//     _animationController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     print('SplashScreen: build method called');
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Color.fromARGB(255, 255, 255, 255), // Light purple at top
//               Color(0xFFB1B1DF), // Purple at bottom
//             ],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               ScaleTransition(
//                 scale: _scaleAnimation,
//                 child: FadeTransition(
//                   opacity: _opacityAnimation,
//                   child: Image.asset(
//                     AppImages.splashImage,
//                     width: 120,
//                     height: 120,
//                     fit: BoxFit.contain,
//                     errorBuilder: (context, error, stackTrace) {
//                       print('SplashScreen: Image failed to load: $error');
//                       return Container(
//                         width: 120,
//                         height: 120,
//                         decoration: BoxDecoration(
//                           color: Colors.black,
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                       );
//                     },
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               // Add a loading indicator
//
//               // Add debug text
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_images.dart';
import 'dart:async';
import '../../../../core/helpers/database_helper.dart';
import '../../../../core/helpers/sync_service.dart';
import '../../../home/presentation/screens/HomePage.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();

    print('SplashScreen: initState called');
    print('SplashScreen: Starting splash screen...');

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeIn),
      ),
    );

    _animationController.forward();
    print('SplashScreen: Animation started');

    // 🔹 Fire-and-forget background sync
    SyncService.retryUserSync();

    _checkUserAndNavigate();
  }

  Future<void> _checkUserAndNavigate() async {
    try {
      await Future.delayed(const Duration(seconds: 2));

      final token = await _databaseHelper.getAuthToken();
      print("Bearer Token ::: $token");
      if (!mounted) return;

      if (token != null && token.isNotEmpty) {
        context.go('/home');
        // Navigator.pushReplacement(
        //   context,
        //   PageRouteBuilder(
        //     pageBuilder: (context, animation, secondaryAnimation) => const MainNavigation(),
        //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
        //       return FadeTransition(
        //         opacity: animation,
        //         child: child,
        //       );
        //     },
        //     transitionDuration: const Duration(milliseconds: 1000),
        //   ),
        // );
      } else {
        context.go('/onboarding');
        // Navigator.pushReplacement(
        //   context,
        //   PageRouteBuilder(
        //     pageBuilder: (context, animation, secondaryAnimation) => const OnboardingScreen(),
        //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
        //       return FadeTransition(
        //         opacity: animation,
        //         child: child,
        //       );
        //     },
        //     transitionDuration: const Duration(milliseconds: 1000),
        //   ),
        // );
      }
    } catch (e) {
      print('SplashScreen: Error during navigation: $e');
      if (mounted) {
        context.go('/onboarding');
        // Navigator.pushReplacement(
        //   context,
        //   PageRouteBuilder(
        //     pageBuilder: (context, animation, secondaryAnimation) => const OnboardingScreen(),
        //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
        //       return FadeTransition(
        //         opacity: animation,
        //         child: child,
        //       );
        //     },
        //     transitionDuration: const Duration(milliseconds: 1000),
        //   ),
        // );
      }
    }
  }

  @override
  void dispose() {
    print('SplashScreen: dispose called');
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print('SplashScreen: build method called');
    return Scaffold(
      body: SizedBox(
        height: double.infinity,
        width: double.infinity,
        child: Image.asset(
          AppImages.splashImage,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            print('SplashScreen: Image failed to load: $error');
            return Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(20),
              ),
            );
          },
        ),
      ),
    );
  }
}
