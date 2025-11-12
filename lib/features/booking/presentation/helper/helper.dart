import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zye/core/config/api_config.dart';
import 'package:http/http.dart' as http;
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/widgets/scrollable_datetime_picker.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_bloc.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_event.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_state.dart';

class Helper {
  static const List<Map<String, dynamic>> rideTypes = [
    {
      'name': 'Regular',
      'icon': Icons.directions_car,
      'color': Color(0xFF167489)
    },
    {
      'name': 'Rental',
      'icon': 'assets/images/carkey.png',
      'color': Color(0xFF167489)
    },
    {
      'name': 'Out Station',
      'icon': 'assets/images/mountain.png',
      'color': Color(0xFF167489)
    },
  ];

  static const List<String> timeOptions = [
    'Now',
    '7-10 mins',
    '30 mins',
    'Later'
  ];

  static const List<String> tripTypes = ['One Way', 'Round Trip'];

  static const List<Map<String, dynamic>> rentalPackages = [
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

  static Future<List<Map<String, dynamic>>> getSuggestions(
    String query, {
    LatLng? location,
    String countryCode = 'in',
    int radiusMeters = 50000,
  }) async
  {
    if (query.isEmpty ||
        ApiConfig.googlePlacesApiKey == 'YOUR_GOOGLE_PLACES_API_KEY_HERE') {
      return [];
    }

    try {
      final effectiveLocation =
          location ?? const LatLng(22.7196, 75.8577); // Default: Indore
      // Use Google Places Autocomplete API
      final String url =
          'https://maps.googleapis.com/maps/api/place/autocomplete/json'
          '?input=${Uri.encodeComponent(query)}'
          '&location=${effectiveLocation.latitude},${effectiveLocation.longitude}'
          '&radius=$radiusMeters' // 50km radius from current location
          '&components=country:$countryCode' // Restrict to India
          '&key=${ApiConfig.googlePlacesApiKey}';

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print("suggestionData ::: ${response.body}");
        final predictions = data['predictions'] as List;

        final suggestions = predictions
            .map((prediction) => {
                  'description': prediction['description'] as String,
                  'place_id': prediction['place_id'],
                })
            .take(5) // Limit to 5 suggestions
            .toList();

        print(
            'API returned ${suggestions.length} suggestions for "$query"'); // Debug log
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

  static Future<LatLng?> getLatLngFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        print(
            "Resolved from address '$address' -> ${loc.latitude}, ${loc.longitude}");
        return LatLng(loc.latitude, loc.longitude);
      }
    } catch (e) {
      print("Error resolving address to coordinates: $e");
    }
    return null;
  }

  static void showDateTimePicker({
    required BuildContext context,
    required bool isRental,
    required CabBookingState state,
  }) async {

    final bloc = context.read<CabBookingBloc>();

    final DateTime? selectedDateTime = await showScrollableDateTimePicker(
      context: context,
      initialDateTime: isRental
          ? state.selectedRentalDateTime
          : state.selectedDepartureDateTime,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      title:
          isRental ? AppStrings.selectDateAndTime : AppStrings.selectDeparture,
      primaryColor: const Color(0xFF167489),
    );

    if (selectedDateTime != null) {
      if(isRental){
        bloc.add(
            SelectedRentalDateTime(selectedRentalDateAndTime: selectedDateTime));
      } else {
        bloc.add(
            SelectedDepartureDateTime(selectedDepartureDateAndTime: selectedDateTime));
      }

      // setState(() {
      //   if (isRental) {
      //     selectedRentalDateTime = selectedDateTime;
      //   } else {
      //     selectedDepartureDateTime = selectedDateTime;
      //   }
      // });
    }
  }
}
