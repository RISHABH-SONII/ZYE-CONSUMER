import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zye/core/config/api_config.dart';
import 'package:zye/core/helpers/database_helper.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_event.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_state.dart';
import 'package:http/http.dart' as http;

class CabBookingBloc extends Bloc<CabBookingEvent, CabBookingState> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  CabBookingBloc() : super(CabBookingState.initial()) {
    on<LoadInitialBookingData>(_onLoadInitialBookingData);
    on<ToggleStop>(_onToggleStop);
    on<PickupLocationSelected>(_onPickupLocationSelected);
    on<DestinationLocationSelected>(_onDestinationLocationSelected);
    on<UpdateMapController>(_onUpdateMapController);
    on<PickupTextChanged>(_onPickupTextChanged);
    on<StopTextChanged>(_onStopTextChanged);
    on<DestinationTextChanged>(_onDestinationTextChanged);
    on<FetchLocationSuggestions>(_onFetchLocationSuggestions);
    on<ClearSuggestions>(_onClearSuggestions);
    on<LocationSuggestionSelected>(_onLocationSuggestionSelected);
    on<ResetBookingForm>(_onResetBookingForm);
  }

  Future<void> _onLoadInitialBookingData(
      LoadInitialBookingData event, Emitter<CabBookingState> emit) async {
    emit(state.copyWith(status: CabBookingStatus.loading));
    try {
      // Load user
      final user = await _databaseHelper.getUser();
      final userName = user?['name'] ?? 'User';

      // Step 1: Check Permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permission permanently denied');
      }

      // Step 2: Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Step 3: Create LatLng from the current position
      final LatLng currentLocation =
          LatLng(position.latitude, position.longitude);

      // Step 4: Create a marker
      final marker = Marker(
        markerId: const MarkerId('current_location'),
        position: currentLocation,
        infoWindow: const InfoWindow(title: 'Your Location'),
      );

      // Step 5: Update State
      emit(state.copyWith(
        status: CabBookingStatus.loaded,
        userName: userName,
        pickupLocation: currentLocation,
        markers: {marker},
      ));
    } catch (e) {
      emit(state.copyWith(
        status: CabBookingStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // Handle Add/Remove stop logic
  void _onToggleStop(ToggleStop event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(
      stopText: state.hasStop ? '' : state.stopText,
      hasStop: !state.hasStop,
      status: state.hasStop
          ? CabBookingStatus.stopRemoved
          : CabBookingStatus.stopAdded,
    ));
  }

  void _onPickupLocationSelected(
      PickupLocationSelected event, Emitter<CabBookingState> emit) {
    final updatedMarkers = Set<Marker>.from(state.markers)
      ..removeWhere((m) => m.markerId.value == 'pickup')
      ..add(Marker(
        markerId: const MarkerId('pickup'),
        position: event.coordinates,
      ));

    emit(state.copyWith(
      pickupText: event.address,
      pickupLocation: event.coordinates,
      markers: updatedMarkers,
      status: CabBookingStatus.loaded,
    ));
  }

  void _onDestinationLocationSelected(
      DestinationLocationSelected event, Emitter<CabBookingState> emit) {
    final updatedMarkers = Set<Marker>.from(state.markers)
      ..removeWhere((m) => m.markerId.value == 'destination')
      ..add(Marker(
        markerId: const MarkerId('destination'),
        position: event.coordinates,
      ));

    emit(state.copyWith(
      destinationText: event.address,
      dropLocation: event.coordinates,
      markers: updatedMarkers,
      status: CabBookingStatus.loaded,
    ));
  }

  void _onUpdateMapController(
      UpdateMapController event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(mapController: event.controller));
  }

  void _onPickupTextChanged(
      PickupTextChanged event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(pickupText: event.value));
  }

  void _onStopTextChanged(
      StopTextChanged event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(stopText: event.value));
  }

  void _onDestinationTextChanged(
      DestinationTextChanged event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(destinationText: event.value));
  }

  void _onFetchLocationSuggestions(
      FetchLocationSuggestions event, Emitter<CabBookingState> emit) async {
    emit(state.copyWith(isLoadingSuggestions: true));
    try {
      final results = await _getSuggestions(event.query);
      emit(state.copyWith(
        suggestions: results,
        isLoadingSuggestions: false,
      ));
    } catch (e) {
      emit(state.copyWith(isLoadingSuggestions: false));
    }
  }

  void _onClearSuggestions(
      ClearSuggestions event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(suggestions: []));
  }

  void _onLocationSuggestionSelected(
      LocationSuggestionSelected event, Emitter<CabBookingState> emit) async {
    final suggestion = event.suggestion;
    final description = suggestion['description'] as String;
    final LatLng? selectedLatLng = await _getLatLngFromAddress(description);

    if (selectedLatLng == null) {
      print("❌ Could not resolve '$description' to coordinates.");
      return;
    }

    final updatedMarkers = Set<Marker>.from(state.markers);

    if (event.fieldType == 'pickup') {
      updatedMarkers
        ..removeWhere((m) => m.markerId.value == 'pickup')
        ..add(Marker(markerId: const MarkerId('pickup'), position: selectedLatLng));

      emit(state.copyWith(
        pickupText: suggestion['description'],
        pickupLocation: selectedLatLng,
        markers: updatedMarkers,
      ));
    } else if (event.fieldType == 'stop') {
      updatedMarkers
        ..removeWhere((m) => m.markerId.value == 'stop')
        ..add(Marker(markerId: const MarkerId('stop'), position: selectedLatLng));

      emit(state.copyWith(
        stopText: suggestion['description'],
        markers: updatedMarkers,
      ));
    } else if (event.fieldType == 'destination') {
      updatedMarkers
        ..removeWhere((m) => m.markerId.value == 'destination')
        ..add(Marker(
            markerId: const MarkerId('destination'), position: selectedLatLng));
      emit(state.copyWith(
        destinationText: suggestion['description'],
        dropLocation: selectedLatLng,
        markers: updatedMarkers,
      ));
    }
    // Clear suggestions after selection
    emit(state.copyWith(suggestions: []));
  }

  void _onResetBookingForm(
      ResetBookingForm event, Emitter<CabBookingState> emit) {
    emit(CabBookingState.initial());
  }

  Future<List<Map<String, dynamic>>> _getSuggestions(String query) async {
    if (query.isEmpty || ApiConfig.googlePlacesApiKey == 'YOUR_GOOGLE_PLACES_API_KEY_HERE') {
      return [];
    }

    try {
      final location = state.pickupLocation ?? const LatLng(22.7196, 75.8577);
      // Use Google Places Autocomplete API
      final String url =
          'https://maps.googleapis.com/maps/api/place/autocomplete/json'
          '?input=${Uri.encodeComponent(query)}'
          '&location=${location.latitude},${location.longitude}'
          '&radius=50000' // 50km radius from current location
          '&components=country:in' // Restrict to India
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

  Future<LatLng?> _getLatLngFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        print("Resolved from address '$address' -> ${loc.latitude}, ${loc.longitude}");
        return LatLng(loc.latitude, loc.longitude);
      }
    } catch (e) {
      print("Error resolving address to coordinates: $e");
    }
    return null;
  }
}
