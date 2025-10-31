import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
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
      emit(const AuthFailure(message: 'Please enter your mobile number'));
      return;
    }

    if (event.countryCode != '+91') {
      emit(const AuthFailure(
          message: 'Please select India (+91) as country code'));
      return;
    }

    if (!_isValidIndianNumber(phoneNumber)) {
      emit(const AuthFailure(
          message:
              'Please enter a valid 10-digit Indian mobile number starting with 6, 7, 8, or 9'));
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
        bool isNewUser = false;
        try {
          final data = jsonDecode(response.body);
          isNewUser = data['isNewUser'] ?? false;
        } catch (_) {
          isNewUser = false;
        }
        emit(AuthSuccess(isNewUser: isNewUser, phoneNumber: phoneNumber));
      } else {
        String msg = 'OTP validation failed';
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
          }
        }
        emit(OtpVerificationSuccess(event.isNewUser));
      } else {
        String msg = 'OTP validation failed';
        try {
          final errorData = jsonDecode(response.body);
          msg = errorData['message'] ?? msg;
        } catch (_) {}
        emit(AuthFailure(message: msg));
      }
    } catch (e) {
      emit(AuthFailure(message: 'Error verifying OTP: $e'));
    }
  }

  Future<void> _onResendOtpRequested(
    ResendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    final phoneNumber = event.phoneNumber.trim();
    if (!_isValidIndianNumber(phoneNumber)) {
      emit(const AuthFailure(message: 'Invalid phone number'));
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
        String msg = "Failed to resend OTP";
        try {
          final errorData = jsonDecode(response.body);
          msg = errorData["message"] ?? msg;
        } catch (_) {}
        emit(AuthFailure(message: msg));
      }
    } catch (e) {
      emit(AuthFailure(message: "Error resending OTP: $e"));
    }
  }
}
