import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:zye/core/constants/api_endpoints.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/widgets/leftPartHeader.dart';

import '../../../../../core/config/api_config.dart';

// Added import
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../../../core/helpers/database_helper.dart';
import '../../../../../core/helpers/responsive_fonts.dart';
import '../../../../../core/widgets/scrollable_datetime_picker.dart';
import '../../trip_status_screen.dart';
import '../../../../payment/presentation/payment_method_screen.dart';
import '../../../../profile/presentation/saved_addresses_screen.dart';
import '../../../../../core/core_data/booking_data.dart';

class CabBookingScreen extends StatefulWidget {
  const CabBookingScreen({super.key});

  @override
  State<CabBookingScreen> createState() => _CabBookingScreenState();
}

class _CabBookingScreenState extends State<CabBookingScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  Map<String,dynamic>? user;
  LatLng? _pickupLatLng;
  LatLng? _dropoffLatLng;
  LatLng? _stopLatLng;

  bool _searchingCab = false;
  bool _callNotificationListner = false;
  bool _isLoading = true;

  // Google Maps related variables
  GoogleMapController? _mapController;
  LatLng _currentPosition =
  const LatLng(12.9716, 77.5946); // Default to Bangalore
  Set<Marker> _markers = {};
  bool _locationPermissionGranted = false;

  // Text controllers for location inputs
  final TextEditingController _currentLocationController =
  TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _stopLocationController = TextEditingController();

  // Focus nodes for tracking which field is focused
  final FocusNode _currentLocationFocus = FocusNode();
  final FocusNode _destinationFocus = FocusNode();
  final FocusNode _stopLocationFocus = FocusNode();

  // Track which field is currently focused
  String _focusedField = 'none';

  // Stop functionality
  bool _hasStop = false;

  // Autocomplete suggestions
  List<String> _currentLocationSuggestions = [];
  List<String> _destinationSuggestions = [];
  List<String> _stopLocationSuggestions = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadSavedAddresses();
    _getCurrentLocation();
    // Set up focus listeners
    _currentLocationFocus.addListener(_onFocusChange);
    _destinationFocus.addListener(_onFocusChange);
    _stopLocationFocus.addListener(_onFocusChange);
  }

  // Future<void> _listenNotification() async {
  //   final messaging = FirebaseMessaging.instance;
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //     final notification = message.notification;
  //     final data = message.data;
  //
  //     print("🔔 Notification Received: ${notification?.title} - ${notification
  //         ?.body}");
  //     print("📦 Data: $data");
  //
  //     final text = notification?.body ?? data['message'] ?? '';
  //     if (text.contains("")) {
  //       setState(() {});
  //       print("Driver Not Assigned Notification Detected");
  //     }
  //   });
  // }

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
        _markers.add(
          Marker(
            markerId: const MarkerId('current_location'),
            position: _currentPosition,
            infoWindow: const InfoWindow(title: 'Your Location'),
          ),
        );
      });

      // Get address from coordinates
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
          position.latitude,
          position.longitude,
        );
        if (placemarks.isNotEmpty) {
          Placemark place = placemarks[0];
          String address =
              '${place.street}, ${place.locality}, ${place.administrativeArea}';
          setState(() {
            _currentLocationController.text = address;
          });
        }
      } catch (e) {
        print('Error getting address: $e');
      }
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _getSuggestions(String query) async {
    if (query.isEmpty ||
        ApiConfig.googlePlacesApiKey == 'YOUR_GOOGLE_PLACES_API_KEY_HERE') {
      // Return empty list if no query or API key not set
      return [];
    }

    try {
      // Use Google Places Autocomplete API
      final String url =
          'https://maps.googleapis.com/maps/api/place/autocomplete/json'
          '?input=${Uri.encodeComponent(query)}'
          '&location=${_currentPosition.latitude},${_currentPosition.longitude}'
          '&radius=50000' // 50km radius from current location
          '&components=country:in' // Restrict to India
          '&key=${ApiConfig.googlePlacesApiKey}';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("suggestionData ::: ${response.body}");
        final predictions = data['predictions'] as List;

        final suggestions = predictions
            .map((prediction) =>
        {
          'description': prediction['description'] as String,
          'place_id': prediction['place_id'],
        })
            .take(5) // Limit to 5 suggestions
            .toList();

        print(
            'API returned ${suggestions
                .length} suggestions for "$query"'); // Debug log
        return suggestions;
      } else {
        print('Error fetching places: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching places: $e');
      return [];
    }
  }

  @override
  void dispose() {
    _currentLocationController.dispose();
    _destinationController.dispose();
    _stopLocationController.dispose();
    _currentLocationFocus.dispose();
    _destinationFocus.dispose();
    _stopLocationFocus.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (_currentLocationFocus.hasFocus) {
      setState(() {
        _focusedField = 'current';
      });
    } else if (_destinationFocus.hasFocus) {
      setState(() {
        _focusedField = 'destination';
      });
    } else if (_stopLocationFocus.hasFocus) {
      setState(() {
        _focusedField = 'stop';
      });
    } else {
      setState(() {
        _focusedField = 'none';
      });
    }
  }

  // Check if both location fields are filled
  bool get _isLocationValid {
    return _currentLocationController.text
        .trim()
        .isNotEmpty &&
        _destinationController.text
            .trim()
            .isNotEmpty;
  }

  // Method to handle booking attempt with validation
  void _attemptBooking() async {
    if (_currentLocationController.text
        .trim()
        .isEmpty) {
      _showValidationMessage(AppStrings.plsEnterPickupLocation, Colors.orange);
      _scrollToLocationInputs();
      return;
    }

    if (_destinationController.text
        .trim()
        .isEmpty) {
      _showValidationMessage(AppStrings.plsEnterDestination, Colors.red);
      _scrollToLocationInputs();
      return;
    }
    // If both fields are filled, proceed with booking
    setState(() {
      isRideBooked = true;
    });

    // ✅ Validate once more
    if (_pickupLatLng == null || _dropoffLatLng == null) {
      _showValidationMessage(
          "Please select locations from suggestions.", Colors.red);
      return;
    }

    if (isRideBooked) {
      final Map<String, dynamic> selectedVehicleDetails =
      fetchedVehicles.firstWhere(
            (vehicle) => vehicle['vehicleType'] == selectedVehicle,
        orElse: () => {},
      );

      final requestBody = jsonEncode(
        {
          "userId": user?["registration_code"],
          "pickupLocation": {
            "latitude": _pickupLatLng!.latitude,
            "longitude": _pickupLatLng!.longitude,
            "address": _currentLocationController.text
          },
          "dropoffLocation": {
            "latitude": _dropoffLatLng!.latitude,
            "longitude": _dropoffLatLng!.longitude,
            "address": _destinationController.text
          },
          "estimatedArrivalTime": "",
          "vehicleType": selectedVehicleDetails["vehicleType"],
          "ac": selectedVehicleDetails["ac"]
        },
      );

      print("EstimatedFare :: ${selectedVehicleDetails["estimatedFare"]}");
      print(
          "EstimatedArrivalTime :: ${selectedVehicleDetails["estimatedArrivalTime"]}");
      print("vehicleType :: ${selectedVehicleDetails["vehicleType"]}");
      print("ac :: ${selectedVehicleDetails["ac"]}");

      print(
          "PickUp LatLng : ${_pickupLatLng?.latitude} ${_pickupLatLng
              ?.longitude}");
      print(
          "DropOff LatLng : ${_dropoffLatLng?.latitude} ${_dropoffLatLng
              ?.longitude}");
      print("Request Body ::: $requestBody");

      final token = await _databaseHelper.getAuthToken();
      final response = await http.post(Uri.parse(ApiEndpoints.cabBooking),
          headers: {
            'Content-Type': 'application/json',
            'Accept-Language': user?['language'] ?? 'en',
            'Authorization': "Bearer ${token.toString()}",
            'Accept': "application/json",
          },
          body: requestBody);

      print("UserId :: ${user?["registration_code"]}");
      print("Bearer ${token.toString()}");
      print("Calling API :: ${ApiEndpoints.cabBooking}");
      print("Respons status of cab booking :: ${response.body.trim()}");
      print("Respons status code :: ${response.statusCode}");
      if (response.statusCode == 202) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booked')),
        );
        setState(() {
          _callNotificationListner = true;
        });
        // Future.delayed(const Duration(seconds: 180),() => _listenNotification());
      }
    }
  }

  void _fillLatLng() async {
    print("Fetching coordinates of selected locations...");
    try {
      _pickupLatLng ??=
      await _getLatLngFromAddress(_currentLocationController.text);
      _dropoffLatLng ??=
      await _getLatLngFromAddress(_destinationController.text);
      if(_pickupLatLng != null && _dropoffLatLng != null){
        print("Pickup Location : ${_currentLocationController.text}");
        print("Pickup LatLng : $_pickupLatLng");
        print("Drop Location : ${_destinationController.text}");
        print("Drop LatLng : $_dropoffLatLng");
        setState(() {
          _searchingCab = true;
        });
        await Future.delayed(Duration.zero); // allow one frame
        await _estimateFairAndAvailableVehicles(_pickupLatLng, _dropoffLatLng);
        setState(() => _searchingCab = false);
      }
      else{
        print("Still null");
      }
    } catch (e) {
      print("Error resolving coordinates in fillLatLng function: $e");
    }
  }

  Future<void> _estimateFairAndAvailableVehicles(LatLng? pickupLatLng,
      LatLng? dropOffLatLng) async {
    if (pickupLatLng == null && dropOffLatLng == null) {
      fetchedVehicles = [];
    } else {
      try {
        final requestBody = jsonEncode({
          "pickupLocation": {
            "latitude": pickupLatLng!.latitude,
            "longitude": pickupLatLng!.longitude
          },
          "dropoffLocation": {
            "latitude": dropOffLatLng!.latitude,
            "longitude": dropOffLatLng!.longitude
          }
        });

        final response = await http.post(
          Uri.parse(ApiEndpoints.estimateFareAndGetCars),
          headers: {
            'Content-Type': 'application/json',
            'accept': 'application/json',
          },
          body: requestBody,
        );
        if (response.statusCode == 200) {
          final decoded = jsonDecode(response.body);
          if (decoded is List) {
            setState(() {
              fetchedVehicles =
                  decoded.map((e) => Map<String, dynamic>.from(e)).toList();
            });
          } else if (decoded is Map && decoded.containsKey('vehicles')) {
            setState(() {
              fetchedVehicles = (decoded['vehicles'] as List)
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList();
            });
          } else {
            print("Unexpected JSON structure: $decoded");
            setState(() {
              fetchedVehicles = [];
            });
          }
          print("✅ Parsed ${fetchedVehicles.length} vehicles");
        } else {
          print("Failed to load vehicles. Status code: ${response.statusCode}");
          setState(() {
            fetchedVehicles = [];
          });
        }
      } catch (e) {
        setState(() {
          fetchedVehicles = [];
        });
        print("Something went wrong :: ${e.toString()}");
      }
    }
  }

  Future<LatLng?> _getLatLngFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        print(
            "Resolved from address '$address' -> ${loc.latitude}, ${loc
                .longitude}");
        return LatLng(loc.latitude, loc.longitude);
      }
    } catch (e) {
      print("Error resolving address to coordinates: $e");
    }
    return null;
  }

  // Method to scroll to location inputs section
  void _scrollToLocationInputs() {
    // This will help bring the location input area into focus without opening keyboard
    // You can implement scroll controller if needed for smoother experience
  }

  // Method to show validation messages
  void _showValidationMessage(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.warning_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_upward,
              color: Colors.white,
              size: 16,
            ),
          ],
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 4),
        // Longer duration for better visibility
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(16),
        elevation: 8, // Higher elevation to make it more prominent
      ),
    );
  }

  Future<void> _loadUserData() async {
    try {
      user = await _databaseHelper.getCurrentUser();
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadSavedAddresses() async {
    try {
      final addresses = await _databaseHelper.getSavedAddresses();
      if (mounted) {
        setState(() {
          savedLocations = addresses
              .map((address) =>
          {
            'name': address['name'] ?? 'Address',
            'address':
            '${address['address']}, ${address['city']}, ${address['state']} ${address['pin_code']}',
            'icon': _getAddressTypeIcon(address['type']),
          })
              .toList();
        });
      }
    } catch (e) {
      // Handle error silently or show a message
      print('Error loading saved addresses: $e');
    }
  }

  IconData _getAddressTypeIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'home':
        return Icons.home;
      case 'office':
        return Icons.work;
      case 'other':
        return Icons.location_on;
      default:
        return Icons.location_on;
    }
  }

  void _showLocationSelectionDialog(Map<String, dynamic> location) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF167489).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  location['icon'],
                  color: const Color(0xFF167489),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Set ${location['name']}',
                  style: ResponsiveFonts.headlineSmall(context).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.whereYouLikeToSetThisAddress,
                style: ResponsiveFonts.bodyMedium(context).copyWith(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[200]!),
                ),
                child: Text(
                  location['address'],
                  style: ResponsiveFonts.bodySmall(context).copyWith(
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.pop();
                      setState(() {
                        _currentLocationController.text = location['address'];
                      });
                      // Focus on the field that was just filled
                      _currentLocationFocus.requestFocus();
                    },
                    icon: const Icon(Icons.my_location, size: 16),
                    label: const Text(
                      AppStrings.pickup,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (_hasStop) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.pop();
                        setState(() {
                          _stopLocationController.text = location['address'];
                        });
                        // Focus on the field that was just filled
                        _stopLocationFocus.requestFocus();
                      },
                      icon: const Icon(Icons.stop, size: 16),
                      label: const Text(
                        AppStrings.stop,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      context.pop();
                      setState(() {
                        _destinationController.text = location['address'];
                      });
                      // Focus on the field that was just filled
                      _destinationFocus.requestFocus();
                    },
                    icon: const Icon(Icons.location_on, size: 16),
                    label: const Text(
                      AppStrings.drop,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () {
                  context.pop();
                },
                child: const Text(AppStrings.cancel),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showQuickFillAnimation(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showDateTimePicker({required bool isRental}) async {
    final DateTime? selectedDateTime = await showScrollableDateTimePicker(
      context: context,
      initialDateTime:
      isRental ? selectedRentalDateTime : selectedDepartureDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      title:
      isRental ? AppStrings.selectDateAndTime : AppStrings.selectDeparture,
      primaryColor: const Color(0xFF167489),
    );

    if (selectedDateTime != null) {
      setState(() {
        if (isRental) {
          selectedRentalDateTime = selectedDateTime;
        } else {
          selectedDepartureDateTime = selectedDateTime;
        }
      });
    }
  }

  String _getUserDisplayName() {
    if (user?["name"] != null && user?["name"]!.isNotEmpty) {
      return user?["name"]!;
    }
    return 'User';
  }

  String selectedRideType = 'Regular';
  String selectedTime = 'Now';
  String selectedVehicle = 'Mini';
  String bookingType = 'Book for self'; // 'Book for self' or 'Someone else'
  bool isVehicleExpanded = false;
  bool isBookingForSomeone = false;
  bool isRideBooked = false; // New variable to track if ride is booked
  bool showAllVehicles = false; // New variable to control vehicle visibility

  // Rental specific variables
  String selectedRentalPackage = '4hrs, 80km at ₹649';
  DateTime selectedRentalDateTime = DateTime.now();

  // Outstation specific variables
  String selectedTripType = 'One Way';
  DateTime selectedDepartureDateTime = DateTime.now();

  final List<Map<String, dynamic>> rideTypes = [
    {
      'name': 'Regular',
      'icon': Icons.directions_car,
      'color': const Color(0xFF167489)
    },
    {
      'name': 'Rental',
      'icon': 'assets/images/carkey.png',
      'color': const Color(0xFF167489)
    },
    {
      'name': 'Out Station',
      'icon': 'assets/images/mountain.png',
      'color': const Color(0xFF167489)
    },
  ];

  final List<String> timeOptions = ['Now', '7-10 mins', '30 mins', 'Later'];

  final List<Map<String, dynamic>> rentalPackages = [
    {
      'duration': '4 hrs',
      'distance': '80 km',
      'price': '₹649',
      'description': '4hrs, 80km at ₹649',
    },
    {
      'duration': '8 hrs',
      'distance': '80 km',
      'price': '₹1149',
      'description': '8hrs, 80km at ₹1149',
    },
    {
      'duration': '12 hrs',
      'distance': '120 km',
      'price': '₹1649',
      'description': '12hrs, 120km at ₹1649',
    },
  ];

  final List<String> tripTypes = ['One Way', 'Round Trip'];
  List<Map<String, dynamic>> fetchedVehicles = [];
  // final List<Map<String, dynamic>> vehicles = [
  //   {
  //     'name': 'Mini',
  //     'image': 'assets/images/mini.png',
  //     'price': 'Rs. 18.0/km',
  //     'rating': '★★★★★ 4.8 (12 Reviews)',
  //     'capacity': '4',
  //     'otp': '2354',
  //     'ridesCompleted': '245',
  //     'totalCost': '₹360.00',
  //   },
  //   {
  //     'name': 'Mini AC',
  //     'image': 'assets/images/miniAC.png',
  //     'price': 'Rs. 18.0/km',
  //     'rating': '★★★★★ 4.8 (12 Reviews)',
  //     'capacity': '4',
  //     'otp': '2354',
  //     'ridesCompleted': '245',
  //     'totalCost': '₹360.00',
  //   },
  //   {
  //     'name': 'Hatchback',
  //     'image': 'assets/images/hatchback.png',
  //     'price': 'Rs. 18.0/km',
  //     'rating': '★★★★★ 4.8 (12 Reviews)',
  //     'capacity': '4',
  //     'otp': '2354',
  //     'ridesCompleted': '245',
  //     'totalCost': '₹360.00',
  //   },
  //   {
  //     'name': 'Sedan',
  //     'image': 'assets/images/sedan.png',
  //     'price': 'Rs. 22.0/km',
  //     'rating': '★★★★★ 4.9 (18 Reviews)',
  //     'capacity': '4',
  //     'otp': '2354',
  //     'ridesCompleted': '312',
  //     'totalCost': '₹440.00',
  //   },
  //   {
  //     'name': 'SUV',
  //     'image': 'assets/images/suv.jpg',
  //     'price': 'Rs. 28.0/km',
  //     'rating': '★★★★★ 4.7 (22 Reviews)',
  //     'capacity': '6',
  //     'otp': '2354',
  //     'ridesCompleted': '178',
  //     'totalCost': '₹560.00',
  //   },
  // ];

  List<Map<String, dynamic>> savedLocations = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Light gray instead of purple
      resizeToAvoidBottomInset: false, // Prevent the UI from resizing when keyboard opens
      body: SafeArea(
        child: Stack(
          children: [
            // Main content using NestedScrollView for proper scroll coordination
            NestedScrollView(
              headerSliverBuilder:
                  (BuildContext context, bool innerBoxIsScrolled) {
                return <Widget>[
                  SliverToBoxAdapter(
                    child: _buildMapSection(),
                  ),
                ];
              },
              body: Container(
                decoration: const BoxDecoration(
                  color: Color(
                      0xFFF8F9FA), // Light gray background instead of gradient
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  // Add bottom padding for action buttons
                  physics: const ClampingScrollPhysics(),
                  // Better scroll behavior
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBookYourCabSection(),
                      const SizedBox(height: 20),
                      _buildTimeSelectionSection(),
                      const SizedBox(height: 20),
                      _buildVehicleSelectionSection(),
                      const SizedBox(height: 20),
                      _buildSavedLocationsSection(),
                    ],
                  ),
                ),
              ),
            ),
            // Fixed bottom action buttons
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildActionButtons(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300), // Smooth height animation
      height: _hasStop ? 350 : 300, // Increase height when stop is added
      child: Stack(
        children: [
          // Real Google Map
          Positioned.fill(
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
              child: ShaderMask(
                shaderCallback: (Rect bounds) {
                  return LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF0A5172).withOpacity(0.5),
                      // deep blue at top
                      const Color(0x00000000)
                      // fades away downward
                    ],
                    stops: const [0.0, 0.5], // fade ends before bottom
                  ).createShader(bounds);
                },
                blendMode: BlendMode.srcATop,
                child: GoogleMap(
                  onMapCreated: (GoogleMapController controller) {
                    _mapController = controller;
                  },
                  initialCameraPosition: CameraPosition(
                    target: _currentPosition,
                    zoom: 15.0,
                  ),
                  markers: _markers,
                  myLocationEnabled: _locationPermissionGranted,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapType: MapType.normal,
                  onTap: (LatLng position) {
                    // Handle map tap if needed
                  },
                ),
              ),
            ),
          ),
          // Gradient overlay for better text visibility
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    Color.fromARGB(120, 22, 116, 137),
                    Color.fromARGB(0, 255, 255, 255),
                  ],
                ),
              ),
            ),
          ),
          // User profile and location inputs
          Positioned(
            top: 20,
            left: 20,
            right: 20,
            child: Column(
              children: [
                // _buildUserProfile(),
                LeftPartHeader(
                    userName: _getUserDisplayName(),
                    isNotificationVisible: false),
                const SizedBox(height: 90),
                _buildLocationInputs(),
              ],
            ),
          ),
          // Add a stop button
          AnimatedPositioned(
            duration:
            const Duration(milliseconds: 300), // Smooth position animation
            top: _hasStop ? 210 : 186, // Move down when stop is active
            right: _hasStop
                ? 60
                : 80, // Move closer when stop is active to avoid overlap
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _hasStop = !_hasStop;
                      if (!_hasStop) {
                        _stopLocationController.clear();
                      }
                    });
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _hasStop ? Colors.red : Colors.green,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF167489),
                        width: 10,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      _hasStop ? Icons.remove : Icons.add,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                ),
                // const SizedBox(height: 6),
                // Text(
                //   _hasStop ? 'Remove stop' : 'Add a stop',
                //   style: const TextStyle(
                //     fontSize: 9,
                //     color: Colors.grey,
                //     fontWeight: FontWeight.w500,
                //   ),
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildUserProfile() {
  //   return Row(
  //     children: [
  //       Container(
  //         width: 40,
  //         height: 40,
  //         decoration: BoxDecoration(
  //           color: const Color(0xFF167489),
  //           borderRadius: BorderRadius.circular(20),
  //           border: Border.all(
  //             color: Colors.white,
  //             width: 2,
  //           ),
  //         ),
  //         child: const Icon(
  //           Icons.person,
  //           color: Colors.white,
  //           size: 24,
  //         ),
  //       ),
  //       const SizedBox(width: 12),
  //       Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text(
  //             'Welcome to ZYE',
  //             style: ResponsiveFonts.bodySmall(context).copyWith(
  //               color: Colors.white,
  //               fontWeight: FontWeight.w500,
  //               shadows: [
  //                 Shadow(
  //                   offset: const Offset(0, 2),
  //                   blurRadius: 6,
  //                   color: Colors.black.withOpacity(0.7),
  //                 ),
  //                 Shadow(
  //                   offset: const Offset(1, 1),
  //                   blurRadius: 3,
  //                   color: Colors.black.withOpacity(0.4),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           Text(
  //             _getUserDisplayName(),
  //             style: ResponsiveFonts.headlineMedium(context).copyWith(
  //               color: Colors.white,
  //               fontWeight: FontWeight.bold,
  //               shadows: [
  //                 Shadow(
  //                   offset: const Offset(0, 3),
  //                   blurRadius: 8,
  //                   color: Colors.black.withOpacity(0.8),
  //                 ),
  //                 Shadow(
  //                   offset: const Offset(2, 2),
  //                   blurRadius: 4,
  //                   color: Colors.black.withOpacity(0.5),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  Widget _buildLocationInputs() {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        // Smooth animation for width change
        width: MediaQuery
            .of(context)
            .size
            .width * (_hasStop ? 0.85 : 0.75),
        // Make wider when stop is added
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            _buildTypeAheadField(
              icon: Icons.my_location,
              hintText: 'Your Location',
              color: Colors.green,
              controller: _currentLocationController,
              focusNode: _currentLocationFocus,
              isFocused: _focusedField == 'current',
            ),
            if (_hasStop) ...[
              Container(
                height: 1,
                margin: const EdgeInsets.symmetric(vertical: 6),
                color: Colors.grey.shade300,
              ),
              _buildTypeAheadField(
                icon: Icons.stop,
                hintText: 'Add a stop',
                color: Colors.orange,
                controller: _stopLocationController,
                focusNode: _stopLocationFocus,
                isFocused: _focusedField == 'stop',
              ),
            ],
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 6),
              color: Colors.grey.shade300,
            ),
            _buildTypeAheadField(
              icon: Icons.location_on,
              hintText: 'Search for destination',
              color: Colors.red,
              controller: _destinationController,
              focusNode: _destinationFocus,
              isFocused: _focusedField == 'destination',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeAheadField({
    required IconData icon,
    required String hintText,
    required Color color,
    required TextEditingController controller,
    required FocusNode focusNode,
    required bool isFocused,
  }) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            color: color,
            size: 16,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TypeAheadField<Map<String, dynamic>>(
            controller: controller,
            focusNode: focusNode,
            hideOnEmpty: false,
            hideOnError: false,
            hideOnLoading: false,
            debounceDuration: const Duration(milliseconds: 300),
            itemBuilder: (context, Map<String, dynamic> suggestion) {
              return ListTile(
                dense: true,
                leading: Icon(
                  Icons.location_on,
                  color: color,
                  size: 16,
                ),
                title: Text(
                  suggestion['description'],
                  style: ResponsiveFonts.bodySmall(context).copyWith(
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                onTap: () {
                  // Ensure selection works properly
                  controller.text = suggestion['description'];
                  focusNode.unfocus();
                  _pickupLatLng = null;
                  _dropoffLatLng = null;
                  fetchedVehicles = [];
                  _fillLatLng();
                  setState(() {
                    // Update map if needed and trigger UI update
                  });
                },
              );
            },
            onSelected: (dynamic suggestion) async {
              controller.text = suggestion['description'];
              focusNode.unfocus();
              setState(() {
                // Update map if needed and trigger UI update
              });
            },
            suggestionsCallback: (pattern) async {
              if (pattern.isEmpty) return [];
              try {
                final suggestions = await _getSuggestions(pattern);
                print('Suggestions for "$pattern": $suggestions'); // Debug log
                return suggestions;
              } catch (e) {
                print('Error getting suggestions: $e');
                return [];
              }
            },
            builder: (context, controller, focusNode) {
              return TextField(
                controller: controller,
                focusNode: focusNode,
                decoration: InputDecoration(
                  hintText: hintText,
                  hintStyle: ResponsiveFonts.bodySmall(context).copyWith(
                    color: Colors.grey,
                    fontWeight: FontWeight.w400,
                    height: 1.0,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 6),
                ),
                style: ResponsiveFonts.bodySmall(context).copyWith(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                  height: 1.0,
                ),
                onChanged: (value) {
                  setState(() {
                    // Trigger rebuild to update button state
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBookYourCabSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 16,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              AppStrings.bookYourCab,
              style: ResponsiveFonts.headlineMedium(context).copyWith(
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF2D2F32),
                  fontSize: 20),
            ),
            GestureDetector(
              onTap: () {
                setState(() {
                  if (bookingType == 'Book for self') {
                    bookingType = 'Someone else';
                    isBookingForSomeone = true;
                  } else {
                    bookingType = 'Book for self';
                    isBookingForSomeone = false;
                  }
                });
              },
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF167489),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      bookingType,
                      style: ResponsiveFonts.bodySmall(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (isBookingForSomeone) ...[
          const SizedBox(height: 16),
          Column(
            children: [
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: AppStrings.forWhomYouAreBooking,
                    hintStyle: ResponsiveFonts.bodyMedium(context).copyWith(
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(25),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: AppStrings.enterMobileNumberOfPerson,
                    hintStyle: ResponsiveFonts.bodyMedium(context).copyWith(
                      color: Colors.grey.shade500,
                      fontWeight: FontWeight.w400,
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: rideTypes
              .asMap()
              .entries
              .expand((entry) {
            int index = entry.key;
            Map<String, dynamic> type = entry.value;
            bool isSelected = selectedRideType == type['name'];

            List<Widget> widgets = [
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => selectedRideType = type['name']),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color:
                      isSelected ? const Color(0xFF167489) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        if (type['icon'] is IconData)
                          Icon(
                            type['icon'],
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFFC8C8C8),
                            size: 24,
                          )
                        else
                          if (type['icon'] is String)
                            Image.asset(
                              type['icon'],
                              width: 24,
                              height: 24,
                              color: isSelected
                                  ? Colors.white
                                  : const Color(0xFFC8C8C8),
                            ),
                        const SizedBox(height: 8),
                        Text(
                          type['name'],
                          style: ResponsiveFonts.bodySmall(context).copyWith(
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFFC8C8C8),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ];

            // Add vertical divider after each card except the last one
            if (index < rideTypes.length - 1) {
              widgets.add(
                Container(
                  width: 1,
                  height: 46,
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFF9696BE),
                      width: 1,
                    ),
                  ),
                ),
              );
            }

            return widgets;
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTimeSelectionSection() {
    if (selectedRideType == 'Rental') {
      return _buildRentalPackageSection();
    } else if (selectedRideType == 'Out Station') {
      return _buildOutstationTripSection();
    } else {
      return _buildRegularTimeSection();
    }
  }

  Widget _buildRegularTimeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.whenYouNeedYourRide,
          style: ResponsiveFonts.headlineMedium(context).copyWith(
              fontWeight: FontWeight.w400,
              color: const Color(0xFF2D2F32),
              fontSize: 16,
              letterSpacing: 1),
        ),
        const SizedBox(height: 12),
        Row(
          children: timeOptions.map((time) {
            bool isSelected = selectedTime == time;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => selectedTime = time),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF167489) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFC8C8C8),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    time,
                    textAlign: TextAlign.center,
                    style: ResponsiveFonts.bodySmall(context).copyWith(
                      fontWeight: FontWeight.w500,
                      color:
                      isSelected ? Colors.white : const Color(0xFFC8C8C8),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRentalPackageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.selectPackage,
          style: ResponsiveFonts.headlineMedium(context).copyWith(
              fontWeight: FontWeight.w400,
              color: const Color(0xFF2D2F32),
              fontSize: 16,
              letterSpacing: 1),
        ),
        const SizedBox(height: 12),
        // Horizontal scrollable packages - Chip style in single line
        SizedBox(
          height: 35, // Compact height for single line
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: rentalPackages.length,
            itemBuilder: (context, index) {
              final package = rentalPackages[index];
              bool isSelected = selectedRentalPackage == package['description'];
              return Container(
                margin: EdgeInsets.only(
                    right: index < rentalPackages.length - 1 ? 8 : 0),
                child: GestureDetector(
                  onTap: () =>
                      setState(
                              () =>
                          selectedRentalPackage = package['description']),
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color:
                      isSelected ? const Color(0xFF167489) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? const Color(0xFF167489)
                            : const Color(0xFFC8C8C8),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${package['duration']}, ${package['distance']}',
                          style: ResponsiveFonts.bodySmall(context).copyWith(
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF2D2F32),
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          package['price'],
                          style: ResponsiveFonts.bodySmall(context).copyWith(
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF167489),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        // Compact Date & Time Selection for Rental
        GestureDetector(
          onTap: () => _showDateTimePicker(isRental: true),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFC8C8C8),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: Color(0xFF167489),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  '${selectedRentalDateTime.day}/${selectedRentalDateTime
                      .month}/${selectedRentalDateTime.year} • ${TimeOfDay
                      .fromDateTime(selectedRentalDateTime).format(context)}',
                  style: ResponsiveFonts.bodySmall(context).copyWith(
                    color: const Color(0xFF2D2F32),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF167489),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOutstationTripSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.tripType,
          style: ResponsiveFonts.headlineMedium(context).copyWith(
              fontWeight: FontWeight.w400,
              color: const Color(0xFF2D2F32),
              fontSize: 16,
              letterSpacing: 1),
        ),
        const SizedBox(height: 12),
        // Compact trip type selection
        Wrap(
          spacing: 8,
          children: tripTypes.map((tripType) {
            bool isSelected = selectedTripType == tripType;
            return GestureDetector(
              onTap: () => setState(() => selectedTripType = tripType),
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF167489) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF167489)
                        : const Color(0xFFC8C8C8),
                    width: 1,
                  ),
                ),
                child: Text(
                  tripType,
                  style: ResponsiveFonts.bodySmall(context).copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : const Color(0xFF2D2F32),
                    fontSize: 12,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 12),
        // Compact Departure Date & Time Selection for Outstation
        GestureDetector(
          onTap: () => _showDateTimePicker(isRental: false),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFFC8C8C8),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.calendar_today,
                  color: Color(0xFF167489),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'Departure: ${selectedDepartureDateTime
                      .day}/${selectedDepartureDateTime
                      .month}/${selectedDepartureDateTime.year} • ${TimeOfDay
                      .fromDateTime(selectedDepartureDateTime).format(
                      context)}',
                  style: ResponsiveFonts.bodySmall(context).copyWith(
                    color: const Color(0xFF2D2F32),
                    fontWeight: FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF167489),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVehicleSelectionSection() {
    // Show only first 3 vehicles initially, or all if expanded
    List<Map<String, dynamic>> displayedVehicles =
    showAllVehicles ? fetchedVehicles : fetchedVehicles.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.selectVehicleType,
          style: ResponsiveFonts.headlineMedium(context).copyWith(
              fontWeight: FontWeight.w400,
              color: const Color(0xFF2D2F32),
              fontSize: 16,
              letterSpacing: 1),
        ),
        const SizedBox(height: 22),
        // Vehicle list without scroll - shows 3 initially
        _searchingCab
            ? const Center(child: CircularProgressIndicator())
            : fetchedVehicles.isEmpty || fetchedVehicles == null
            ? Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                  width: 0.5,
                  color: Colors.black87.withOpacity(0.5))),
          child: Text(
            "Please enter the pick up and destination location to find the available vehicles near you",
            style: ResponsiveFonts.displaySmall(context).copyWith(
              fontWeight: FontWeight.w400,
              fontSize: 18,
              color: Colors.black87,
              letterSpacing: 1,
              height: 1.0,
            ),
          ),
        )
            : Column(
          children: displayedVehicles
              .asMap()
              .entries
              .expand((entry) {
            Map<String, dynamic> vehicle = entry.value;
            bool isSelected =
                selectedVehicle == vehicle['vehicleType'];
            bool isExpanded = isSelected && isRideBooked;

            List<Widget> widgets = [
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedVehicle = vehicle['vehicleType'];
                  });
                },
                child: Container(
                  height: isExpanded ? 320 : 80,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: Stack(
                    children: [
                      // Expanded details section (behind the main card)
                      if (isExpanded)
                        Positioned(
                          top: 65,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.only(
                                bottomLeft: Radius.circular(12),
                                bottomRight: Radius.circular(12),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 24),
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Vehicle Type : ${vehicle['vehicleType']}',
                                      style: ResponsiveFonts
                                          .headlineLarge(context)
                                          .copyWith(
                                        fontWeight: FontWeight.w400,
                                        color:
                                        const Color(0xFF3D3D3D),
                                        letterSpacing: 0.88,
                                        fontSize: 12,
                                      ),
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.end,
                                      children: [
                                        Row(
                                          children: [
                                            ...(vehicle['otp']
                                                ?.toString() ??
                                                '2354')
                                                .split('')
                                                .map(
                                                    (digit) =>
                                                    Container(
                                                      margin: const EdgeInsets
                                                          .symmetric(
                                                        horizontal:
                                                        3,
                                                        vertical:
                                                        2,
                                                      ),
                                                      padding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                        horizontal:
                                                        4,
                                                        vertical:
                                                        1,
                                                      ),
                                                      decoration:
                                                      BoxDecoration(
                                                        color: const Color(
                                                            0xFF167489),
                                                        borderRadius:
                                                        BorderRadius.circular(
                                                            4),
                                                      ),
                                                      child: Text(
                                                        digit,
                                                        style: ResponsiveFonts
                                                            .titleLarge(
                                                            context)
                                                            .copyWith(
                                                          color: Colors
                                                              .white,
                                                          fontSize:
                                                          16,
                                                          fontWeight:
                                                          FontWeight.bold,
                                                        ),
                                                      ),
                                                    )),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          AppStrings
                                              .otpShareWithDriver,
                                          style: ResponsiveFonts
                                              .bodySmall(context)
                                              .copyWith(
                                            color: const Color(
                                                0xFF165e80),
                                            fontWeight:
                                            FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  height: 1,
                                  color: const Color(0xFF0a94ac),
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceAround,
                                  children: [
                                    Column(
                                      children: [
                                        Text(
                                          AppStrings.ridesCompleted,
                                          style: ResponsiveFonts
                                              .bodySmall(context)
                                              .copyWith(
                                              color: const Color(
                                                  0xff676767),
                                              fontWeight:
                                              FontWeight.w400,
                                              fontSize: 12),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          vehicle['ridesCompleted']
                                              ?.toString() ??
                                              '245',
                                          style: ResponsiveFonts
                                              .bodyMedium(context)
                                              .copyWith(
                                              fontWeight:
                                              FontWeight.w400,
                                              color: const Color(
                                                  0xFF167489),
                                              fontSize: 20,
                                              letterSpacing: 1),
                                        ),
                                      ],
                                    ),
                                    Container(
                                      width: 1,
                                      height: 46,
                                      color: const Color(0xFF167489),
                                    ),
                                    Column(
                                      children: [
                                        Text(
                                          AppStrings.ratingPrefix,
                                          style: ResponsiveFonts
                                              .bodySmall(context)
                                              .copyWith(
                                              color: const Color(
                                                  0xff676767),
                                              fontWeight:
                                              FontWeight.w400,
                                              fontSize: 12),
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star,
                                              size: 16,
                                              color: Colors.amber,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              '4.8',
                                              style: ResponsiveFonts
                                                  .bodyMedium(
                                                  context)
                                                  .copyWith(
                                                  fontWeight:
                                                  FontWeight
                                                      .w400,
                                                  color: const Color(
                                                      0xFF2d2f32),
                                                  fontSize: 20,
                                                  letterSpacing:
                                                  1),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Container(
                                      width: 1,
                                      height: 46,
                                      color: const Color(0xFF167489),
                                    ),
                                    Column(
                                      children: [
                                        Text(
                                          AppStrings.totalCost,
                                          style: ResponsiveFonts
                                              .bodySmall(context)
                                              .copyWith(
                                              color: const Color(
                                                  0xff676767),
                                              fontWeight:
                                              FontWeight.w400,
                                              fontSize: 12),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          vehicle["estimatedFare"] !=
                                              null
                                              ? "${vehicle["estimatedFare"]
                                              ?.toString()}"
                                              : "360.00",
                                          style: ResponsiveFonts
                                              .bodyMedium(context)
                                              .copyWith(
                                              fontWeight:
                                              FontWeight.w400,
                                              color: const Color(
                                                  0xFF167489),
                                              fontSize: 20,
                                              letterSpacing: 1),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Container(
                                  height: 1,
                                  color: const Color(0xFF167489),
                                ),
                                const SizedBox(height: 12),
                                Center(
                                  child: GestureDetector(
                                    onTap: () {
                                      // Create booking data for cab
                                      final bookingData = BookingData
                                          .defaultCabBooking
                                          .copyWith(
                                        pickupLocation:
                                        _currentLocationController
                                            .text.isNotEmpty
                                            ? _currentLocationController
                                            .text
                                            : BookingData
                                            .defaultCabBooking
                                            .pickupLocation,
                                        dropoffLocation:
                                        _destinationController
                                            .text.isNotEmpty
                                            ? _destinationController
                                            .text
                                            : BookingData
                                            .defaultCabBooking
                                            .dropoffLocation,
                                        stopLocation: _hasStop &&
                                            _stopLocationController
                                                .text.isNotEmpty
                                            ? _stopLocationController
                                            .text
                                            : null,
                                      );

                                      context.push(
                                        "/home/travels/cabBooking/payment",
                                        extra: {
                                          "bookingData": bookingData
                                        },
                                      );
                                    },
                                    child: Container(
                                      padding:
                                      const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(
                                          color:
                                          const Color(0xFFdbdbdb),
                                          width: 1,
                                        ),
                                        borderRadius:
                                        BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize:
                                        MainAxisSize.min,
                                        children: [
                                          const SizedBox(width: 8),
                                          Text(
                                            AppStrings.paymentOption,
                                            style: ResponsiveFonts
                                                .bodySmall(
                                                context)
                                                .copyWith(
                                              color: Colors.grey,
                                              fontWeight:
                                              FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 32),
                              ],
                            ),
                          ),
                        ),
                      // Main vehicle card section (on top)
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xfff4f4fd),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: isExpanded
                                ? [
                              BoxShadow(
                                color: Colors.black
                                    .withOpacity(0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ]
                                : null,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(
                                      0, 255, 255, 255),
                                  borderRadius:
                                  BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Image.asset(
                                    vehicle['image'] ??
                                        AppImages.mini,
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        vehicle['vehicleType'],
                                        style: ResponsiveFonts
                                            .displaySmall(context)
                                            .copyWith(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 18,
                                          color: isSelected
                                              ? const Color(
                                              0xFF167489)
                                              : Colors.black87,
                                          letterSpacing: 1,
                                          height: 1.0,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      vehicle["estimatedFare"] != null
                                          ? "${vehicle["estimatedFare"]
                                          ?.toString()}"
                                          : "360.00",
                                      style:
                                      ResponsiveFonts.bodyMedium(
                                          context)
                                          .copyWith(
                                        color:
                                        const Color(0xFF919191),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.end,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.person,
                                        size: 16,
                                        color: Color(0xFF919191),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '4',
                                        // vehicle['capacity'],
                                        style:
                                        ResponsiveFonts.bodySmall(
                                            context)
                                            .copyWith(
                                          color:
                                          const Color(0xFF919191),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        '★★★★★ ',
                                        style:
                                        ResponsiveFonts.bodySmall(
                                            context)
                                            .copyWith(
                                          color: Colors.amber,
                                        ),
                                      ),
                                      Text(
                                        '4.8',
                                        style:
                                        ResponsiveFonts.bodySmall(
                                            context)
                                            .copyWith(
                                          color:
                                          const Color(0xFF122243),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      Text(
                                        ' (12 Reviews)',
                                        style:
                                        ResponsiveFonts.bodySmall(
                                            context)
                                            .copyWith(
                                          color:
                                          const Color(0xFF58617B),
                                          fontSize: 10,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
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
            ];

            return widgets;
          }).toList(),
        ),

        // "See more options" or "Show less" button
        if (fetchedVehicles.length > 3)
          GestureDetector(
            onTap: () {
              setState(() {
                showAllVehicles = !showAllVehicles;
              });
            },
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              margin: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF167489),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    showAllVehicles ? 'Show less options' : 'See more options',
                    style: ResponsiveFonts.bodyMedium(context).copyWith(
                      color: const Color(0xFF167489),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    showAllVehicles
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: const Color(0xFF167489),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSavedLocationsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  AppStrings.savedLocation,
                  style: ResponsiveFonts.headlineMedium(context).copyWith(
                      fontWeight: FontWeight.w400,
                      color: Colors.black,
                      fontSize: 16,
                      letterSpacing: 1),
                ),
                if (_focusedField != 'none') ...[
                  const SizedBox(width: 8),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _focusedField == 'current'
                          ? Colors.green
                          : _focusedField == 'stop'
                          ? Colors.orange
                          : Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _focusedField == 'current'
                          ? 'Pickup'
                          : _focusedField == 'stop'
                          ? 'Stop'
                          : 'Destination',
                      style: ResponsiveFonts.bodySmall(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            // TextButton.icon(
            //   onPressed: () async {
            //     final result = await Navigator.push(
            //       context,
            //       MaterialPageRoute(
            //         builder: (context) => const SavedAddressesScreen(),
            //       ),
            //     );
            //     if (result == true) {
            //       _loadSavedAddresses();
            //     }
            //   },
            //   icon: const Icon(Icons.settings, size: 16),
            //   label: Text(
            //     'Manage',
            //     style: ResponsiveFonts.bodyMedium(context).copyWith(
            //       color: const Color(0xFF167489),
            //       fontWeight: FontWeight.w600,
            //     ),
            //   ),
            // ),
          ],
        ),
        const SizedBox(height: 12),
        // Show empty state or saved locations
        if (savedLocations.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.grey[200]!,
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.location_off,
                  size: 48,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.noSavedLocation,
                  style: ResponsiveFonts.headlineSmall(context).copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppStrings.frequentlyVisitedPlace,
                  style: ResponsiveFonts.bodyMedium(context).copyWith(
                    color: Colors.grey[500],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...savedLocations.map(
                (location) =>
                GestureDetector(
                  onTap: () {
                    // Smart fill: if a field is focused, fill it directly
                    if (_focusedField == 'current') {
                      setState(() {
                        _currentLocationController.text = location['address'];
                      });
                      // Show a brief success animation
                      _showQuickFillAnimation(
                          'Pickup location filled!', Colors.green);
                    } else if (_focusedField == 'stop') {
                      setState(() {
                        _stopLocationController.text = location['address'];
                      });
                      // Show a brief success animation
                      _showQuickFillAnimation(
                          'Stop location filled!', Colors.orange);
                    } else if (_focusedField == 'destination') {
                      setState(() {
                        _destinationController.text = location['address'];
                      });
                      // Show a brief success animation
                      _showQuickFillAnimation(
                          'Destination filled!', Colors.red);
                    } else {
                      // Show dialog to select destination or current location
                      _showLocationSelectionDialog(location);
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 177, 177, 221),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFF0F0F8),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            location['icon'],
                            color: const Color.fromARGB(255, 177, 177, 221),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                location['name'],
                                style:
                                ResponsiveFonts.headlineSmall(context).copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                location['address'],
                                style: ResponsiveFonts.bodySmall(context)
                                    .copyWith(
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.arrow_forward_ios_outlined,
                            color: Color.fromARGB(255, 177, 177, 221),
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildActionButtons() {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: 16, // Reduced bottom padding since SafeArea handles it
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Arrow icon at the top

            const SizedBox(height: 8),
            // Dynamic buttons based on vehicle selection
            if (isRideBooked)
            // Single "CANCEL RIDE" button when ride is booked
              GestureDetector(
                onTap: () {
                  setState(() {
                    isRideBooked = false; // Cancel the ride
                    selectedVehicle = 'Mini'; // Reset to default
                  });
                },
                child: Container(
                  width: double.infinity,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Center(
                    child: Text(
                      AppStrings.cancelRide,
                      style: ResponsiveFonts.titleLarge(context).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              )
            else
            // Two buttons when ride is not booked
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        // Navigate back when cancel is pressed
                        context.pop();
                      },
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFC8C8C8)),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.cancel,
                            style: ResponsiveFonts.titleLarge(context).copyWith(
                              color: const Color(0xFFC8C8C8),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        // Always attempt booking - validation handled inside
                        _attemptBooking();
                      },
                      child: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFF167489), // Always enabled
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Center(
                          child: Text(
                            AppStrings.bookRide,
                            style: ResponsiveFonts.titleLarge(context).copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
