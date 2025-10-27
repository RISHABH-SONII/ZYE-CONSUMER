class BookingData {
  final String pickupLocation;
  final String dropoffLocation;
  final String? stopLocation;
  final String vehicleType;
  final String driverName;
  final String driverPhoneNumber;
  final String vehicleNumber;
  final String vehicleModel;
  final double totalCost;
  final double driverRating;
  final int ridesCompleted;
  final int estimatedArrivalMinutes;
  final String? driverImagePath;

  BookingData({
    required this.pickupLocation,
    required this.dropoffLocation,
    this.stopLocation,
    required this.vehicleType,
    required this.driverName,
    required this.driverPhoneNumber,
    required this.vehicleNumber,
    required this.vehicleModel,
    required this.totalCost,
    required this.driverRating,
    required this.ridesCompleted,
    required this.estimatedArrivalMinutes,
    this.driverImagePath,
  });

  // Default booking data for demo purposes
  static BookingData get defaultCabBooking => BookingData(
    pickupLocation: '656 East Depot Lane Bronx, NY',
    dropoffLocation: '437 Star St, Los Angeles, USA',
    vehicleType: 'Cab',
    driverName: 'Sushant Singh',
    driverPhoneNumber: '+919876543210',
    vehicleNumber: 'WB18P5834',
    vehicleModel: 'Toyota Calya',
    totalCost: 360.00,
    driverRating: 4.8,
    ridesCompleted: 245,
    estimatedArrivalMinutes: 2,
    driverImagePath: 'assets/images/cabdriver.png',
  );

  static BookingData get defaultAutoBooking => BookingData(
    pickupLocation: '656 East Depot Lane Bronx, NY',
    dropoffLocation: '437 Star St, Los Angeles, USA',
    vehicleType: 'Auto',
    driverName: 'Rajesh Kumar',
    driverPhoneNumber: '+919876543211',
    vehicleNumber: 'WB18A2345',
    vehicleModel: 'Bajaj Auto',
    totalCost: 180.00,
    driverRating: 4.6,
    ridesCompleted: 320,
    estimatedArrivalMinutes: 3,
    driverImagePath: 'assets/images/cabdriver.png',
  );

  BookingData copyWith({
    String? pickupLocation,
    String? dropoffLocation,
    String? stopLocation,
    String? vehicleType,
    String? driverName,
    String? driverPhoneNumber,
    String? vehicleNumber,
    String? vehicleModel,
    double? totalCost,
    double? driverRating,
    int? ridesCompleted,
    int? estimatedArrivalMinutes,
    String? driverImagePath,
  }) {
    return BookingData(
      pickupLocation: pickupLocation ?? this.pickupLocation,
      dropoffLocation: dropoffLocation ?? this.dropoffLocation,
      stopLocation: stopLocation ?? this.stopLocation,
      vehicleType: vehicleType ?? this.vehicleType,
      driverName: driverName ?? this.driverName,
      driverPhoneNumber: driverPhoneNumber ?? this.driverPhoneNumber,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      totalCost: totalCost ?? this.totalCost,
      driverRating: driverRating ?? this.driverRating,
      ridesCompleted: ridesCompleted ?? this.ridesCompleted,
      estimatedArrivalMinutes: estimatedArrivalMinutes ?? this.estimatedArrivalMinutes,
      driverImagePath: driverImagePath ?? this.driverImagePath,
    );
  }
}
