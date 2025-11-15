// api/api_endpoints.dart
class ApiEndpoints {
  static const String baseUrl = "https://conv.zye.one/zye";

  // Authentication
  static const String login = "$baseUrl/auth/v1/login";
  static const String validateOtp = "$baseUrl/auth/v1/user/login/otp";
  static const String updateUser = "$baseUrl/auth/v1/user/update";

  // Booking
  static const String bookings = "$baseUrl/auth/v1/bookings";
  static const String createBooking = "$baseUrl/auth/v1/bookings/create";

  static const String cabBooking = "$baseUrl/ride/v1/cab/search";
  static const String estimateFareAndGetCars = "$baseUrl/ride/v1/cab/estimate/fare";

  // User Profile
  static String getUserProfile(String phoneNumber) => "$baseUrl/consumer/profile/v1/phone/$phoneNumber";
  static String getRideStatus(String rideId) => "$baseUrl/ride/v1/cab/$rideId/status";
  static String cancelRide(String rideId) => "$baseUrl/ride/v1/cab/cancel?rideId=$rideId";



  static const String updateUserProfile = "$baseUrl/consumer/profile/v1/update";

  static const registerFcmToken = '$baseUrl/ride/v1/cab/register/token';
}

