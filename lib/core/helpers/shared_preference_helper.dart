import 'dart:convert';

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zye/core/helpers/recent_rides_model.dart';

class SharedPrefHelper {

  // clearable keys
  //---> For Cab
  static const String cabRideId = "cabRideId";
  static const String cabBookTimeStamp = "cabBookTimeStamp";
  static const selectedCab = "selectedCab";
  static const cabPickupLat = "cabPickupLat";
  static const cabPickupLng = "cabPickupLng";
  static const cabDropLat = "cabDropLat";
  static const cabDropLng = "cabDropLng";
  static const cabPickupAddress = "cabPickupAddress";
  static const cabDropAddress = "cabDropAddress";


  //---> For Auto
  static const String autoRideId = "autoRideId";
  static const String autoBookTimeStamp = "autoBookTimeStamp";
  static const selectedAuto = "selectedAuto";
  static const autoPickupLat = "autoPickupLat";
  static const autoPickupLng = "autoPickupLng";
  static const autoDropLat = "autoDropLat";
  static const autoDropLng = "autoDropLng";
  static const autoPickupAddress = "autoPickupAddress";
  static const autoDropAddress = "autoDropAddress";


  static const String keyFcmToken = "fcm_token";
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
    await prefs.setString(cabRideId, id);
  }

  static Future<String?> getRideId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(cabRideId);
  }

  static Future<void> saveBookingTime(int epoch) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(cabBookTimeStamp, epoch);
  }

  static Future<int?> getBookingTimeEpoch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(cabBookTimeStamp);
  }

  static Future<void> savePickupLatLng(LatLng latLng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(cabPickupLat, latLng.latitude);
    await prefs.setDouble(cabPickupLng, latLng.longitude);
    print("Saved pickup LatLng ::: $latLng");

  }

  static Future<LatLng?> getPickupLatLng() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(cabPickupLat);
    final lng = prefs.getDouble(cabPickupLng);

    if (lat == null || lng == null) return null;

    return LatLng(lat, lng);
  }

  // -----------------------------
  // DROP LAT/LNG
  // -----------------------------
  static Future<void> saveDropLatLng(LatLng latLng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(cabDropLat, latLng.latitude);
    await prefs.setDouble(cabDropLng, latLng.longitude);
    print("Saved drop LatLng ::: $latLng");
  }

  static Future<LatLng?> getDropLatLng() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(cabDropLat);
    final lng = prefs.getDouble(cabDropLng);

    if (lat == null || lng == null) return null;

    return LatLng(lat, lng);
  }

  // -----------------------------
  // PICKUP ADDRESS
  // -----------------------------
  static Future<void> savePickupAddress(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(cabPickupAddress, address);
  }

  static Future<String?> getPickupAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(cabPickupAddress);
  }

  // -----------------------------
  // DROP ADDRESS
  // -----------------------------
  static Future<void> saveDropAddress(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(cabDropAddress, address);
  }

  static Future<String?> getDropAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(cabDropAddress);
  }

  static Future<void> saveSelectedVehicle(String vehicleType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedCab, vehicleType);
  }

  static Future<String?> getSelectedVehicle() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedCab);
  }

  static Future<void> clearBookingTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cabBookTimeStamp);
  }

  static Future<void> clearRideId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(cabRideId);
    await prefs.remove(cabPickupLat);
    await prefs.remove(cabPickupLng);
    await prefs.remove(cabDropLat);
    await prefs.remove(cabDropLng);
    await prefs.remove(cabPickupAddress);
    await prefs.remove(cabDropAddress);
    await prefs.remove(selectedCab);
  }



  static Future<void> saveAutoRideId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(autoRideId, id);
  }

  static Future<String?> getAutoRideId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(autoRideId);
  }

  static Future<void> saveAutoBookingTime(int epoch) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(autoBookTimeStamp, epoch);
  }

  static Future<int?> getAutoBookingTimeEpoch() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(autoBookTimeStamp);
  }

  static Future<void> saveAutoPickupLatLng(LatLng latLng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(autoPickupLat, latLng.latitude);
    await prefs.setDouble(autoPickupLng, latLng.longitude);
    print("Saved pickup LatLng ::: $latLng");

  }

  static Future<LatLng?> getAutoPickupLatLng() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(autoPickupLat);
    final lng = prefs.getDouble(autoPickupLng);

    if (lat == null || lng == null) return null;

    return LatLng(lat, lng);
  }

  static Future<void> saveAutoDropLatLng(LatLng latLng) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(autoDropLat, latLng.latitude);
    await prefs.setDouble(autoDropLng, latLng.longitude);
    print("Saved drop LatLng ::: $latLng");
  }

  static Future<LatLng?> getAutoDropLatLng() async {
    final prefs = await SharedPreferences.getInstance();
    final lat = prefs.getDouble(autoDropLat);
    final lng = prefs.getDouble(autoDropLng);

    if (lat == null || lng == null) return null;

    return LatLng(lat, lng);
  }

  static Future<void> saveAutoPickupAddress(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(autoPickupAddress, address);
  }

  static Future<String?> getAutoPickupAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(autoPickupAddress);
  }

  static Future<void> saveAutoDropAddress(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(autoDropAddress, address);
  }

  static Future<String?> getAutoDropAddress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(autoDropAddress);
  }

  static Future<void> saveSelectedAutoVehicle(String vehicleType) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedAuto, vehicleType);
  }

  static Future<String?> getSelectedAutoVehicle() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(selectedAuto);
  }

  static Future<void> clearAutoBookingTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(autoBookTimeStamp);
  }

  static Future<void> clearAutoRideId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(autoRideId);
    await prefs.remove(autoPickupLat);
    await prefs.remove(autoPickupLng);
    await prefs.remove(autoDropLat);
    await prefs.remove(autoDropLng);
    await prefs.remove(autoPickupAddress);
    await prefs.remove(autoDropAddress);
    await prefs.remove(selectedAuto);
  }
}
