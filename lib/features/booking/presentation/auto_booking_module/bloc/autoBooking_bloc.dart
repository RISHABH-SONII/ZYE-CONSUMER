import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zye/core/constants/api_endpoints.dart';
import 'package:zye/core/helpers/database_helper.dart';
import 'package:zye/features/booking/presentation/auto_booking_module/bloc/autoBooking_event.dart';
import 'package:zye/features/booking/presentation/auto_booking_module/bloc/autoBooking_state.dart';
import 'package:zye/features/booking/presentation/auto_booking_module/model/assignment_model_auto.dart';
import 'package:zye/features/booking/presentation/helper/helper.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import '../../../../../core/helpers/shared_preference_helper.dart';

class AutoBookingBloc extends Bloc<AutoBookingEvent, AutoBookingState> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  AutoBookingBloc() : super(AutoBookingState.initial()) {
    on<LoadInitialBookingData>(_onLoadInitialBookingData);
    on<ToggleStop>(_onToggleStop);
    // on<PickupLocationSelected>(_onPickupLocationSelected);
    // on<DestinationLocationSelected>(_onDestinationLocationSelected);
    on<UpdateMapController>(_onUpdateMapController);
    on<PickupTextChanged>(_onPickupTextChanged);
    on<StopTextChanged>(_onStopTextChanged);
    on<DestinationTextChanged>(_onDestinationTextChanged);
    on<FetchLocationSuggestions>(_onFetchLocationSuggestions);
    on<ClearSuggestions>(_onClearSuggestions);
    on<LocationSuggestionSelected>(_onLocationSuggestionSelected);
    on<ToggleBookingType>(_onToggleBookingType);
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
    on<RideSearchCancelled>(_onRideSearchCancelled);
    on<ResumeRideStatusPolling>(_onResumeRideStatusPolling);
    on<FetchStatusNotification>(_onFetchRideStatusOneTime);
  }

  Future<void> _onLoadInitialBookingData(
      LoadInitialBookingData event, Emitter<AutoBookingState> emit) async {
    emit(state.copyWith(status: AutoBookingStatus.loading));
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
        status: AutoBookingStatus.loaded,
        userName: userName,
        pickupLocation: currentLocation,
        pickupText: address,
        destinationText: '',
        dropLocation: null,
        markers: {marker},
      ));
    } catch (e) {
      emit(state.copyWith(
        status: AutoBookingStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  // Handle Add/Remove stop logic
  void _onToggleStop(ToggleStop event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(
      stopText: state.hasStop ? '' : state.stopText,
      hasStop: !state.hasStop,
      status: state.hasStop
          ? AutoBookingStatus.stopRemoved
          : AutoBookingStatus.stopAdded,
    ));
  }

  void _onUpdateMapController(
      UpdateMapController event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(mapController: event.controller));
  }

  void _onPickupTextChanged(
      PickupTextChanged event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(pickupText: event.value));
  }

  void _onStopTextChanged(
      StopTextChanged event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(stopText: event.value));
  }

  void _onDestinationTextChanged(
      DestinationTextChanged event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(destinationText: event.value));
  }

  Completer<List<Map<String, dynamic>>>? suggestionsCompleter;

  void _onFetchLocationSuggestions(
      FetchLocationSuggestions event, Emitter<AutoBookingState> emit) async {
    suggestionsCompleter = Completer();
    emit(state.copyWith(isLoadingSuggestions: true));
    try {
      final results = await Helper.getSuggestions(event.query);
      emit(state.copyWith(
        suggestions: results,
        isLoadingSuggestions: false,
      ));
      suggestionsCompleter?.complete(results);
    } catch (e) {
      emit(state.copyWith(isLoadingSuggestions: false));
    }
  }

  void _onClearSuggestions(
      ClearSuggestions event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(suggestions: []));
  }

  Set<Marker> _removeCurrentLocation(Set<Marker> markers) {
    const idsToRemove = {
      'current_location',
      'route_start',
      'route_end',
    };

    return markers
        .where((m) => !idsToRemove.contains(m.markerId.value))
        .toSet();
  }

  void _onLocationSuggestionSelected(
      LocationSuggestionSelected event, Emitter<AutoBookingState> emit) async {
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
        ..add(
          Marker(
            markerId: const MarkerId('current_location'),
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
      emit(state.copyWith(
        stopText: suggestion['description'],
        stopLocation: selectedLatLng,
      ));
    } else if (event.fieldType == 'destination') {
      final routeResult = await Helper.buildRoutePolyline(
        state.pickupLocation!,
        selectedLatLng,
      );

      // Zoom camera to fit polyline
      final bounds = Helper.createBoundsFromLatLng(
        state.pickupLocation!,
        selectedLatLng,
      );

      final controller = state.mapController;

      if (controller != null) {
        await Future.delayed(const Duration(
            milliseconds: 200)); // Wait for map to render polyline
        controller.animateCamera(
          CameraUpdate.newLatLngBounds(bounds, 90), // padding around edges
        );
      }
      emit(state.copyWith(
        destinationText: suggestion['description'],
        dropLocation: selectedLatLng,
        polylines: routeResult.polylines,
        markers: {
          ..._removeCurrentLocation(state.markers),
          ...routeResult.markers, // add start + end markers
        },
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
      ToggleBookingType event, Emitter<AutoBookingState> emit) {
    final isForSomeone = !state.isBookingForSomeone;
    emit(state.copyWith(
      bookingType: isForSomeone ? 'Someone else' : 'Book for self',
      isBookingForSomeone: isForSomeone,
    ));
  }

  void _onSelectedTime(SelectedTime event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(selectedTimeOption: event.selectedTimeOption));
    print("Selected Time Options ::: ${state.selectedTimeOption}");
  }

  void _onSelectedRentalPackage(
      SelectedRentalPackage event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(selectedRentalPackage: event.packageDescription));
  }

  void _onSelectedRentalDateTime(
      SelectedRentalDateTime event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(
        selectedRentalDateTime: event.selectedRentalDateAndTime));
  }

  void _onSelectedDepartureDateTime(
      SelectedDepartureDateTime event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(
        selectedDepartureDateTime: event.selectedDepartureDateAndTime));
  }

  void _onSelectedTripType(
      SelectedTripType event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(selectedTripType: event.selectedTripType));
  }

  void _onEstimateFairAndAvailableVehicles(
      EstimateFairAndAvailableVehicles event,
      Emitter<AutoBookingState> emit) async {
    print("PickUp LatLng for estimate fair api :: ${event.pickUpLatLng}");
    print("DropOff LatLng for estimate fair api :: ${event.dropOffLatLng}");
    try {
      emit(state.copyWith(
          selectVehicleTypeLoader: true,
          fetchedVehicles: [],
          errorMessage: null));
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
        Uri.parse(ApiEndpoints.estimateFareAndGetAuto),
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
              selectVehicleTypeLoader: false,
              fetchedVehicles: availableVehiclesDetails));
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
              selectVehicleTypeLoader: false,
              fetchedVehicles: availableVehiclesDetails));
        } else {
          emit(state.copyWith(
              status: AutoBookingStatus.error,
              selectVehicleTypeLoader: false,
              errorMessage: 'Unexpected Json Structure: $decoded',
              fetchedVehicles: []));
        }
      } else {
        print("Failed to load vehicles. Status code: ${response.statusCode}");
        emit(state.copyWith(
            status: AutoBookingStatus.error,
            selectVehicleTypeLoader: false,
            errorMessage: 'Something went wrong',
            fetchedVehicles: []));
      }
    } catch (e) {
      emit(state.copyWith(
          status: AutoBookingStatus.error,
          errorMessage: e.toString(),
          fetchedVehicles: []));
    }
  }

  void _onSelectedVehicle(
      SelectedVehicle event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(selectedVehicle: event.selectedVehicle));
    HapticFeedback.vibrate();
  }

  void _onSetShowAllVehicleFlag(
      SetShowAllVehicleFlag event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(
      showAllVehicles: !state.showAllVehicles,
    ));
  }

  void _onCancelRide(CancelRide event, Emitter<AutoBookingState> emit) {
    emit(state.copyWith(
        isRideBooked: event.isRideBooked,
        selectedVehicle: event.selectedVehicle));
  }

  void _onAttemptBooking(
      AttemptBooking event, Emitter<AutoBookingState> emit) async {
    final pickupAddress = event.pickupAddress ?? '';
    final dropoffAddress = event.dropoffAddress ?? '';

    print("Pickup Drop Address : ${pickupAddress} _ ${dropoffAddress}");

    if (event.pickupLatLng == null &&
        event.dropoffLatLng == null &&
        pickupAddress.isEmpty &&
        dropoffAddress.isEmpty) {
      emit(state.copyWith(
        rideFlowStatus: RideFlowStatus.idle,
        errorMessage: 'Please fill the location inputs properly',
        status: AutoBookingStatus.error,
      ));
      return;
    }

    // Start booking
    emit(
      state.copyWith(
        rideFlowStatus: RideFlowStatus.creatingRequest,
        errorMessage: null,
      ),
    );

    try {
      final user = await _databaseHelper.getCurrentUser();
      final token = await _databaseHelper.getAuthToken();

      final typeVehicle =
          event.selectedVehicleDetails['vehicleType'].toString().toUpperCase();
      print("Case of vehicle type text :: $typeVehicle");

      final requestBody = jsonEncode(
        {
          "userPhoneNumber": user?["phone_number"],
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
          // "rideType": "",
          "vehicleType": event.selectedVehicleDetails["vehicleType"]
              .toString()
              .toUpperCase()
        },
      );

      final response = await http.post(Uri.parse(ApiEndpoints.autoBooking),
          headers: {
            'Content-Type': 'application/json',
            // 'Accept-Language': user?['language'] ?? 'en',
            'Authorization': "Bearer ${token.toString()}",
            'Accept': "application/json",
          },
          body: requestBody);

      print("Response code of attempt booking ::: ${response.statusCode}");
      print("Response body of attempt booking ::: ${response.body}");

      if (response.statusCode == 202) {
        // Generate polyline route
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final rideId = decoded['rideId'] as String;
        if (rideId.isNotEmpty) {
          await SharedPrefHelper.clearAutoBookingTime();
          await SharedPrefHelper.clearAutoRideId();
          await SharedPrefHelper.saveAutoRideId(rideId);
          final now = DateTime.now().millisecondsSinceEpoch; // EPOCH VALUE
          await SharedPrefHelper.saveAutoBookingTime(now);
          print("In state format :- ${state.pickupLocation}");
          await SharedPrefHelper.saveAutoPickupLatLng(event.pickupLatLng!);
          await SharedPrefHelper.saveAutoPickupAddress(event.pickupAddress!);
          await SharedPrefHelper.saveAutoDropLatLng(event.dropoffLatLng!);
          await SharedPrefHelper.saveAutoDropAddress(event.dropoffAddress!);
          await SharedPrefHelper.saveSelectedAutoVehicle(event.selectedVehicleDetails["vehicleType"]!.toString());
        }
        // final initialStatus = (decoded['status'] as String?) ?? '';

        emit(
          state.copyWith(
            rideId: rideId,
            isRideBooked: true,
            rideFlowStatus: RideFlowStatus.searchingDriver,
            rideStatusPollAttempts: 0,
          ),
        );

        await pollRideStatus(rideId, emit);
      } else {
        emit(
          state.copyWith(
            rideFlowStatus: RideFlowStatus.failed,
            isRideBooked: false,
            status: AutoBookingStatus.error,
            errorMessage: response.body,
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          rideFlowStatus: RideFlowStatus.failed,
          isRideBooked: false,
          status: AutoBookingStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> pollRideStatus(
    String rideId,
    Emitter<AutoBookingState> emit,
  ) async {
    const interval = Duration(seconds: 10);
    const maxAttempts = 18;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (state.rideId != rideId ||
          state.rideFlowStatus != RideFlowStatus.searchingDriver) {
        return;
      }
      final token = await _databaseHelper.getAuthToken();
      final response = await http.get(
        Uri.parse(ApiEndpoints.getAutoRideStatus(rideId)),
        headers: {
          'Authorization': "Bearer ${token.toString()}",
          'Accept': "application/json",
          'X-Request-Id': "trace-12345",
        },
      );

      print(
          "getAutoRideStatus attempt #$attempt :: code ${response.statusCode}");
      print("getAutoRideStatus body :: ${response.body}");

      if (response.statusCode != 200) {
        emit(
          state.copyWith(
            rideFlowStatus: RideFlowStatus.failed,
            isRideBooked: false,
            status: AutoBookingStatus.error,
            errorMessage:
                'Failed to get auto ride status. Code: ${response.statusCode}',
          ),
        );
        return;
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final statusField = decoded['status'];

      // Case 1: simple string (e.g. "SEARCHING")
      if (statusField is String) {
        final status = statusField.toUpperCase();
        if (status == 'SEARCHING') {
          emit(
            state.copyWith(
              rideFlowStatus: RideFlowStatus.searchingDriver,
              rideStatusPollAttempts: attempt + 1,
            ),
          );
          await Future.delayed(interval);
          continue;
        } else if (status == 'EXPIRED') {
          print("Auto Ride status expired (string response)");
          emit(
            state.copyWith(
              rideFlowStatus: RideFlowStatus.idle,
              isRideBooked: false,
              errorMessage: 'Ride request expired. Please try again.',
            ),
          );
          return; // stop polling
        } else {
          // Unknown string, treat as failure for now
          emit(
            state.copyWith(
              rideFlowStatus: RideFlowStatus.failed,
              isRideBooked: false,
              errorMessage: 'Unexpected ride status: $statusField',
            ),
          );
          return;
        }
      }

      // Case 2: object with nested status and maybe details
      if (statusField is Map<String, dynamic>) {
        final assignmentStatus = AssignmentStatus.fromJson(statusField);

        final nestedStatus = (assignmentStatus.status ?? '').toUpperCase();

        print(
          'Nested status: $nestedStatus, '
          'assignedTo: ${assignmentStatus.assignedTo}, '
          'otp: ${assignmentStatus.otp}',
        );

        // final nestedStatus =
        //     (statusField['status'] as String?)?.toUpperCase() ?? '';

        final lastChecked = statusField['lastChecked'];
        final attemptsFromServer = statusField['attempts'];

        print(
            'Nested status: $nestedStatus, attempts: $attemptsFromServer, lastChecked: $lastChecked');

        if (nestedStatus == 'PENDING') {
          emit(
            state.copyWith(
              rideFlowStatus: RideFlowStatus.searchingDriver,
              rideStatusPollAttempts: attempt + 1,
            ),
          );
          await Future.delayed(interval);
          continue;
        }

        if (nestedStatus == 'NO_DRIVERS_FOUND') {
          emit(
            state.copyWith(
              rideFlowStatus: RideFlowStatus.noDriversFound,
              isRideBooked: false,
              assignmentStatus: assignmentStatus, // optional
            ),
          );
          return; // stop polling
        }

        if (nestedStatus == 'ASSIGNED') {
          // At this point `assignmentStatus.driver` is already parsed
          emit(
            state.copyWith(
              rideFlowStatus: RideFlowStatus.driverAssigned,
              isRideBooked: true,
              assignmentStatus:
                  assignmentStatus, // <-- store full model in state
            ),
          );
          return;
        }

        // If backend adds more statuses later, you can extend here.
        emit(
          state.copyWith(
            rideFlowStatus: RideFlowStatus.failed,
            isRideBooked: false,
            errorMessage: 'Unhandled nested status: $nestedStatus',
            assignmentStatus: assignmentStatus,
          ),
        );
        return;
      }
    }
    // Timeout after 3 minutes
    emit(
      state.copyWith(
        rideFlowStatus: RideFlowStatus.noDriversFound,
        isRideBooked: false,
        errorMessage: 'No drivers found within 3 minutes.',
      ),
    );
  }

  Future<void> _onFetchRideStatusOneTime(
      FetchStatusNotification event,
      Emitter<AutoBookingState> emit,
      ) async
  {
    final payloadData = event.data;
    final rideId = payloadData["rideId"] ?? '';

    if (state.rideId != rideId ||
        state.rideFlowStatus != RideFlowStatus.searchingDriver) {
      return;
    }

    final token = await _databaseHelper.getAuthToken();

    final response = await http.get(
      Uri.parse(ApiEndpoints.getAutoRideStatus(rideId)),
      headers: {
        'Authorization': "Bearer $token",
        'Accept': "application/json",
        'X-Request-Id': "trace-12345",
      },
    );

    print("getAutoRideStatus code: ${response.statusCode}");
    print("getAutoRideStatus body: ${response.body}");

    if (response.statusCode != 200) {
      emit(
        state.copyWith(
          rideFlowStatus: RideFlowStatus.failed,
          isRideBooked: false,
          status: AutoBookingStatus.error,
          errorMessage: 'Failed to get ride status. Code: ${response.statusCode}',
        ),
      );
      return;
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final statusField = decoded['status'];

    // ----------- CASE 1: status is a STRING -----------
    if (statusField is String) {
      final status = statusField.toUpperCase();

      if (status == 'SEARCHING') {
        emit(
          state.copyWith(
            rideFlowStatus: RideFlowStatus.searchingDriver,
          ),
        );
        return;
      }

      if (status == 'EXPIRED') {
        emit(
          state.copyWith(
            rideFlowStatus: RideFlowStatus.idle,
            isRideBooked: false,
            errorMessage: 'Ride request expired. Please try again.',
          ),
        );
        return;
      }

      // Unknown string status
      emit(
        state.copyWith(
          rideFlowStatus: RideFlowStatus.failed,
          isRideBooked: false,
          errorMessage: 'Unexpected ride status: $statusField',
        ),
      );
      return;
    }

    // ----------- CASE 2: status is an OBJECT -----------
    if (statusField is Map<String, dynamic>) {
      final assignmentStatus = AssignmentStatus.fromJson(statusField);
      final nestedStatus = (assignmentStatus.status ?? '').toUpperCase();

      print("Nested status: $nestedStatus | assignedTo: ${assignmentStatus.assignedTo}");

      if (nestedStatus == 'PENDING') {
        emit(
          state.copyWith(
            rideFlowStatus: RideFlowStatus.searchingDriver,
          ),
        );
        return;
      }

      if (nestedStatus == 'NO_DRIVERS_FOUND') {
        emit(
          state.copyWith(
            rideFlowStatus: RideFlowStatus.noDriversFound,
            isRideBooked: false,
            assignmentStatus: assignmentStatus,
          ),
        );
        return;
      }

      if (nestedStatus == 'ASSIGNED') {
        emit(
          state.copyWith(
            rideFlowStatus: RideFlowStatus.driverAssigned,
            isRideBooked: true,
            assignmentStatus: assignmentStatus,
          ),
        );
        return;
      }

      // fallback for unhandled statuses
      emit(
        state.copyWith(
          rideFlowStatus: RideFlowStatus.failed,
          isRideBooked: false,
          errorMessage: 'Unhandled nested status: $nestedStatus',
          assignmentStatus: assignmentStatus,
        ),
      );
      return;
    }

    // ----------- Catch-all fallback -----------
    emit(
      state.copyWith(
        rideFlowStatus: RideFlowStatus.failed,
        isRideBooked: false,
        errorMessage: 'Invalid status format from server.',
      ),
    );
  }

  void _onRideSearchCancelled(
    RideSearchCancelled event,
    Emitter<AutoBookingState> emit,
  ) async {
    try {
      final token = await _databaseHelper.getAuthToken();
      final response = await http.post(
        Uri.parse(ApiEndpoints.cancelAutoRide(event.rideId)),
        headers: {
          'Authorization': "Bearer ${token.toString()}",
          'Accept': "application/json",
        },
      );

      final decodedResponse = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          decodedResponse['status'] == 'Ride cancelled successfully') {
        print('${decodedResponse['status']}');
        await SharedPrefHelper.clearAutoBookingTime();
        await SharedPrefHelper.clearAutoRideId();
        emit(AutoBookingState.initial());
        add(LoadInitialBookingData());
      }
    } catch (e) {
      print("Failed to cancel auto ride request, Error: ${e.toString()}");
      emit(
        state.copyWith(
          rideFlowStatus: RideFlowStatus.failed,
          isRideBooked: false,
          status: AutoBookingStatus.error,
          errorMessage: 'Failed to cancel ride request',
        ),
      );
    }
  }

  void _onClearLocationInputs(
      ClearLocationInputs event, Emitter<AutoBookingState> emit) {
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
      ExchangeLocations event, Emitter<AutoBookingState> emit) async {
    // Generate new polyline for the swapped locations
    final routeResult = await Helper.buildRoutePolyline(
      event.dropoffLatLng, // New pickup becomes old dropoff
      event.pickupLatLng, // New dropoff becomes old pickup
    );

    // Zoom camera to fit the new polyline
    final bounds = Helper.createBoundsFromLatLng(
      event.dropoffLatLng,
      event.pickupLatLng,
    );

    final controller = state.mapController;

    if (controller != null) {
      await Future.delayed(
          const Duration(milliseconds: 200)); // Wait for map to render polyline
      controller.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 70), // padding around edges
      );
    }

    emit(state.copyWith(
        pickupText: event.dropoffText,
        pickupLocation: event.dropoffLatLng,
        destinationText: event.pickupText,
        dropLocation: event.pickupLatLng,
        markers: {
          ..._removeCurrentLocation(state.markers),
          ...routeResult.markers, // add start + end markers from new route
        },
        polylines: routeResult.polylines,
        // update with new polyline
        isSwapped: !event.isSwapped));
  }

  void _onResetBookingForm(
      ResetBookingForm event, Emitter<AutoBookingState> emit) {
    emit(AutoBookingState.initial());
  }

  Future<void> _onResumeRideStatusPolling(
    ResumeRideStatusPolling event,
    Emitter<AutoBookingState> emit,
  ) async {
    if (event.rideId.isEmpty) {
      print("⚠️ No rideId found, skipping polling");
      return;
    }

    // Restore searching state
    emit(
      state.copyWith(
        rideId: event.rideId,
        pickupLocation: event.pickupLocation,
        pickupText: event.pickupAddress,
        dropLocation: event.dropLocation,
        destinationText: event.dropAddress,
        rideFlowStatus: RideFlowStatus.searchingDriver,
        isRideBooked: true,
        selectedVehicle: event.selectedVehicle,
      ),
    );

    await pollRideStatus(event.rideId, emit);
  }
}
