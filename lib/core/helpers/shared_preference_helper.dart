import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefHelper {
  static const String keyFcmToken = "fcm_token";

  static Future<void> saveFcmToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyFcmToken, token);
  }

  static Future<String?> getFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(keyFcmToken);
  }
}
