import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/features/auth/presentation/screens/Otpscreen.dart';
import 'package:zye/features/auth/presentation/screens/contact_details_screen.dart';
import 'package:zye/features/auth/presentation/screens/contact_number_screen.dart';
import 'package:zye/features/booking/presentation/auto_booking_module/screen/auto_booking_screen.dart';
import 'package:zye/features/dashboard/dashboard.dart';
import 'package:zye/features/home/presentation/screens/HomePage.dart';
import 'package:zye/features/onboarding/presentation/screens/language_selection_screen.dart';
import 'package:zye/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:zye/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:zye/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:zye/features/payment/presentation/payment_method_screen.dart';
import 'package:zye/features/profile/presentation/saved_addresses_screen.dart';
import 'package:zye/features/travel/presentation/travels_page.dart';
import 'package:zye/features/notifications/presentation/screens/notification_page.dart';
import 'package:zye/features/booking/presentation/bookings_page.dart';
import 'package:zye/features/profile/presentation/profile_page.dart';

import '../../features/booking/presentation/cab_booking_module/screen/cab_booking_screen.dart';
import '../../main.dart';

final GoRouter router = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: SplashScreen()),
    ),
    GoRoute(
      path: '/onboarding',
      pageBuilder: (context, state) =>
          const NoTransitionPage(child: OnboardingScreen()),
      routes: [
        GoRoute(
          path: '/language',
          pageBuilder: (context, state) => CustomTransitionPage<void>(
            transitionDuration: const Duration(milliseconds: 500),
            child: const LanguageSelectionScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
        GoRoute(
          path: '/contact-number',
          pageBuilder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            return CustomTransitionPage(
                child: ContactNumberScreen(
                  selectedLanguage: data["selectedLanguage"],
                ),
                transitionsBuilder: _slideFromRight);
          },
        ),
        GoRoute(
          path: '/otp',
          pageBuilder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            return CustomTransitionPage(
                child: OtpScreen(
                  phoneNumber: data['phoneNumber'],
                  selectedLanguage: data['selectedLanguage'],
                  isNewUser: data['isNewUser'],
                ),
                transitionsBuilder: _slideFromRight);
          },
        ),
        GoRoute(
          path: '/contact-details',
          pageBuilder: (context, state) {
            final data = state.extra as Map<String, dynamic>?;
            return CustomTransitionPage(
              child: ContactDetailsScreen(
                phoneNumber: data?['phoneNumber'],
                selectedLanguage: data?['selectedLanguage'],
              ),
              transitionsBuilder: _slideFromRight,
            );
          },
        ),
      ],
    ),
    ShellRoute(
      builder: (context, state, child) {
        return Dashboard(child: child);
      },
      routes: [
        /// HOME TAB
        GoRoute(
          path: '/home',
          pageBuilder: (context, state) => CustomTransitionPage<void>(
            transitionDuration: const Duration(milliseconds: 1000),
            child: const HomePage(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(
                opacity: animation,
                child: child,
              );
            },
          ),
          routes: [
            GoRoute(
                path: '/travels',
                pageBuilder: (context, state) =>
                    const CustomTransitionPage<void>(
                      child: TravelsPage(),
                      transitionsBuilder: _slideFromRight,
                    ),
                routes: [
                  GoRoute(
                    path: "/cabBooking",
                    pageBuilder: (context, state) {
                      final extra = state.extra as Map<String, dynamic>?;
                      return NoTransitionPage(
                          child: CabBookingScreen(
                        rideId: extra?['rideId'],
                        driverId: extra?['driverId'],
                        vehicleType: extra?['vehicleType'],
                        otp: extra?['otp'],
                        pickupLocation: extra?['pickupLocation'],
                        pickupAddress: extra?['pickupAddress'],
                        dropLocation: extra?['dropLocation'],
                        dropAddress: extra?['dropAddress'],
                      ));
                    },
                    routes: [
                      GoRoute(
                        path: "/payment",
                        pageBuilder: (context, state) {
                          final data = state.extra as Map<String, dynamic>?;
                          return NoTransitionPage(
                            child: BlocProvider(
                              create: (_) => PaymentBloc(),
                              child: PaymentMethodScreen(
                                bookingData: data!["bookingData"],
                              ),
                            ),
                          );
                        },
                      )
                    ],
                  ),
                  GoRoute(
                    path: "/autoBooking",
                    pageBuilder: (context, state) {
                      final extra = state.extra as Map<String, dynamic>?;
                      return NoTransitionPage(
                          child: AutoBookingScreen(
                            rideId: extra?['rideId'],
                            driverId: extra?['driverId'],
                            vehicleType: extra?['vehicleType'],
                            otp: extra?['otp'],
                            pickupLocation: extra?['pickupLocation'],
                            pickupAddress: extra?['pickupAddress'],
                            dropLocation: extra?['dropLocation'],
                            dropAddress: extra?['dropAddress'],
                          ));
                    },
                    routes: [
                      GoRoute(
                        path: "/payment",
                        pageBuilder: (context, state) {
                          final data = state.extra as Map<String, dynamic>?;
                          return NoTransitionPage(
                            child: BlocProvider(
                              create: (_) => PaymentBloc(),
                              child: PaymentMethodScreen(
                                bookingData: data!["bookingData"],
                              ),
                            ),
                          );
                        },
                      )
                    ],
                  ),
                  // GoRoute(
                  //   path: "/autoBooking",
                  //   pageBuilder: (context, state) =>
                  //       const NoTransitionPage(child: AutoBookingScreen()),
                  //   routes: [
                  //     GoRoute(
                  //       path: "/payment",
                  //       pageBuilder: (context, state) {
                  //         final data = state.extra as Map<String, dynamic>?;
                  //         return NoTransitionPage(
                  //           child: BlocProvider(
                  //             create: (_) => PaymentBloc(),
                  //             child: PaymentMethodScreen(
                  //               bookingData: data!["bookingData"],
                  //             ),
                  //           ),
                  //         );
                  //       },
                  //     )
                  //   ],
                  // )
                ]),
            GoRoute(
              path: '/notifications',
              pageBuilder: (context, state) => const CustomTransitionPage<void>(
                child: NotificationPage(),
                transitionsBuilder: _slideFromRight,
              ),
            ),
          ],
        ),

        /// BOOKINGS TAB
        GoRoute(
          path: '/bookings',
          pageBuilder: (context, state) =>
              const NoTransitionPage(child: BookingsPage()),
        ),

        /// FEED TAB
        GoRoute(
          path: '/feed',
          pageBuilder: (context, state) => const NoTransitionPage(
              child: Center(
            child: Text('Feed coming soon'),
          )),
        ),

        /// PROFILE TAB
        GoRoute(
            path: '/profile',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: ProfilePage()),
            routes: [
              GoRoute(
                  path: '/savedAddressesScreen',
                  pageBuilder: (context, state) =>
                      const CustomTransitionPage<void>(
                        child: SavedAddressesScreen(),
                        transitionsBuilder: _slideFromRight,
                      ),
                  routes: [
                    GoRoute(
                      path: "/addAddressScreen",
                      pageBuilder: (context, state) => const NoTransitionPage(
                        child: AddAddressScreen(),
                      ),
                    )
                  ])
            ]),
      ],
    ),
  ],
);

Widget _slideFromRight(BuildContext context, Animation<double> animation,
    Animation<double> secondaryAnimation, Widget child) {
  return SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
    child: child,
  );
}
