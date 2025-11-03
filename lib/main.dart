import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zye/features/home/presentation/bloc/home_bloc.dart';
import 'package:zye/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:zye/features/notifications/presentation/screens/notification_page.dart';
import 'package:zye/features/onboarding/presentation/bloc/onboarding_event.dart';
import 'package:zye/features/payment/presentation/bloc/payment_bloc.dart';
import 'package:zye/features/payment/presentation/payment_method_screen.dart';
import 'package:zye/features/profile/presentation/profile_page.dart';
import 'package:zye/features/travel/presentation/bloc/travel_bloc.dart';
import 'package:zye/features/travel/presentation/travels_page.dart';
import 'core/helpers/database_helper.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/screens/contact_number_screen.dart';
import 'features/home/presentation/bloc/home_events.dart';
import 'features/onboarding/domain/repositories/language_repository_impl.dart';
import 'features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'features/onboarding/presentation/screens/splash_screen.dart';
import 'features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:zye/core/constants/app_routes.dart';
import 'features/home/presentation/screens/HomePage.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';

void main() {
  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => LocalLanguageRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => OnboardingBloc(
              repository: context.read<LocalLanguageRepository>(),
            )..add(LoadLanguages()),
          ),
          BlocProvider(
            create: (_) => AuthBloc(),
            child: const ContactNumberScreen(),
            // OtpScreen ,
          ),
          BlocProvider(
              create: (_) => NotificationBloc(),
              child: const NotificationPage(),
          ),
          BlocProvider(
            create: (_) => HomeBloc(DatabaseHelper())..add(HomeStarted()),
            child: const HomePage(),
          ),
          BlocProvider(
            create: (_) => TravelBloc(),
            child: const TravelsPage(),
          ),
          BlocProvider(
            create: (_) => ProfileBloc(),
            child: const ProfilePage(),
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'ZYE',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0993AC)),
        useMaterial3: true,
        fontFamily: 'Inter',
        textTheme: GoogleFonts.interTextTheme().copyWith(
          // Override with responsive text styles
          displayLarge:
              GoogleFonts.inter(fontSize: 48, fontWeight: FontWeight.w900),
          displayMedium:
              GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w800),
          displaySmall:
              GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700),
          headlineLarge:
              GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700),
          headlineMedium:
              GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600),
          headlineSmall:
              GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600),
          titleLarge:
              GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
          titleMedium:
              GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
          titleSmall:
              GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
          bodyLarge:
              GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400),
          bodyMedium:
              GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400),
          bodySmall:
              GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400),
          labelLarge:
              GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
          labelMedium:
              GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
          labelSmall:
              GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500),
        ),
      ),
      routerConfig: router,
      // initialRoute: '/',
      // routes: {
      //   '/': (context) => const SplashScreen(),
      //   '/onboarding': (context) => const OnboardingScreen(),
      //   '/dashboard' : (context) => const MainNavigation(),
      //   // '/home': (context) => const HomePage(),
      // },
      debugShowCheckedModeBanner: false,
    );
  }
}
