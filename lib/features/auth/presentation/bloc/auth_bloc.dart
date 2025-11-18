import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:zye/core/constants/app_strings.dart';
import 'package:zye/core/helpers/shared_preference_helper.dart';
import '../../../../core/helpers/database_helper.dart';
import '../../../../core/widgets/loading_screen_OL.dart';
import '../../data/repositories/auth_impl_repo.dart';
import '../../domain/usecases/auth_case.dart';
import 'auth_events.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  final AuthCase authCase = AuthCase(AuthRemoteImpl());


  AuthBloc() : super(AuthInitial()) {
    on<PhoneNumberSubmitted>(_onPhoneNumberSubmitted);
    on<OtpSubmitted>(_onOtpSubmitted);
    on<ResendOtpRequested>(_onResendOtpRequested);
    on<FetchUserProfile>(_onFetchUserProfile);
    on<AuthReset>((event, emit) => emit(AuthInitial()));

  }


  @override
  Future<void> close() {
    // TODO: implement close
    return super.close();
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
    LoadingScreenOL().show();
    final body = {'phone': phoneNumber,  'lang': event.selectedLanguage ?? 'en',
    };
    try{
      final result = await authCase.loginCall(body);
      result.fold( (error) {
        String msg = AppStrings.otpValidationFailed;
        emit(AuthFailure(message: error.message ?? msg));}
          ,(result) {
            bool isNewUser = result.isNewUser ?? false;
            emit(AuthSuccess(isNewUser: isNewUser, phoneNumber: phoneNumber));
          }
      );
    } catch (err){
      LoadingScreenOL().hide();
      emit(AuthFailure(message: 'Error: $err'));
    }
  }

  Future<void> _onOtpSubmitted(
      OtpSubmitted event, Emitter<AuthState> emit) async {
    LoadingScreenOL().show();
    final otpBody = {
      'phone': event.phoneNumber,
      'otp': event.otp,
      'Accept-Language': event.selectedLanguage ?? 'en',
    };

    final otpResult = await authCase.validateOtpCall(otpBody);

    otpResult.fold((failure) {
      String msg = AppStrings.otpValidationFailed;
      emit(AuthFailure(message: failure.message ?? msg));
    }, (success) async {
      final token = success.token.trim();
      await _databaseHelper.saveAuthToken(token);
      print("token Saved ${token.length}");
      add(FetchUserProfile(
        phoneNumber: event.phoneNumber,
        token: token,
        isNewUser: event.isNewUser,
        selectedLanguage: event.selectedLanguage,
      ));
    },);


    // try {
    //   final response = await http.post(
    //     Uri.parse(ApiEndpoints.validateOtp),
    //     headers: {
    //       'Content-Type': 'application/json',
    //       'Accept-Language': event.selectedLanguage ?? 'en',
    //     },
    //     body: jsonEncode({
    //       'phone': event.phoneNumber,
    //       'otp': event.otp,
    //     }),
    //   );
    //
    //   if (response.statusCode == 200) {
    //     final token = response.body.trim();
    //     await _databaseHelper.saveAuthToken(token);
    //
    //     if (!event.isNewUser) {
    //       final profileResponse = await http.get(
    //         Uri.parse(ApiEndpoints.getUserProfile(event.phoneNumber)),
    //         headers: {
    //           'Authorization': 'Bearer $token',
    //           'Content-Type': 'application/json',
    //           'Accept-Language': event.selectedLanguage ?? 'en',
    //         },
    //       );
    //
    //       if (profileResponse.statusCode == 200) {
    //         final userData = jsonDecode(profileResponse.body);
    //
    //         String createdAt = '';
    //         if (userData['createdOn'] != null) {
    //           try {
    //             final millis = userData['createdOn'] as int;
    //             createdAt = DateTime.fromMillisecondsSinceEpoch(millis)
    //                 .toIso8601String();
    //           } catch (_) {}
    //         }
    //         final userMap = {
    //           'phone_number': userData['phoneNumber'] ?? event.phoneNumber,
    //           'name': userData['name'] ?? '',
    //           'email': userData['email'] ?? '',
    //           'address': '', // Not provided by API
    //           'gender': '', // Not provided by API
    //           'emergency_contact_name': '',
    //           'emergency_contact_number': '',
    //           'referral_code': '',
    //           'accept_terms': 0,
    //           'accept_notifications': 0,
    //           'language': event.selectedLanguage ?? 'en',
    //           'city': userData['currentCity'] ?? '',
    //           'state': userData['currentState'] ?? '',
    //           'pin_code': '',
    //           'country': userData['currentCountry'] ?? '',
    //           'registration_code': userData['id'] ?? '',
    //           'created_at': createdAt.isNotEmpty
    //               ? createdAt
    //               : DateTime.now().toIso8601String(),
    //           'is_synced': 1,
    //         };
    //         final exists =
    //         await _databaseHelper.userExists(userMap['phone_number']);
    //         if (exists) {
    //           await _databaseHelper.updateUser(
    //               userMap['phone_number'], userMap);
    //         } else {
    //           await _databaseHelper.insertUser(userMap);
    //         }
    //
    //         final fcmToken = await SharedPrefHelper.getFcmToken();
    //
    //         if (fcmToken != null && userData['id'] != null) {
    //           final registerBody = {
    //             "userId": userData['id'],
    //             "role": "USER",
    //             "fcmToken": fcmToken,
    //             "platform": Platform.isAndroid ? "ANDROID" : "IOS",
    //             "deviceInfo": "deviceInfo",
    //           };
    //
    //           try {
    //             final registerResponse = await http.post(
    //               Uri.parse(ApiEndpoints.registerFcmToken),
    //               headers: {
    //                 'Content-Type': 'application/json',
    //                 'Authorization': 'Bearer $token',
    //               },
    //               body: jsonEncode(registerBody),
    //             );
    //
    //             print("FCM register response: ${registerResponse.statusCode} => ${registerResponse.body}");
    //           } catch (e) {
    //             print("Error registering FCM token: $e");
    //           }
    //         }
    //       }
    //     }
    //     emit(OtpVerificationSuccess(event.isNewUser));
    //   }
    //   else {
    //     String msg = AppStrings.otpValidationFailed;
    //     try {
    //       final errorData = jsonDecode(response.body);
    //       msg = errorData['message'] ?? msg;
    //     } catch (_) {}
    //     emit(AuthFailure(message: msg));
    //   }
    // } catch (e) {
    //   emit(AuthFailure(message: '${AppStrings.errorVerifyingOtp} $e'));
    // }
  }

  Future<void> _onFetchUserProfile(
      FetchUserProfile event,
      Emitter<AuthState> emit,
      ) async {
    try {
      final exists = await _databaseHelper.userExists(event.phoneNumber);
      print("fetch profile ${event.isNewUser} _ ${exists}");

      if (event.isNewUser) {
        emit(const UserProfileFetched(true));
        return;
      }

      if (exists) {
        emit(const UserProfileFetched(false));
        return;
      }
      // if (!event.isNewUser && exists) {
      //   emit(const UserProfileFetched(false));
      //   return;
      // }

      final profileRes = await authCase.getUserProfileCall(
        event.phoneNumber,
        {
          'auth': event.token.trim(),
          'Accept-Language': event.selectedLanguage ?? 'en',
        },
      );

      await profileRes.fold(
            (failure) async {
          emit(AuthFailure(message: failure.message ?? 'Failed to fetch profile'));
        },
            (profile) async {
              final isProfileIncomplete =
                  (profile.name.isEmpty) ||
                      (profile.email.isEmpty);

          String createdAt = '';
          if (profile.createdOn != null) {
            try {
              final millis = profile.createdOn!;
              createdAt = DateTime.fromMillisecondsSinceEpoch(millis)
                  .toIso8601String();
            } catch (_) {}
          }

          final userMap = {
            'phone_number': profile.phoneNumber,
            'name': profile.name,
            'email': profile.email,
            'address': '',
            'gender': '',
            'emergency_contact_name': '',
            'emergency_contact_number': '',
            'referral_code': '',
            'accept_terms': 0,
            'accept_notifications': 0,
            'language': event.selectedLanguage ?? 'en',
            'city': profile.currentCity ?? '',
            'state': profile.currentState ?? '',
            'pin_code': '',
            'country': profile.currentCountry ?? '',
            'registration_code': profile.id,
            'created_at': createdAt.isNotEmpty
                ? createdAt
                : DateTime.now().toIso8601String(),
            'is_synced': 1,
          };

          if (exists) {
            await _databaseHelper.updateUser(event.phoneNumber, userMap);
          } else {
            await _databaseHelper.insertUser(userMap);
          }
          await _registerFcmToken(profile.id,event.token);

              if (isProfileIncomplete) {
                emit(const UserProfileFetched(true));
              } else {
                emit(UserProfileFetched(event.isNewUser));
              }

              },
      );
    } catch (e) {
      emit(AuthFailure(message: 'Error fetching profile: $e'));
    }
  }

  Future<void> _registerFcmToken(String? userId, String token) async {
    if (userId == null || userId.isEmpty) {
      print('⚠️ No userId found, skipping FCM registration');
      return;
    }

    final fcmToken = await SharedPrefHelper.getFcmToken();
    if (fcmToken == null || fcmToken.isEmpty) {
      print('⚠️ No FCM token found, skipping registration');
      return;
    }

    final body = {
      "userId": userId,
      "role": "USER",
      "fcmToken": fcmToken,
      "platform": Platform.isAndroid ? "ANDROID" : "IOS",
      "deviceInfo": "deviceInfo",
      'auth': token.trim(),

    };

    try {
      final result = await authCase.registerFcmTokenCall(body);

      result.fold(
            (failure) {
          print("❌ Failed to register FCM token: ${failure.message}");
        },
            (success) {
          print("✅ FCM token registered successfully: ${success.token}");
        },
      );
    } catch (e) {
      print("⚠️ Exception while registering FCM token: $e");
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

    LoadingScreenOL().show();
    final body = {'phone': phoneNumber,  'lang': event.selectedLanguage ?? 'en',
    };
    try{
      final result = await authCase.loginCall(body);
      result.fold( (error) {
        String msg = AppStrings.failedToResendOtp;
        emit(AuthFailure(message: error.message ?? msg));}
          ,(result) {
            emit(ResendOtpSuccess("OTP sent on $phoneNumber"));
            emit(AuthInitial());
          }
      );
    } catch (err){
      LoadingScreenOL().hide();
      emit(AuthFailure(message: "${AppStrings.errorResendingOtp} $err"));
    }
  }
}
