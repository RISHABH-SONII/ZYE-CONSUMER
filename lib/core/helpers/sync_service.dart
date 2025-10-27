import 'dart:convert';
import 'package:http/http.dart' as http;
import 'database_helper.dart';

class SyncService {
  static final DatabaseHelper _dbHelper = DatabaseHelper();

  /// Retry sync for unsynced user on app startup
  static Future<void> retryUserSync({int retryCount = 0}) async {
    final user = await _dbHelper.getUser();
    if (user == null || user['is_synced'] == 1) return;

    try {
      final response = await http.post(
        Uri.parse('https://your.api.com/zye/auth/v1/driver/login/otp'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(user),
      );

      if (response.statusCode == 200) {
        await _dbHelper.markUserAsSynced();
        print('✅ User synced successfully on startup');
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Startup sync failed: $e');

      if (retryCount < 5) {
        final delay = Duration(seconds: (2 << retryCount)); // 2s, 4s, 8s, ...
        Future.delayed(delay, () {
          retryUserSync(retryCount: retryCount + 1);
        });
      }
    }
  }
}
