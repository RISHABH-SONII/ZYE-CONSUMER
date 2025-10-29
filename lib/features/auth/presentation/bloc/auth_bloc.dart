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

      if (response.statusCode == 200) {
        final token = response.body.trim();

        await _databaseHelper.saveAuthToken(token);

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
