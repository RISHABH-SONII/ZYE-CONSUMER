import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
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

  // static void showDateTimePicker({
  //   required BuildContext context,
  //   required bool isRental,
  //   required CabBookingState state,
  // }) async {
  //
  //   final bloc = context.read<CabBookingBloc>();
  //
  //   final DateTime? selectedDateTime = await showScrollableDateTimePicker(
  //     context: context,
  //     initialDateTime: isRental
  //         ? state.selectedRentalDateTime
  //         : state.selectedDepartureDateTime,
  //     firstDate: DateTime.now(),
  //     lastDate: DateTime.now().add(const Duration(days: 365)),
  //     title:
  //         isRental ? AppStrings.selectDateAndTime : AppStrings.selectDeparture,
  //     primaryColor: const Color(0xFF167489),
  //   );
  //
  //   if (selectedDateTime != null) {
  //     if(isRental){
  //       bloc.add(
  //           SelectedRentalDateTime(selectedRentalDateAndTime: selectedDateTime));
  //     } else {
  //       bloc.add(
  //           SelectedDepartureDateTime(selectedDepartureDateAndTime: selectedDateTime));
  //     }
  //
  //     // setState(() {
  //     //   if (isRental) {
  //     //     selectedRentalDateTime = selectedDateTime;
  //     //   } else {
  //     //     selectedDepartureDateTime = selectedDateTime;
  //     //   }
  //     // });
  //   }
  // }

  static String formatLocationText(String fullAddress) {
    // Extract just the city name from the full address
    // This is a simple implementation - you might need to adjust based on your address format
    final parts = fullAddress.split(',');
    return parts.isNotEmpty ? parts[0].trim() : fullAddress;
  }

  static Future<RouteResult> buildRoutePolyline(
      LatLng start,
      LatLng end,
      ) async {

    const apiKey = ApiConfig.googleMapsApiKey;

    print("Pickup LatLng :- ${start.latitude}, ${start.longitude}");
    print("Dropoff LatLng :- ${end.latitude}, ${end.longitude}");

    const url = "https://routes.googleapis.com/directions/v2:computeRoutes";

    final body = {
      "origin": {
        "location": {
          "latLng": {
            "latitude": start.latitude,
            "longitude": start.longitude
          }
        }
      },
      "destination": {
        "location": {
          "latLng": {
            "latitude": end.latitude,
            "longitude": end.longitude
          }
        }
      },
      "travelMode": "DRIVE",
    "polylineQuality": "HIGH_QUALITY"
    };

    final response = await http.post(
      Uri.parse(url),
      headers: {
        "Content-Type": "application/json",
        "X-Goog-Api-Key": apiKey,
        "X-Goog-FieldMask": "routes.polyline.encodedPolyline"
      },
      body: jsonEncode(body),
    );

    print("Route API Response: ${response.body}");

    if (response.statusCode != 200) {
      print("Failed to fetch route: ${response.body}");
      return RouteResult(polylines: {}, markers: {});
    }

    final data = jsonDecode(response.body);

    if (data["routes"] == null || data["routes"].isEmpty) {
      print("No routes found");
      return RouteResult(polylines: {}, markers: {});
    }

    final encoded = data["routes"][0]["polyline"]["encodedPolyline"];

    final decodedPoints = decodePolyline(encoded);

    /// CREATE MARKERS
    final startMarker = Marker(
      markerId: const MarkerId("route_start"),
      position: start,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
    );

    final endMarker = Marker(
      markerId: const MarkerId("route_end"),
      position: end,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
    );

    /// CREATE POLYLINE
    final routePolyline = Polyline(
      polylineId: const PolylineId("route_polyline"),
      points: decodedPoints,
      color: const Color(0xFF0A5172),
      width: 6,
      geodesic: true,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
    );

    return RouteResult(
      polylines: {routePolyline},
      markers: {startMarker, endMarker},
    );
    // return {
    //   Polyline(
    //     polylineId: const PolylineId("route_polyline"),
    //     points: decodedPoints,
    //     color: const Color(0xFF0A5172),
    //     width: 6,
    //     geodesic: true,
    //     startCap: Cap.roundCap,
    //     endCap: Cap.roundCap,
    //   )
    // };
  }


  static List<LatLng> decodePolyline(String encoded) {
    List<LatLng> polyline = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;

      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);

      int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      polyline.add(LatLng(lat / 1e5, lng / 1e5));
    }

    return polyline;
  }

  static LatLngBounds createBoundsFromLatLng(LatLng p1, LatLng p2) {
    double southWestLat = p1.latitude < p2.latitude ? p1.latitude : p2.latitude;
    double southWestLng = p1.longitude < p2.longitude ? p1.longitude : p2.longitude;
    double northEastLat = p1.latitude > p2.latitude ? p1.latitude : p2.latitude;
    double northEastLng = p1.longitude > p2.longitude ? p1.longitude : p2.longitude;

    return LatLngBounds(
      southwest: LatLng(southWestLat, southWestLng),
      northeast: LatLng(northEastLat, northEastLng),
    );
  }


  
}

class RouteResult {
  final Set<Polyline> polylines;
  final Set<Marker> markers;

  RouteResult({
    required this.polylines,
    required this.markers,
  });
}