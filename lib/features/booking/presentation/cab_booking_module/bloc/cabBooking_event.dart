import 'package:google_maps_flutter/google_maps_flutter.dart';

abstract class CabBookingEvent {}

/// Load initial data — location, map markers, etc.
class LoadInitialBookingData extends CabBookingEvent {}

/// User toggled Add/Remove stop
class ToggleStop extends CabBookingEvent {}

/// Update Google Map controller
class UpdateMapController extends CabBookingEvent {
  final GoogleMapController controller;

  UpdateMapController(this.controller);
}

class PickupTextChanged extends CabBookingEvent {
  final String value;
  PickupTextChanged(this.value);
}

class StopTextChanged extends CabBookingEvent {
  final String value;
  StopTextChanged(this.value);
}

class DestinationTextChanged extends CabBookingEvent {
  final String value;
  DestinationTextChanged(this.value);
}

/// Fired when user picks a suggestion → updates both marker & text
class PickupLocationSelected extends CabBookingEvent {
  final String address;
  final LatLng coordinates;
  PickupLocationSelected(this.address, this.coordinates);
}

class StopLocationSelected extends CabBookingEvent {
  final String address;
  final LatLng coordinates;
  StopLocationSelected(this.address, this.coordinates);
}

class DestinationLocationSelected extends CabBookingEvent {
  final String address;
  final LatLng coordinates;
  DestinationLocationSelected(this.address, this.coordinates);
}

class FetchLocationSuggestions extends CabBookingEvent {
  final String query;
  FetchLocationSuggestions(this.query);
}

class ClearSuggestions extends CabBookingEvent {}

class LocationSuggestionSelected extends CabBookingEvent {
  final String fieldType; // 'pickup', 'stop', 'destination'
  final Map<String,dynamic> suggestion;
  LocationSuggestionSelected(this.fieldType, this.suggestion);
}
/// Reset booking form or clear temporary data
class ResetBookingForm extends CabBookingEvent {}