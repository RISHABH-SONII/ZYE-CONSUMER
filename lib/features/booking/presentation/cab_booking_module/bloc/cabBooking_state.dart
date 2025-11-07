import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum CabBookingStatus {
  initial,
  loading,
  loaded,
  stopAdded,
  stopRemoved,
  error,
}

class CabBookingState extends Equatable {
  final CabBookingStatus status;
  final String userName;
  final LatLng? pickupLocation;
  final LatLng? dropLocation;
  final bool hasStop;
  final Set<Marker> markers;
  final GoogleMapController? mapController;
  final String pickupText;
  final String stopText;
  final String destinationText;
  final List<Map<String,dynamic>> suggestions;
  final bool isLoadingSuggestions;

  final String? errorMessage;

  const CabBookingState({
    required this.status,
    this.userName = '',
    this.pickupLocation,
    this.dropLocation,
    this.hasStop = false,
    this.markers = const {},
    this.mapController,
    this.pickupText = '',
    this.stopText = '',
    this.destinationText = '',
    this.suggestions = const [],
    this.isLoadingSuggestions = false,
    this.errorMessage,
  });

  factory CabBookingState.initial() => const CabBookingState(
        status: CabBookingStatus.initial,
        userName: '',
        pickupLocation: null,
        dropLocation: null,
        hasStop: false,
        markers: {},
        mapController: null,
        pickupText: '',
        stopText: '',
        destinationText: '',
        suggestions: [],
        isLoadingSuggestions: false,
        errorMessage: null,
      );

  CabBookingState copyWith({
    CabBookingStatus? status,
    String? userName,
    LatLng? pickupLocation,
    LatLng? dropLocation,
    bool? hasStop,
    Set<Marker>? markers,
    GoogleMapController? mapController,
    String? pickupText,
    String? stopText,
    String? destinationText,
    List<Map<String, dynamic>>? suggestions,
    bool? isLoadingSuggestions,
    String? errorMessage,
  }) {
    return CabBookingState(
      status: status ?? this.status,
      userName: userName ?? this.userName,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropLocation: dropLocation ?? this.dropLocation,
      hasStop: hasStop ?? this.hasStop,
      markers: markers ?? this.markers,
      mapController: mapController ?? this.mapController,
      pickupText: pickupText ?? this.pickupText,
      stopText: stopText ?? this.stopText,
      destinationText: destinationText ?? this.destinationText,
      suggestions: suggestions ?? this.suggestions,
      isLoadingSuggestions: isLoadingSuggestions ?? this.isLoadingSuggestions,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        userName,
        pickupLocation,
        dropLocation,
        hasStop,
        markers,
        mapController,
        pickupText,
        stopText,
        destinationText,
        suggestions,
        isLoadingSuggestions,
        errorMessage,
      ];
}
