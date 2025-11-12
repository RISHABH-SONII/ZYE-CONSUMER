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
  final LatLng? stopLocation;
  final LatLng? dropLocation;
  final bool hasStop;
  final Set<Marker> markers;
  final GoogleMapController? mapController;
  final String pickupText;
  final String stopText;
  final String destinationText;
  final List<Map<String, dynamic>> suggestions;
  final bool isLoadingSuggestions;
  final String bookingType; // "Book for self" or "Someone else"
  final bool isBookingForSomeone;
  final String selectedRideType;
  final String selectedTimeOption;
  final String selectedRentalPackage;
  final DateTime? selectedRentalDateTime;
  final DateTime? selectedDepartureDateTime;
  final String selectedTripType;
  final bool searchingCab;
  final List<Map<String, dynamic>> fetchedVehicles;
  final String selectedVehicle;
  final bool showAllVehicles;
  final bool isRideBooked;
  final bool isSwapped;
  final String? errorMessage;

  const CabBookingState({
    required this.status,
    this.userName = '',
    this.pickupLocation,
    this.stopLocation,
    this.dropLocation,
    this.hasStop = false,
    this.markers = const {},
    this.mapController,
    this.pickupText = '',
    this.stopText = '',
    this.destinationText = '',
    this.suggestions = const [],
    this.isLoadingSuggestions = false,
    this.bookingType = '',
    this.isBookingForSomeone = false,
    this.selectedRideType = '',
    this.selectedTimeOption = '',
    this.selectedRentalPackage = '',
    this.selectedRentalDateTime,
    this.selectedDepartureDateTime,
    this.selectedTripType = '',
    this.searchingCab = false,
    this.fetchedVehicles = const [],
    this.selectedVehicle = '',
    this.showAllVehicles = false,
    this.isRideBooked = false,
    this.isSwapped = false,
    this.errorMessage,
  });

  factory CabBookingState.initial() => CabBookingState(
        status: CabBookingStatus.initial,
        userName: '',
        pickupLocation: null,
        stopLocation: null,
        dropLocation: null,
        hasStop: false,
        markers: const {},
        mapController: null,
        pickupText: '',
        stopText: '',
        destinationText: '',
        suggestions: const [],
        isLoadingSuggestions: false,
        bookingType: 'Book for self',
        isBookingForSomeone: false,
        selectedRideType: 'Regular',
        selectedTimeOption: 'Now',
        selectedRentalPackage: '4hrs, 80km at ₹649',
        selectedRentalDateTime: DateTime.now(),
        selectedDepartureDateTime: DateTime.now(),
        selectedTripType: 'One Way',
        searchingCab: false,
        fetchedVehicles: const [],
        selectedVehicle: '',
        showAllVehicles: false,
        isRideBooked: false,
        isSwapped: false,
        errorMessage: null,
      );

  CabBookingState copyWith({
    CabBookingStatus? status,
    String? userName,
    LatLng? pickupLocation,
    LatLng? stopLocation,
    LatLng? dropLocation,
    bool? hasStop,
    Set<Marker>? markers,
    GoogleMapController? mapController,
    String? pickupText,
    String? stopText,
    String? destinationText,
    List<Map<String, dynamic>>? suggestions,
    bool? isLoadingSuggestions,
    String? bookingType,
    bool? isBookingForSomeone,
    String? selectedRideType,
    String? selectedTimeOption,
    String? selectedRentalPackage,
    DateTime? selectedRentalDateTime,
    DateTime? selectedDepartureDateTime,
    String? selectedTripType,
    bool? searchingCab,
    List<Map<String, dynamic>>? fetchedVehicles,
    String? selectedVehicle,
    bool? showAllVehicles,
    bool? isRideBooked,
    bool? isSwapped,
    String? errorMessage,
  }) {
    return CabBookingState(
      status: status ?? this.status,
      userName: userName ?? this.userName,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      stopLocation: stopLocation ?? this.stopLocation,
      dropLocation: dropLocation ?? this.dropLocation,
      hasStop: hasStop ?? this.hasStop,
      markers: markers ?? this.markers,
      mapController: mapController ?? this.mapController,
      pickupText: pickupText ?? this.pickupText,
      stopText: stopText ?? this.stopText,
      destinationText: destinationText ?? this.destinationText,
      suggestions: suggestions ?? this.suggestions,
      isLoadingSuggestions: isLoadingSuggestions ?? this.isLoadingSuggestions,
      bookingType: bookingType ?? this.bookingType,
      isBookingForSomeone: isBookingForSomeone ?? this.isBookingForSomeone,
      selectedRideType: selectedRideType ?? this.selectedRideType,
      selectedTimeOption: selectedTimeOption ?? this.selectedTimeOption,
      selectedRentalPackage:
          selectedRentalPackage ?? this.selectedRentalPackage,
      selectedRentalDateTime:
          selectedRentalDateTime ?? this.selectedRentalDateTime,
      selectedDepartureDateTime:
          selectedDepartureDateTime ?? this.selectedDepartureDateTime,
      selectedTripType: selectedTripType ?? this.selectedTripType,
      searchingCab: searchingCab ?? this.searchingCab,
      fetchedVehicles: fetchedVehicles ?? this.fetchedVehicles,
      selectedVehicle: selectedVehicle ?? this.selectedVehicle,
      showAllVehicles: showAllVehicles ?? this.showAllVehicles,
      isRideBooked: isRideBooked ?? this.isRideBooked,
      isSwapped: isSwapped ?? this.isSwapped,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        userName,
        pickupLocation,
        stopLocation,
        dropLocation,
        hasStop,
        markers,
        mapController,
        pickupText,
        stopText,
        destinationText,
        suggestions,
        isLoadingSuggestions,
        bookingType,
        isBookingForSomeone,
        selectedRideType,
        selectedTimeOption,
        selectedRentalPackage,
        selectedRentalDateTime,
        selectedDepartureDateTime,
        selectedTripType,
        searchingCab,
        fetchedVehicles,
        selectedVehicle,
        showAllVehicles,
        isRideBooked,
        isSwapped,
        errorMessage,
      ];
}
