import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zye/core/helpers/recent_rides_model.dart';

class SharedPrefHelper {
  static const String keyFcmToken = "fcm_token";
  static const String rideId = "rideId";
  static const String timeStamp = "timeStamp";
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

  static Future<void> saveBookingTime(int epoch) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(timeStamp, epoch);
  }

  static Future<int?> getBookingTimeEpoch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(timeStamp);
  }


  static Future<void> savePickupLatLng(LatLng latLng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('pickup_lat', latLng.latitude);
    await prefs.setDouble('pickup_lng', latLng.longitude);
    print("Saved pickup LatLng ::: $latLng");

  }

  static Future<LatLng?> getPickupLatLng() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('pickup_lat');
    final lng = prefs.getDouble('pickup_lng');

    if (lat == null || lng == null) return null;

    return LatLng(lat, lng);
  }

  // -----------------------------
  // DROP LAT/LNG
  // -----------------------------
  static Future<void> saveDropLatLng(LatLng latLng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('drop_lat', latLng.latitude);
    await prefs.setDouble('drop_lng', latLng.longitude);
    print("Saved drop LatLng ::: $latLng");
  }

  static Future<LatLng?> getDropLatLng() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble('drop_lat');
    final lng = prefs.getDouble('drop_lng');

    if (lat == null || lng == null) return null;

    return LatLng(lat, lng);
  }

  // -----------------------------
  // PICKUP ADDRESS
  // -----------------------------
  static Future<void> savePickupAddress(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pickup_address', address);
  }

  static Future<String?> getPickupAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('pickup_address');
  }

  // -----------------------------
  // DROP ADDRESS
  // -----------------------------
  static Future<void> saveDropAddress(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('drop_address', address);
  }

  static Future<String?> getDropAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('drop_address');
  }
}
