import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class AutoBookingEvent {}

/// Load initial data — location, map markers, etc.
class LoadInitialBookingData extends AutoBookingEvent {}

/// User toggled Add/Remove stop
class ToggleStop extends AutoBookingEvent {}

/// Update Google Map controller
class UpdateMapController extends AutoBookingEvent {
  final GoogleMapController controller;

  UpdateMapController({required this.controller});
}

class PickupTextChanged extends AutoBookingEvent {
  final String value;

  PickupTextChanged({required this.value});
}

class StopTextChanged extends AutoBookingEvent {
  final String value;

  StopTextChanged({required this.value});
}

class DestinationTextChanged extends AutoBookingEvent {
  final String value;

  DestinationTextChanged({required this.value});
}

class FetchLocationSuggestions extends AutoBookingEvent {
  final String query;

  FetchLocationSuggestions({required this.query});
}

class ClearSuggestions extends AutoBookingEvent {}

class LocationSuggestionSelected extends AutoBookingEvent {
  final String fieldType; // 'pickup', 'stop', 'destination'
  final Map<String, dynamic> suggestion;

  LocationSuggestionSelected(
      {required this.fieldType, required this.suggestion});
}

class ToggleBookingType extends AutoBookingEvent {}


class SelectedTime extends AutoBookingEvent {
  final String selectedTimeOption;

  SelectedTime({required this.selectedTimeOption});
}

class SelectedRentalPackage extends AutoBookingEvent {
  final String packageDescription;

  SelectedRentalPackage({required this.packageDescription});
}

class SelectedRentalDateTime extends AutoBookingEvent {
  final DateTime selectedRentalDateAndTime;

  SelectedRentalDateTime({required this.selectedRentalDateAndTime});
}

class SelectedDepartureDateTime extends AutoBookingEvent {
  final DateTime selectedDepartureDateAndTime;

  SelectedDepartureDateTime({required this.selectedDepartureDateAndTime});
}

class SelectedTripType extends AutoBookingEvent {
  final String selectedTripType;

  SelectedTripType({required this.selectedTripType});
}

class EstimateFairAndAvailableVehicles extends AutoBookingEvent {
  final LatLng? pickUpLatLng;
  final LatLng? dropOffLatLng;

  EstimateFairAndAvailableVehicles(this.pickUpLatLng, this.dropOffLatLng);
}

class SelectedVehicle extends AutoBookingEvent {
  final String selectedVehicle;

  SelectedVehicle(this.selectedVehicle);
}

class SetShowAllVehicleFlag extends AutoBookingEvent {}

class CancelRide extends AutoBookingEvent {
  final bool isRideBooked;
  final String selectedVehicle;

  CancelRide({required this.isRideBooked, required this.selectedVehicle});
}

class AttemptBooking extends AutoBookingEvent {
  final bool isRideBooked;
  final Map<String, dynamic> selectedVehicleDetails;
  final LatLng? pickupLatLng;
  final String? pickupAddress;
  final LatLng? stopLatLng;
  final String? stopAddress;
  final LatLng? dropoffLatLng;
  final String? dropoffAddress;

  AttemptBooking(
      {required this.isRideBooked,
        required this.selectedVehicleDetails,
        this.pickupLatLng,
        this.pickupAddress,
        this.stopLatLng,
        this.stopAddress,
        this.dropoffLatLng,
        this.dropoffAddress});
}

class AddDriverMarker extends AutoBookingEvent {
  final double latitude;
  final double longitude;

  AddDriverMarker(this.latitude, this.longitude);
}

class FetchStatusNotification extends AutoBookingEvent {
  final Map<String, dynamic> data;

  FetchStatusNotification({required this.data});
}

class TrackDriver extends AutoBookingEvent {
  final String rideId;
  final bool trackDriver;

  TrackDriver({required this.rideId, required this.trackDriver});
}

class SmoothDriverFrame extends AutoBookingEvent {
  final LatLng position;
  final double bearing;

  SmoothDriverFrame(this.position, this.bearing);
}

class RideSearchCancelled extends AutoBookingEvent {
  final String rideId;

  RideSearchCancelled({required this.rideId});
}

class ClearLocationInputs extends AutoBookingEvent {
  final String? fieldType;
  final String? clearText;
  final LatLng? clearLatLng;

  ClearLocationInputs({this.fieldType, this.clearText, this.clearLatLng});
}

class ExchangeLocations extends AutoBookingEvent {
  final LatLng pickupLatLng;
  final String pickupText;
  final LatLng dropoffLatLng;
  final String dropoffText;
  final bool isSwapped;

  ExchangeLocations(
      {required this.pickupLatLng,
        required this.pickupText,
        required this.dropoffLatLng,
        required this.dropoffText,
        required this.isSwapped
      });
}

/// Reset booking form or clear temporary data
class ResetBookingForm extends AutoBookingEvent {}

class ResumeRideStatusPolling extends AutoBookingEvent {
  final String rideId;
  final LatLng pickupLocation;
  final String pickupAddress;
  final LatLng dropLocation;
  final String dropAddress;
  final String selectedVehicle;
  ResumeRideStatusPolling(this.rideId,this.pickupLocation,this.pickupAddress,this.dropLocation,this.dropAddress,this.selectedVehicle);
}
