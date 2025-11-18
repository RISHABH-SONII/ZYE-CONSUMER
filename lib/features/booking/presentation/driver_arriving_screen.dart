import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';

import '../../../core/core_data/booking_data.dart';
import '../../../core/helpers/responsive_fonts.dart';
import '../../../core/widgets/arrival_circle_widget.dart';
import '../../../core/widgets/rate_driver_dialog.dart';

class DriverArrivingScreen extends StatefulWidget {
  final BookingData bookingData;

  const DriverArrivingScreen({super.key, required this.bookingData});

  @override
  State<DriverArrivingScreen> createState() => _DriverArrivingScreenState();
}

class _DriverArrivingScreenState extends State<DriverArrivingScreen> {
  bool _showRatingSheet = false;

  // Driver's phone number and emergency number from booking data
  late final String driverPhoneNumber;
  final String emergencyNumber = '112'; // 112 is universal emergency number, or use local emergency number

  // Google Maps related variables
  GoogleMapController? _mapController;
  LatLng _currentPosition = const LatLng(12.9716, 77.5946); // Default to Bangalore
  LatLng _driverPosition = const LatLng(12.9750, 77.5980); // Driver's position
  LatLng _destinationPosition = const LatLng(12.9800, 77.6000); // Destination
  Set<Marker> _markers = {};
  bool _locationPermissionGranted = false;

  @override
  void initState() {
    super.initState();
    driverPhoneNumber = widget.bookingData.driverPhoneNumber;
    _getCurrentLocation();
    _setupMarkers();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return;
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _locationPermissionGranted = true;
      });
      _setupMarkers();
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  void _setupMarkers() {
    setState(() {
      _markers = {
        // Current location marker
        Marker(
          markerId: const MarkerId('current_location'),
          position: _currentPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: const InfoWindow(title: 'Pickup Location'),
        ),
        // Driver location marker
        Marker(
          markerId: const MarkerId('driver_location'),
          position: _driverPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'Driver Location'),
        ),
        // Destination marker
        Marker(
          markerId: const MarkerId('destination'),
          position: _destinationPosition,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: const InfoWindow(title: 'Destination'),
        ),
      };
    });
  }

  void _animateToShowAllMarkers() async {
    if (_mapController != null && _markers.isNotEmpty) {
      // Calculate bounds to include all markers
      double minLat = _markers.map((m) => m.position.latitude).reduce((a, b) => a < b ? a : b);
      double maxLat = _markers.map((m) => m.position.latitude).reduce((a, b) => a > b ? a : b);
      double minLng = _markers.map((m) => m.position.longitude).reduce((a, b) => a < b ? a : b);
      double maxLng = _markers.map((m) => m.position.longitude).reduce((a, b) => a > b ? a : b);

      LatLngBounds bounds = LatLngBounds(
        southwest: LatLng(minLat, minLng),
        northeast: LatLng(maxLat, maxLng),
      );

      await _mapController!.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 100.0),
      );
    }
  }

  void _makeCall() async {
    // For now, show the phone number dialog as the primary method
    // since url_launcher package is not available
    _showPhoneNumberDialog();
  }

  void _makeEmergencyCall() async {
    // Show confirmation dialog first for emergency calls
    _showEmergencyConfirmationDialog();
  }

  void _showEmergencyConfirmationDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(
                Icons.warning,
                color: Colors.red,
                size: 28,
              ),
              SizedBox(width: 8),
              Text(
                AppStrings.emergencySOS,
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                AppStrings.sureToCallEmergency,
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.phone,
                      color: Colors.red,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      emergencyNumber,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                context.pop();
              },
              child: const Text(AppStrings.cancel),
            ),
            ElevatedButton(
              onPressed: () {
                context.pop();
                _showEmergencyDialog();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text(
                AppStrings.callEmergency,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showEmergencyDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(
                Icons.emergency,
                color: Colors.red,
                size: 28,
              ),
              SizedBox(width: 8),
              Text(
                AppStrings.emergencyServices,
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                AppStrings.emergencyContact,
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.local_hospital,
                      color: Colors.red,
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      AppStrings.emergencyContact,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Driver: ${widget.bookingData.driverName}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      'Vehicle: ${widget.bookingData.vehicleNumber}',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        // Copy emergency number to clipboard
                        Clipboard.setData(ClipboardData(text: emergencyNumber));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(AppStrings.emergencyNumberCopiedToClipBoard),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.phone,
                              color: Colors.white,
                              size: 24,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              emergencyNumber,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      AppStrings.tapNumberToCopyAndCallManually,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                AppStrings.usePhonesDialerToCallThisNumber,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                context.pop();
              },
              child: const Text(AppStrings.close),
            ),
          ],
        );
      },
    );
  }

  void _showPhoneNumberDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(
                Icons.phone,
                color: Color(0xFF167489),
                size: 28,
              ),
              SizedBox(width: 8),
              Text(
                AppStrings.callDriver,
                style: TextStyle(
                  color: Color(0xFF167489),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                AppStrings.tapTheNumberToCallYourDriver,
                style: TextStyle(fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF167489).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF167489).withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.person,
                      color: Color(0xFF167489),
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.bookingData.driverName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF167489),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        // Copy number to clipboard
                        Clipboard.setData(ClipboardData(text: driverPhoneNumber));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(AppStrings.phoneNumberCopiedToClipBoard),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF167489),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.phone,
                              color: Colors.white,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              driverPhoneNumber,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      AppStrings.tapNumberToCopy,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                context.pop();
              },
              child: const Text(AppStrings.close),
            ),
          ],
        );
      },
    );
  }

  void _showArrivalDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 24),
              const SizedBox(
                width: 180,
                height: 180,
                child: ArrivalCircleWidget(),
              ),
              const SizedBox(height: 40),
              Text(
                AppStrings.youHaveArrivedAtYourDestination,
                textAlign: TextAlign.center,
                style: ResponsiveFonts.headlineLarge(context).copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF167489),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.seeYouOnTheNextTrip,
                textAlign: TextAlign.center,
                style: ResponsiveFonts.titleLarge(context).copyWith(
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF167489),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () {
                    context.pop();
                    WidgetsBinding.instance.addPostFrameCallback((_) async {
                      setState(() => _showRatingSheet = true);
                      await RateDriverDialog.show(context);
                      setState(() => _showRatingSheet = false);
                    });
                  },
                  child: Text(
                    AppStrings.ok,
                    style: ResponsiveFonts.titleLarge(context).copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: GestureDetector(
            onDoubleTap: _showArrivalDialog,
            child: SizedBox(
              height: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
              child: Stack(
                children: [
                  // Google Maps background
                  Positioned.fill(
                    child: GoogleMap(
                      onMapCreated: (GoogleMapController controller) {
                        _mapController = controller;
                        _animateToShowAllMarkers();
                      },
                      initialCameraPosition: CameraPosition(
                        target: _currentPosition,
                        zoom: 15.0,
                      ),
                      markers: _markers,
                      myLocationEnabled: _locationPermissionGranted,
                      myLocationButtonEnabled: false,
                      mapType: MapType.normal,
                      onTap: (LatLng position) {
                        // Handle map tap if needed
                      },
                    ),
                  ),
                  // Gradient overlay for better text visibility
                  Positioned.fill(
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.center,
                          colors: [
                            Color.fromARGB(166, 22, 116, 137),
                            Color.fromARGB(0, 255, 255, 255),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Creative back arrow at top left
                  Positioned(
                    top: 40,
                    left: 20,
                    child: GestureDetector(
                      onTap: () {
                        context.pop();
                      },
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Color.fromARGB(0, 22, 116, 137),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Color.fromARGB(0, 0, 0, 0),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Image.asset(
                          AppImages.arrowCircleLeft,
                          width: 35,
                          height: 35,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  // UI content (hide when rating sheet is open)
                  AnimatedOpacity(
                    opacity: _showRatingSheet ? 0.0 : 1.0,
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    child: IgnorePointer(
                      ignoring: _showRatingSheet,
                      child: Column(
                        children: [
                          const SizedBox(height: 100),
                          // Pickup and dropoff card
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 12,
                                    offset: Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  ListTile(
                                    leading: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFB6F5C9),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.my_location,
                                          color: Colors.black),
                                    ),
                                    title: Text(
                                      widget.bookingData.pickupLocation,
                                      style: ResponsiveFonts.titleLarge(context)
                                          .copyWith(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 10,
                                        color: const Color(0xFF909295),
                                      ),
                                    ),
                                  ),
                                  const Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFFE0E0E0)),
                                  ListTile(
                                    leading: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFE3E3),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.location_on,
                                          color: Colors.red),
                                    ),
                                    title: Text(
                                      widget.bookingData.dropoffLocation,
                                      style: ResponsiveFonts.titleLarge(context)
                                          .copyWith(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 10,
                                        color: const Color(0xFF909295),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          // Driver info card
                          Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(top: 32),
                                padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Color.fromARGB(255, 235, 235, 251),
                                      Color.fromARGB(255, 235, 235, 251),
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 16,
                                      offset: Offset(0, -4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Title row
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 12.0),
                                      child: RichText(
                                        text: TextSpan(
                                          style: const TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 18,
                                            fontWeight: FontWeight.w400,
                                            height: 1.0,
                                            letterSpacing: 1.0,
                                            color: Colors.black,
                                          ),
                                          children: [
                                            const TextSpan(
                                                text: AppStrings.driverArrivingIn),
                                            TextSpan(
                                              text: '${widget.bookingData.estimatedArrivalMinutes} mins',
                                              style: const TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                                height: 1.0,
                                                letterSpacing: 1.0,
                                                color: const Color(0xFF167489),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: Image.asset(
                                            widget.bookingData.driverImagePath ?? AppImages.cabDriver,
                                            width: 76,
                                            height: 76,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        const SizedBox(width: 18),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                widget.bookingData.driverName,
                                                style: ResponsiveFonts.primaryText(
                                                  context,
                                                  ResponsiveFonts.headlineSmall(
                                                      context),
                                                ).copyWith(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                    color: const Color(0xFF0A94AC),
                                                    letterSpacing: 0.88
                                                ),
                                              ),
                                              Text(
                                                widget.bookingData.vehicleNumber,
                                                style: ResponsiveFonts.primaryText(
                                                  context,
                                                  ResponsiveFonts.headlineSmall(
                                                      context),
                                                ).copyWith(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                    color: const Color(0xFF095867),
                                                    letterSpacing: 0.88
                                                ),
                                              ),
                                              Text(
                                                widget.bookingData.vehicleModel,
                                                style: ResponsiveFonts.bodyMedium(
                                                    context)
                                                    .copyWith(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w300,
                                                    color: const Color(0xFF095867),
                                                    letterSpacing: 0.88
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Row(
                                          children: [
                                            Material(
                                              color: const Color(0xFFF5F5F5),
                                              borderRadius: BorderRadius.circular(10),
                                              child: InkWell(
                                                borderRadius:
                                                BorderRadius.circular(10),
                                                onTap: _makeCall,
                                                child: const Padding(
                                                  padding: EdgeInsets.all(10),
                                                  child: Icon(Icons.phone,
                                                      color: Color(0xFF167489),
                                                      size: 26),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Material(
                                              color: const Color(0xFFF5F5F5),
                                              borderRadius: BorderRadius.circular(10),
                                              child: InkWell(
                                                borderRadius:
                                                BorderRadius.circular(10),
                                                onTap: () {
                                                  // TODO: Implement message action
                                                },
                                                child: Padding(
                                                  padding: const EdgeInsets.all(10),
                                                  child: Image.asset(
                                                    AppImages.chat,
                                                    width: 26,
                                                    height: 26,
                                                    fit: BoxFit.contain,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 18),
                                    Container(
                                      decoration: const BoxDecoration(
                                        border: Border(
                                          top: BorderSide(
                                              color:
                                              Color.fromARGB(255, 165, 165, 165),
                                              width: 1),
                                          bottom: BorderSide(
                                              color:
                                              Color.fromARGB(255, 165, 165, 165),
                                              width: 1),
                                        ),
                                      ),
                                      padding:
                                      const EdgeInsets.symmetric(vertical: 12),
                                      child: Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              children: [
                                                const Text(AppStrings.rides,
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w400,
                                                        letterSpacing: 1,
                                                        color: const Color(0xff676767))),
                                                const SizedBox(height: 4),
                                                Text('${widget.bookingData.ridesCompleted}',
                                                    style: const TextStyle(
                                                        fontSize: 20,
                                                        fontWeight: FontWeight.w400,
                                                        color: Color(0xFF167489))),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            height: 36,
                                            width: 1,
                                            color: const Color.fromARGB(
                                                255, 165, 165, 165),
                                          ),
                                          Flexible(
                                            flex: 1,
                                            child: Column(

                                              children: [
                                                const Text(AppStrings.ratingPrefix,
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w400,
                                                        letterSpacing: 1,
                                                        color: const Color(0xff676767))),
                                                const SizedBox(height: 4),
                                                Row(
                                                  mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                                  children: [
                                                    const Icon(Icons.star,
                                                        color: Colors.amber,
                                                        size: 16),
                                                    const SizedBox(width: 2),
                                                    Text('${widget.bookingData.driverRating}',
                                                        style: const TextStyle(
                                                            fontSize: 18,
                                                            fontWeight: FontWeight.w400,
                                                            color: Color(0xFF167489))),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            height: 36,
                                            width: 1,
                                            color: const Color.fromARGB(
                                                255, 165, 165, 165),
                                          ),
                                          Expanded(
                                            child: Column(
                                              children: [
                                                const Text(AppStrings.totalCost,
                                                    style: TextStyle(
                                                        fontSize: 12,
                                                        fontWeight: FontWeight.w400,
                                                        letterSpacing: 1,
                                                        color: const Color(0xff676767))),
                                                const SizedBox(height: 4),
                                                Text('₹${widget.bookingData.totalCost.toStringAsFixed(2)}',
                                                    style: const TextStyle(
                                                        fontSize: 20,
                                                        fontWeight: FontWeight.w400,
                                                        color: Color(0xFF167489))),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // SOS button
                              Positioned(
                                top: 0,
                                right: 32,
                                child: GestureDetector(
                                  onTap: _makeEmergencyCall,
                                  child: Image.asset(
                                    AppImages.sosBtn,
                                    width: 72,
                                    height: 72,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}