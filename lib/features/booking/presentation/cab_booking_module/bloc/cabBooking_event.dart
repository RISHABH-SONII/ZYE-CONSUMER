import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class CabBookingEvent {}

/// Load initial data — location, map markers, etc.
class LoadInitialBookingData extends CabBookingEvent {}

/// User toggled Add/Remove stop
class ToggleStop extends CabBookingEvent {}

/// Update Google Map controller
class UpdateMapController extends CabBookingEvent {
  final GoogleMapController controller;

  UpdateMapController({required this.controller});
}

class PickupTextChanged extends CabBookingEvent {
  final String value;

  PickupTextChanged({required this.value});
}

class StopTextChanged extends CabBookingEvent {
  final String value;

  StopTextChanged({required this.value});
}

class DestinationTextChanged extends CabBookingEvent {
  final String value;

  DestinationTextChanged({required this.value});
}

// /// Fired when user picks a suggestion → updates both marker & text
// class PickupLocationSelected extends CabBookingEvent {
//   final String address;
//   final LatLng coordinates;
//
//   PickupLocationSelected({required this.address, required this.coordinates});
// }
//
// class StopLocationSelected extends CabBookingEvent {
//   final String address;
//   final LatLng coordinates;
//
//   StopLocationSelected({required this.address, required this.coordinates});
// }
//
// class DestinationLocationSelected extends CabBookingEvent {
//   final String address;
//   final LatLng coordinates;
//
//   DestinationLocationSelected(
//       {required this.address, required this.coordinates});
// }

class FetchLocationSuggestions extends CabBookingEvent {
  final String query;

  FetchLocationSuggestions({required this.query});
}

class ClearSuggestions extends CabBookingEvent {}

class LocationSuggestionSelected extends CabBookingEvent {
  final String fieldType; // 'pickup', 'stop', 'destination'
  final Map<String, dynamic> suggestion;

  LocationSuggestionSelected(
      {required this.fieldType, required this.suggestion});
}

class ToggleBookingType extends CabBookingEvent {}

class SelectRideType extends CabBookingEvent {
  final String rideType;

  SelectRideType({required this.rideType});
}

class SelectedTime extends CabBookingEvent {
  final String selectedTimeOption;

  SelectedTime({required this.selectedTimeOption});
}

class SelectedRentalPackage extends CabBookingEvent {
  final String packageDescription;

  SelectedRentalPackage({required this.packageDescription});
}

class SelectedRentalDateTime extends CabBookingEvent {
  final DateTime selectedRentalDateAndTime;

  SelectedRentalDateTime({required this.selectedRentalDateAndTime});
}

class SelectedDepartureDateTime extends CabBookingEvent {
  final DateTime selectedDepartureDateAndTime;

  SelectedDepartureDateTime({required this.selectedDepartureDateAndTime});
}

class SelectedTripType extends CabBookingEvent {
  final String selectedTripType;

  SelectedTripType({required this.selectedTripType});
}

class EstimateFairAndAvailableVehicles extends CabBookingEvent {
  final LatLng? pickUpLatLng;
  final LatLng? dropOffLatLng;

  EstimateFairAndAvailableVehicles(this.pickUpLatLng, this.dropOffLatLng);
}

class SelectedVehicle extends CabBookingEvent {
  final String selectedVehicle;

  SelectedVehicle(this.selectedVehicle);
}

class SetShowAllVehicleFlag extends CabBookingEvent {}

class CancelRide extends CabBookingEvent {
  final bool isRideBooked;
  final String selectedVehicle;

  CancelRide({required this.isRideBooked, required this.selectedVehicle});
}

class AttemptBooking extends CabBookingEvent {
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

class AddDriverMarker extends CabBookingEvent {
  final double latitude;
  final double longitude;

  AddDriverMarker(this.latitude, this.longitude);
}

class FetchStatusNotification extends CabBookingEvent {
  final Map<String, dynamic> data;
  FetchStatusNotification({required this.data});
}

class TrackDriver extends CabBookingEvent {
  final String rideId;
  final bool trackDriver;

  TrackDriver({required this.rideId, required this.trackDriver});
}

class SmoothDriverFrame extends CabBookingEvent {
  final LatLng position;
  final double bearing;

  SmoothDriverFrame(this.position, this.bearing);
}

class RideSearchCancelled extends CabBookingEvent {
  final String rideId;

  RideSearchCancelled({required this.rideId});
}

class ClearLocationInputs extends CabBookingEvent {
  final String? fieldType;
  final String? clearText;
  final LatLng? clearLatLng;

  ClearLocationInputs({this.fieldType, this.clearText, this.clearLatLng});
}

class ExchangeLocations extends CabBookingEvent {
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
class ResetBookingForm extends CabBookingEvent {}

class ResumeRideStatusPolling extends CabBookingEvent {
  final String rideId;
  final LatLng pickupLocation;
  final String pickupAddress;
  final LatLng dropLocation;
  final String dropAddress;
  final String selectedVehicle;
  ResumeRideStatusPolling(this.rideId,this.pickupLocation,this.pickupAddress,this.dropLocation,
      this.dropAddress,this.selectedVehicle);
}
