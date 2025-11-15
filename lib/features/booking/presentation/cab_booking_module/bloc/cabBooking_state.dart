import 'package:equatable/equatable.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:zye/features/booking/presentation/cab_booking_module/model/assignment_model.dart';

enum CabBookingStatus {
  initial,
  loading,
  loaded,
  stopAdded,
  stopRemoved,
  error,
}

enum RideFlowStatus {
  idle, // No ride in progress, show initial bottom sheet
  creatingRequest, // POST /cabBooking in progress
  searchingDriver, // Booking created, polling for driver
  noDriversFound, // Poll returned NO_DRIVERS_FOUND or timeout
  driverAssigned, // Poll returned ASSIGNED
  failed, // Network / server error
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
  final bool selectVehicleTypeLoader;
  final List<Map<String, dynamic>> fetchedVehicles;
  final String selectedVehicle;
  final bool showAllVehicles;

  final bool isRideBooked;
  final String rideId;
  final bool getBookedRideStatus;

  // NEW:
  final RideFlowStatus rideFlowStatus;
  final int rideStatusPollAttempts;

  final AssignmentStatus? assignmentStatus;

  final bool isSwapped;
  final String? errorMessage;

  final Set<Polyline> polylines;

  final bool isRideCancelled;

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
    this.selectVehicleTypeLoader = false,
    this.fetchedVehicles = const [],
    this.selectedVehicle = '',
    this.showAllVehicles = false,
    this.isRideBooked = false,
    this.rideId = '',
    this.getBookedRideStatus = false,
    this.rideFlowStatus = RideFlowStatus.idle,
    this.rideStatusPollAttempts = 0,
    this.assignmentStatus,
    this.isSwapped = false,
    this.errorMessage,
    this.polylines = const {},
    this.isRideCancelled = false,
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
        selectVehicleTypeLoader: false,
        fetchedVehicles: const [],
        selectedVehicle: '',
        showAllVehicles: false,
        isRideBooked: false,
        rideId: '',
        getBookedRideStatus: false,
        rideFlowStatus: RideFlowStatus.idle,
        rideStatusPollAttempts: 0,
        assignmentStatus: null,
        isSwapped: false,
        errorMessage: null,
        polylines: const {},
        isRideCancelled: false,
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
    bool? selectVehicleTypeLoader,
    List<Map<String, dynamic>>? fetchedVehicles,
    String? selectedVehicle,
    bool? showAllVehicles,
    bool? isRideBooked,
    String? rideId,
    bool? getBookedRideStatus,
    RideFlowStatus? rideFlowStatus,
    int? rideStatusPollAttempts,
    AssignmentStatus? assignmentStatus,
    bool? isSwapped,
    String? errorMessage,
    Set<Polyline>? polylines,
    bool? isRideCancelled,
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
      selectVehicleTypeLoader:
          selectVehicleTypeLoader ?? this.selectVehicleTypeLoader,
      fetchedVehicles: fetchedVehicles ?? this.fetchedVehicles,
      selectedVehicle: selectedVehicle ?? this.selectedVehicle,
      showAllVehicles: showAllVehicles ?? this.showAllVehicles,
      isRideBooked: isRideBooked ?? this.isRideBooked,
      rideId: rideId ?? this.rideId,
      getBookedRideStatus: getBookedRideStatus ?? this.getBookedRideStatus,
      rideFlowStatus: rideFlowStatus ?? this.rideFlowStatus,
      rideStatusPollAttempts:
          rideStatusPollAttempts ?? this.rideStatusPollAttempts,
      assignmentStatus: assignmentStatus ?? this.assignmentStatus,
      isSwapped: isSwapped ?? this.isSwapped,
      errorMessage: errorMessage,
      polylines: polylines ?? this.polylines,
      isRideCancelled: isRideCancelled ?? this.isRideCancelled,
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
        selectVehicleTypeLoader,
        fetchedVehicles,
        selectedVehicle,
        showAllVehicles,
        isRideBooked,
        rideId,
        getBookedRideStatus,
        rideFlowStatus,
        rideStatusPollAttempts,
        assignmentStatus,
        isSwapped,
        errorMessage,
        polylines,
        isRideCancelled
      ];
}
