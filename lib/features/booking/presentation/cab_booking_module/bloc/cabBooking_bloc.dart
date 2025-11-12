import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zye/core/constants/api_endpoints.dart';
import 'package:zye/core/helpers/database_helper.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_event.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/bloc/cabBooking_state.dart';
import 'package:zye/features/booking/presentation/helper/helper.dart';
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
    on<ToggleBookingType>(_onToggleBookingType);
    on<SelectRideType>(_onSelectRideType);
    on<SelectedTime>(_onSelectedTime);
    on<SelectedRentalPackage>(_onSelectedRentalPackage);
    on<SelectedRentalDateTime>(_onSelectedRentalDateTime);
    on<SelectedDepartureDateTime>(_onSelectedDepartureDateTime);
    on<SelectedTripType>(_onSelectedTripType);
    on<EstimateFairAndAvailableVehicles>(_onEstimateFairAndAvailableVehicles);
    on<SelectedVehicle>(_onSelectedVehicle);
    on<SetShowAllVehicleFlag>(_onSetShowAllVehicleFlag);
    on<CancelRide>(_onCancelRide);
    on<AttemptBooking>(_onAttemptBooking);
    on<ResetBookingForm>(_onResetBookingForm);
    on<ClearLocationInputs>(_onClearLocationInputs);
    on<ExchangeLocations>(_onExchangeLocations);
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

      print(
          "CurrentLocation set on marker ::: ${currentLocation.latitude} ${currentLocation.longitude}");

      List<Placemark> placemarks = await placemarkFromCoordinates(
        currentLocation.latitude,
        currentLocation.longitude,
      );

      String address = '';
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;

        // Choose most relevant parts and filter duplicates or unwanted words
        final parts = [
          place.name,
          place.subLocality,
          place.locality,
          place.administrativeArea,
          place.postalCode,
          place.country,
        ];

        // Remove null, empty, and repeated values
        final filtered = <String>[];
        for (final part in parts) {
          if (part != null &&
              part.trim().isNotEmpty &&
              !filtered.contains(part.trim())) {
            filtered.add(part.trim());
          }
        }
        address = parts.join(', ');
      }

      print("Resolved Address: $address");

      // Step 5: Create a marker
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
        pickupText: address,
        destinationText: '',
        dropLocation: null,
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
      final results = await Helper.getSuggestions(event.query);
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
    final LatLng? selectedLatLng =
        await Helper.getLatLngFromAddress(description);

    if (selectedLatLng == null) {
      print("❌ Could not resolve '$description' to coordinates.");
      return;
    }

    final updatedMarkers = Set<Marker>.from(state.markers);

    if (event.fieldType == 'pickup') {
      updatedMarkers
        ..removeWhere((m) => m.markerId.value == 'current_location')
        ..removeWhere((m) => m.markerId.value == 'pickup')
        ..add(
          Marker(
            markerId: const MarkerId('pickup'),
            position: selectedLatLng,
            infoWindow: const InfoWindow(
              title: 'Pickup Location',
            ),
          ),
        );

      emit(state.copyWith(
        pickupText: suggestion['description'],
        pickupLocation: selectedLatLng,
        markers: updatedMarkers,
      ));

      // 👇 Move camera smoothly to new pickup position
      if (state.mapController != null) {
        state.mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(selectedLatLng, 15),
        );
      }

      if (state.pickupLocation != null && state.dropLocation != null) {
        add(EstimateFairAndAvailableVehicles(
            state.pickupLocation, state.dropLocation));
      }
    } else if (event.fieldType == 'stop') {
      updatedMarkers
        ..removeWhere((m) => m.markerId.value == 'stop')
        ..add(
            Marker(markerId: const MarkerId('stop'), position: selectedLatLng));

      emit(state.copyWith(
        stopText: suggestion['description'],
        stopLocation: selectedLatLng,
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

      if (state.pickupLocation != null && state.dropLocation != null) {
        add(EstimateFairAndAvailableVehicles(
            state.pickupLocation, state.dropLocation));
      }
    }

    // Clear suggestions after selection
    emit(state.copyWith(suggestions: []));
  }

  void _onToggleBookingType(
      ToggleBookingType event, Emitter<CabBookingState> emit) {
    final isForSomeone = !state.isBookingForSomeone;
    emit(state.copyWith(
      bookingType: isForSomeone ? 'Someone else' : 'Book for self',
      isBookingForSomeone: isForSomeone,
    ));
  }

  void _onSelectRideType(SelectRideType event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(selectedRideType: event.rideType));
  }

  void _onSelectedTime(SelectedTime event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(selectedTimeOption: event.selectedTimeOption));
    print("Selected Time Options ::: ${state.selectedTimeOption}");
  }

  void _onSelectedRentalPackage(
      SelectedRentalPackage event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(selectedRentalPackage: event.packageDescription));
  }

  void _onSelectedRentalDateTime(
      SelectedRentalDateTime event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(
        selectedRentalDateTime: event.selectedRentalDateAndTime));
  }

  void _onSelectedDepartureDateTime(
      SelectedDepartureDateTime event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(
        selectedDepartureDateTime: event.selectedDepartureDateAndTime));
  }

  void _onSelectedTripType(
      SelectedTripType event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(selectedTripType: event.selectedTripType));
  }

  void _onEstimateFairAndAvailableVehicles(
      EstimateFairAndAvailableVehicles event,
      Emitter<CabBookingState> emit) async {
    print("PickUp LatLng for estimate fair api :: ${event.pickUpLatLng}");
    print("DropOff LatLng for estimate fair api :: ${event.dropOffLatLng}");
    try {
      emit(state.copyWith(
          searchingCab: true, fetchedVehicles: [], errorMessage: null));
      final requestBody = jsonEncode({
        "pickupLocation": {
          "latitude": event.pickUpLatLng!.latitude,
          "longitude": event.pickUpLatLng!.longitude
        },
        "dropoffLocation": {
          "latitude": event.dropOffLatLng!.latitude,
          "longitude": event.dropOffLatLng!.longitude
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
        List<Map<String, dynamic>> availableVehiclesDetails = [];
        if (decoded is List) {
          availableVehiclesDetails = decoded
              .map((e) => Map<String, dynamic>.from(e))
              .map((item) => {
                    ...item,
                    'vehicleType': item['vehicleType'] != null
                        ? item['vehicleType'][0].toUpperCase() +
                            item['vehicleType'].substring(1).toLowerCase()
                        : '',
                  })
              .toList();
          emit(state.copyWith(
              searchingCab: false, fetchedVehicles: availableVehiclesDetails));
        } else if (decoded is Map && decoded.containsKey('vehicles')) {
          availableVehiclesDetails = (decoded['vehicles'] as List)
              .map((e) => Map<String, dynamic>.from(e))
              .map((item) => {
                    ...item,
                    'vehicleType': item['vehicleType'] != null
                        ? item['vehicleType'][0].toUpperCase() +
                            item['vehicleType'].substring(1).toLowerCase()
                        : '',
                  })
              .toList();
          emit(state.copyWith(
              searchingCab: false, fetchedVehicles: availableVehiclesDetails));
        } else {
          emit(state.copyWith(
              status: CabBookingStatus.error,
              searchingCab: false,
              errorMessage: 'Unexpected Json Structure: $decoded',
              fetchedVehicles: []));
        }
      } else {
        print("Failed to load vehicles. Status code: ${response.statusCode}");
        emit(state.copyWith(
            status: CabBookingStatus.error,
            searchingCab: false,
            errorMessage: 'Something went wrong',
            fetchedVehicles: []));
      }
    } catch (e) {
      emit(state.copyWith(
          status: CabBookingStatus.error,
          errorMessage: e.toString(),
          fetchedVehicles: []));
    }
  }

  void _onSelectedVehicle(
      SelectedVehicle event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(selectedVehicle: event.selectedVehicle));
  }

  void _onSetShowAllVehicleFlag(
      SetShowAllVehicleFlag event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(
      showAllVehicles: !state.showAllVehicles,
    ));
  }

  void _onCancelRide(CancelRide event, Emitter<CabBookingState> emit) {
    emit(state.copyWith(
        isRideBooked: event.isRideBooked,
        selectedVehicle: event.selectedVehicle));
  }

  void _onAttemptBooking(
      AttemptBooking event, Emitter<CabBookingState> emit) async {
    if (event.pickupLatLng == null &&
        event.dropoffLatLng == null &&
        event.pickupAddress == '' &&
        event.dropoffAddress == '') {
      emit(state.copyWith(
        errorMessage: 'Please fill the location inputs properly',
        status: CabBookingStatus.error,
      ));
      return;
    }
    try {
      final user = await _databaseHelper.getCurrentUser();
      final requestBody = jsonEncode(
        {
          "userId": user?["registration_code"],
          "pickupLocation": {
            "latitude": event.pickupLatLng!.latitude,
            "longitude": event.pickupLatLng!.longitude,
            "address": event.pickupAddress
          },
          "dropoffLocation": {
            "latitude": event.dropoffLatLng!.latitude,
            "longitude": event.dropoffLatLng!.longitude,
            "address": event.dropoffAddress
          },
          "estimatedArrivalTime": "",
          "vehicleType": event.selectedVehicleDetails["vehicleType"]
              .toString()
              .toUpperCase(),
          "ac": event.selectedVehicleDetails["ac"]
        },
      );

      final token = await _databaseHelper.getAuthToken();
      final response = await http.post(Uri.parse(ApiEndpoints.cabBooking),
          headers: {
            'Content-Type': 'application/json',
            'Accept-Language': user?['language'] ?? 'en',
            'Authorization': "Bearer ${token.toString()}",
            'Accept': "application/json",
          },
          body: requestBody);

      print("Response code of attempt booking ::: ${response.statusCode}");
      print("Response body of attempt booking ::: ${response.body}");
      if (response.statusCode == 202) {
        emit(state.copyWith(isRideBooked: true));
      } else {
        emit(state.copyWith(
            isRideBooked: false,
            status: CabBookingStatus.error,
            errorMessage: response.body));
      }
    } catch (e) {
      emit(state.copyWith(
          isRideBooked: false,
          errorMessage: e.toString(),
          status: CabBookingStatus.error));
    }
  }

  void _onClearLocationInputs(
      ClearLocationInputs event, Emitter<CabBookingState> emit) {
    if (event.fieldType == 'pickup') {
      emit(state.copyWith(
          pickupLocation: event.clearLatLng, pickupText: event.clearText));
    } else if (event.fieldType == 'stop') {
      emit(state.copyWith(
          stopLocation: event.clearLatLng, stopText: event.clearText));
    } else if (event.fieldType == 'destination') {
      emit(state.copyWith(
          dropLocation: event.clearLatLng, destinationText: event.clearText));
    }
  }

  void _onExchangeLocations(
      ExchangeLocations event, Emitter<CabBookingState> emit) {
    final updatedMarkers = Set<Marker>.from(state.markers);
      updatedMarkers
        ..removeWhere((m) => m.markerId.value == 'pickup')
        ..add(
          Marker(
            markerId: const MarkerId('pickup'),
            position: event.dropoffLatLng,
            infoWindow: const InfoWindow(
              title: 'Pickup Location',
            ),
          ),
        );

      // 👇 Move camera smoothly to new pickup position
      if (state.mapController != null) {
        state.mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(event.dropoffLatLng, 15),
        );
      }

    emit(state.copyWith(
      pickupText: event.dropoffText,
      pickupLocation: event.dropoffLatLng,
      destinationText: event.pickupText,
      dropLocation: event.pickupLatLng,
      markers: updatedMarkers,
      isSwapped: !event.isSwapped
    ));
  }

  void _onResetBookingForm(
      ResetBookingForm event, Emitter<CabBookingState> emit) {
    emit(CabBookingState.initial());
  }
}
