import 'dart:convert';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/helpers/shared_preference_helper.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/helpers/database_helper.dart';
import 'auth_events.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  AuthBloc() : super(AuthInitial()) {
    on<PhoneNumberSubmitted>(_onPhoneNumberSubmitted);
    on<OtpSubmitted>(_onOtpSubmitted);
    on<ResendOtpRequested>(_onResendOtpRequested);
  }

  bool _isValidIndianNumber(String number) {
    String cleanNumber = number.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanNumber.length != 10) return false;
    if (!['6', '7', '8', '9'].contains(cleanNumber[0])) return false;
    return true;
  }

  Future<void> _onPhoneNumberSubmitted(
      PhoneNumberSubmitted event, Emitter<AuthState> emit) async {
    final phoneNumber = event.phoneNumber.trim();

    if (phoneNumber.isEmpty) {
      emit(const AuthFailure(message: AppStrings.plsEnterMobileNumber));
      return;
    }

    if (event.countryCode != '+91') {
      emit(const AuthFailure(
          message: AppStrings.plsSelectIndiaCountryCode));
      return;
    }

    if (!_isValidIndianNumber(phoneNumber)) {
      emit(const AuthFailure(
          message: AppStrings.valid10DigitIndianNumber));
      return;
    }

    emit(AuthLoading());

    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.login),
        headers: {
          'Content-Type': 'application/json',
          'Accept-Language': event.selectedLanguage ?? 'en',
        },
        body: jsonEncode({'phone': phoneNumber}),
      );

      if (response.statusCode == 200) {
        print("otp response body ::: ${response.body}");
        bool isNewUser = false;
        try {
          final data = jsonDecode(response.body);
          isNewUser = data['isNewUser'] ?? false;
        } catch (_) {
          isNewUser = false;
        }
        emit(AuthSuccess(isNewUser: isNewUser, phoneNumber: phoneNumber));
      } else {
        String msg = AppStrings.otpValidationFailed;
        try {
          final errorData = jsonDecode(response.body);
          msg = errorData['message'] ?? msg;
        } catch (_) {}
        emit(AuthFailure(message: msg));
      }
    } catch (e) {
      emit(AuthFailure(message: 'Error: $e'));
    }
  }

  Future<void> _onOtpSubmitted(
      OtpSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.validateOtp),
        headers: {
          'Content-Type': 'application/json',
          'Accept-Language': event.selectedLanguage ?? 'en',
        },
        body: jsonEncode({
          'phone': event.phoneNumber,
          'otp': event.otp,
        }),
      );

      print("Respons status of otp :: ${response.body.trim()}");
      print("Respons status of otp :: ${event.otp}");
      if (response.statusCode == 200) {
        final token = response.body.trim();
        await _databaseHelper.saveAuthToken(token);

        if (!event.isNewUser) {
          final profileResponse = await http.get(
            Uri.parse(ApiEndpoints.getUserProfile(event.phoneNumber)),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
              'Accept-Language': event.selectedLanguage ?? 'en',
            },
          );
          print("Profile data ::: ${profileResponse.body}");
          if (profileResponse.statusCode == 200) {
            final userData = jsonDecode(profileResponse.body);
            String createdAt = '';
            if (userData['createdOn'] != null) {
              try {
                final millis = userData['createdOn'] as int;
                createdAt = DateTime.fromMillisecondsSinceEpoch(millis)
                    .toIso8601String();
              } catch (_) {}
            }
            final userMap = {
              'phone_number': userData['phoneNumber'] ?? event.phoneNumber,
              'name': userData['name'] ?? '',
              'email': userData['email'] ?? '',
              'address': '', // Not provided by API
              'gender': '', // Not provided by API
              'emergency_contact_name': '',
              'emergency_contact_number': '',
              'referral_code': '',
              'accept_terms': 0,
              'accept_notifications': 0,
              'language': event.selectedLanguage ?? 'en',
              'city': userData['currentCity'] ?? '',
              'state': userData['currentState'] ?? '',
              'pin_code': '',
              'country': userData['currentCountry'] ?? '',
              'registration_code': userData['id'] ?? '',
              'created_at': createdAt.isNotEmpty
                  ? createdAt
                  : DateTime.now().toIso8601String(),
              'is_synced': 1,
            };
            final exists =
            await _databaseHelper.userExists(userMap['phone_number']);
            if (exists) {
              await _databaseHelper.updateUser(
                  userMap['phone_number'], userMap);
            } else {
              await _databaseHelper.insertUser(userMap);
            }

            final fcmToken = await SharedPrefHelper.getFcmToken();
            // final deviceInfo = await _getDeviceInfo();

            if (fcmToken != null && userData['id'] != null) {
              final registerBody = {
                "userId": userData['id'],
                "role": "USER", // or PASSENGER based on your app logic
                "fcmToken": fcmToken,
                "platform": Platform.isAndroid ? "ANDROID" : "IOS",
                "deviceInfo": "deviceInfo",
              };

              try {
                final registerResponse = await http.post(
                  Uri.parse(ApiEndpoints.registerFcmToken),
                  headers: {
                    'Content-Type': 'application/json',
                    'Authorization': 'Bearer $token',
                  },
                  body: jsonEncode(registerBody),
                );

                print("Response body of fcm ::: ${response.body}");

                print("FCM register response: ${registerResponse.statusCode} => ${registerResponse.body}");
              } catch (e) {
                print("Error registering FCM token: $e");
              }
            }
          }
        }
        emit(OtpVerificationSuccess(event.isNewUser));
      } else {
        String msg = AppStrings.otpValidationFailed;
        try {
          final errorData = jsonDecode(response.body);
          msg = errorData['message'] ?? msg;
        } catch (_) {}
        emit(AuthFailure(message: msg));
      }
    } catch (e) {
      emit(AuthFailure(message: '${AppStrings.errorVerifyingOtp} $e'));
    }
  }

  Future<void> _onResendOtpRequested(
      ResendOtpRequested event,
      Emitter<AuthState> emit,
      ) async {
    final phoneNumber = event.phoneNumber.trim();
    if (!_isValidIndianNumber(phoneNumber)) {
      emit(const AuthFailure(message: AppStrings.invalidPhoneNumber));
      return;
    }

    emit(AuthLoading());
    try {
      final response = await http.post(
        Uri.parse(ApiEndpoints.login),
        headers: {
          'Content-Type': 'application/json',
          'Accept-Language': event.selectedLanguage ?? 'en',
        },
        body: jsonEncode({'phone': phoneNumber}),
      );

      if (response.statusCode == 200) {
        emit(ResendOtpSuccess("OTP sent on $phoneNumber"));
        emit(AuthInitial());
      } else {
        String msg = AppStrings.failedToResendOtp;
        try {
          final errorData = jsonDecode(response.body);
          msg = errorData["message"] ?? msg;
        } catch (_) {}
        emit(AuthFailure(message: msg));
      }
    } catch (e) {
      emit(AuthFailure(message: "${AppStrings.errorResendingOtp} $e"));
    }
  }
}
