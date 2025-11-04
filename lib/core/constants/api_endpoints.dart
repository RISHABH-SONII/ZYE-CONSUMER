// api/api_endpoints.dart
class ApiEndpoints {
  static const String baseUrl = "https://conv.zye.one";

  // Authentication
  static const String login = "$baseUrl/zye/auth/v1/login";
  static const String validateOtp = "$baseUrl/zye/auth/v1/user/login/otp";
  static const String updateUser = "$baseUrl/zye/auth/v1/user/update";

  // Booking
  static const String bookings = "$baseUrl/zye/auth/v1/bookings";
  static const String createBooking = "$baseUrl/zye/auth/v1/bookings/create";

  // User Profile
  static String getUserProfile(String phoneNumber) => "$baseUrl/zye/consumer/profile/v1/phone/$phoneNumber";
  static const String updateUserProfile = "$baseUrl/zye/consumer/profile/v1/update";
}