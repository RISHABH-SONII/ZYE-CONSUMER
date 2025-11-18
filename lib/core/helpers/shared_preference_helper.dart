import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:zye/core/helpers/recent_rides_model.dart';

class SharedPrefHelper {
  static const String keyFcmToken = "fcm_token";
  static const String rideId = "rideId";
  static const recentRidesKey = "recent_rides";

  static Future<void> saveFcmToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyFcmToken, token);
  }

  static Future<String?> getFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyFcmToken);
  }

  static Future<void> saveRide(RecentRide ride) async {
    final prefs = await SharedPreferences.getInstance();

    // Fetch existing list
    final existing = prefs.getStringList(recentRidesKey) ?? [];

    // Convert ride to JSON string
    final newRideString = jsonEncode(ride.toJson());

    // Avoid duplicates (optional)
    existing.removeWhere((item) => item == newRideString);

    // Add new ride at the start
    existing.insert(0, newRideString);

    // Optional: limit recent items (e.g., keep last 10)
    if (existing.length > 10) {
      existing.removeLast();
    }

    await prefs.setStringList(recentRidesKey, existing);
  }

  static Future<List<RecentRide>> getRides() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(recentRidesKey) ?? [];

    return list
        .map((item) => RecentRide.fromJson(jsonDecode(item)))
        .toList();
  }
  // static Future<List<Map<String,dynamic>> saveAddresses()

  static Future<void> saveRideId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(rideId, id);
  }

  static Future<String?> getRideId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(rideId);
  }
}
