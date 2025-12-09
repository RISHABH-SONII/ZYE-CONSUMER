import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/services/stream_service.dart';
import 'package:zye/features/home/presentation/bloc/home_bloc.dart';
import 'core/helpers/database_helper.dart';
import 'core/helpers/shared_preference_helper.dart';
import 'core/services/local_notification_service.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/screens/contact_number_screen.dart';
import 'features/booking/presentation/auto_booking_module/bloc/autoBooking_bloc.dart';
import 'features/booking/presentation/auto_booking_module/screen/auto_booking_screen.dart';
import 'features/booking/presentation/cab_booking_module/bloc/cabBooking_bloc.dart';
import 'features/booking/presentation/cab_booking_module/screen/cab_booking_screen.dart';
import 'features/home/presentation/bloc/home_events.dart';
import 'features/notifications/presentation/bloc/notification_bloc.dart';
import 'features/notifications/presentation/screens/notification_page.dart';
import 'features/onboarding/domain/repositories/language_repository_impl.dart';
import 'features/onboarding/presentation/bloc/onboarding_bloc.dart';
import 'package:zye/core/constants/app_routes.dart';
import 'features/home/presentation/screens/HomePage.dart';
import 'features/onboarding/presentation/bloc/onboarding_event.dart';
import 'features/onboarding/presentation/screens/language_selection_screen.dart';
import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/profile/presentation/profile_page.dart';
import 'features/travel/presentation/bloc/travel_bloc.dart';
import 'features/travel/presentation/travels_page.dart';
import 'firebase_options.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocalNotificationService.showNotification(message);
  print("🔥 [Background Message Handler]");
  print("Message ID: ${message.messageId}");
  print("Notification title: ${message.notification?.title}");
  print("Notification body: ${message.notification?.body}");
  print("Data payload: ${message.data}");
  print("Full message: $message");}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

RemoteMessage? initialMessage;

Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  initialMessage = await FirebaseMessaging.instance.getInitialMessage();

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
            child: const LanguageSelectionScreen(),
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
            create: (_) => CabBookingBloc(),
            child: const CabBookingScreen(),
          ),
          BlocProvider(
            create: (_) => AutoBookingBloc(),
            child: const AutoBookingScreen(),

          ),
          BlocProvider(
            create: (_) => ProfileBloc(),
            child: const ProfilePage(),
          ),
        ],
        child: MyApp(initialMessage: initialMessage,),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  final RemoteMessage? initialMessage;
  const MyApp({super.key, this.initialMessage});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  Future<void> initFirebaseMessaging(RemoteMessage? message) async {
    NotificationSettings settings =
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    print('User granted permission: ${settings.authorizationStatus}');

    final fcmToken = await FirebaseMessaging.instance.getToken();
    print("FCM Token: ///$fcmToken///");

    if (fcmToken != null) {
      await SharedPrefHelper.saveFcmToken(fcmToken);
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('💡 [Foreground FCM Message]');
      print('Message ID: ${message.messageId}');
      print('Notification title: ${message.notification?.title}');
      print('Notification body: ${message.notification?.body}');
      print('Notification image: ${message.notification?.android?.imageUrl}');
      print('Data payload: ${message.data}');
      LocalNotificationService.showNotification(message);
      if (message.notification?.title == "Driver Assigned") {
        final data = {
          ...message.data,
          "notificationTitle": "Driver Assigned",
          "rideId": message.data["ride_id"]
        };

        RideRequestProvider.addRide(data);
      }

      if (message.notification?.body == "Trip Verified!!! Ride Started") {
        final data = {
          ...message.data,
          "notificationTitle": "",
          "notificationBody": "Trip Verified!!! Ride Started",
          "rideId": message.data["rideId"]
        };

        RideRequestProvider.addRide(data);
      }

      if (message.notification?.body == "Your Trip has ended!!!") {
        final data = {
          ...message.data,
          "notificationTitle": "",
          "notificationBody": "Your Trip has ended!!!",
          "rideId": message.data["rideId"]
        };

        RideRequestProvider.addRide(data);
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('📬 [Notification Clicked from Background]');
      print('Title: ${message.notification?.title}');
      print('Body: ${message.notification?.body}');
      print('Data payload: ${message.data}');    });
    if(message?.data != null){
      _handleNotificationNavigation(message!.data);
    }
  }

  void _handleNotificationNavigation(Map<String, dynamic> data) {
    final rideId = data['ride_id'];
    final driverId = data['driver_id'];
    final vehicleType = data['vehicle_type'];
    final otp = data['otp'];

    if (rideId != null) {
      debugPrint("➡️ Launching directly to Cab Booking for ride $rideId");

      WidgetsBinding.instance.addPostFrameCallback((_) {
        rootNavigatorKey.currentContext?.go(
          "/home/travels/cabBooking",
          extra: {
            "rideId": rideId,
            "driverId": driverId,
            "vehicleType": vehicleType,
            "otp": otp,
          },
        );
      });
    } else {
      debugPrint("ℹ️ Notification had no ride_id; staying on dashboard.");
    }
  }

  @override
  void initState() {
    super.initState();
    initFirebaseMessaging(widget.initialMessage);

    // Handle initial message from FCM (when app is killed)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.initialMessage != null) {
        _handleNotificationNavigation(widget.initialMessage!.data);
      }

      LocalNotificationService.processPendingNotification();
    });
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
          displayLarge: GoogleFonts.inter(fontSize: 48, fontWeight: FontWeight.w900),
          displayMedium: GoogleFonts.inter(fontSize: 36, fontWeight: FontWeight.w800),
          displaySmall: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w700),
          headlineLarge: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700),
          headlineMedium: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600),
          headlineSmall: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600),
          titleLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600),
          titleMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
          titleSmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
          bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400),
          bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400),
          bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400),
          labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
          labelMedium: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
          labelSmall: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w500),
        ),
      ),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
