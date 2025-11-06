import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/helpers/shared_preference_helper.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_bloc.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/screen/cab_booking_screen.dart';
import 'package:zye/features/home/presentation/bloc/home_bloc.dart';
import 'core/helpers/database_helper.dart';
import 'core/services/local_notification_service.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/screens/contact_number_screen.dart';
import 'features/home/presentation/bloc/home_events.dart';
import 'features/notifications/presentation/bloc/notification_bloc.dart';
import 'features/notifications/presentation/screens/notification_page.dart';
import 'features/onboarding/domain/repositories/language_repository_impl.dart';
import 'features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:zye/core/constants/app_routes.dart';
import 'features/home/presentation/screens/HomePage.dart';
import 'features/onboarding/presentation/bloc/onboarding_event.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/profile/presentation/profile_page.dart';
import 'features/travel/presentation/bloc/travel_bloc.dart';
import 'features/travel/presentation/travels_page.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocalNotificationService.showNotification(message);
  print("Handling a background message: ${message.messageId}");
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await LocalNotificationService.initialize();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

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
          // BlocProvider(
          //   create: (_) => CabBookingBloc(),
          //   child: const CabBookingScreen(),
          // ),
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

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Future<void> initFirebaseMessaging() async {
    NotificationSettings settings =
        await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print('User granted permission: ${settings.authorizationStatus}');

    final fcmToken = await FirebaseMessaging.instance.getToken();
    print("FCM Token: $fcmToken");

    if (fcmToken != null) {
      await SharedPrefHelper.saveFcmToken(fcmToken);
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Foreground message: ${message.notification?.title}');
      LocalNotificationService.showNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('Notification clicked while in background');
    });
  }

  @override
  void initState() {
    super.initState();
    initFirebaseMessaging();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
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
      debugShowCheckedModeBanner: false,
    );
  }
}
