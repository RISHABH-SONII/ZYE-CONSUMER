
import 'package:fpdart/fpdart.dart';

import '../../../../core/config/app_exception.dart';
import '../../../../core/config/network/base_api_service.dart';
import '../../../../core/config/network/network_api_service.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../domain/repositories/auth_remote_repo.dart';
import '../model/login_response_model.dart';
import '../model/string_response_model.dart';
import '../model/user_profile_response_model.dart';

class AuthRemoteImpl implements AuthRemoteRepo {
  static final BaseApiServices _apiServices = NetworkApiService();

  @override
  ResultFuture<LoginResponseModel> login(Map<String, dynamic> body) async {
    try {
      final res = await _apiServices.getPostApiResponse(ApiEndpoints.login, body);
      return res.fold(
            (error) => Left(error),
            (data) => Right(LoginResponseModel.fromMap(data)),
      );
    } on AppException catch (e) {
      return Left(e);
    }
  }

  @override
  ResultFuture<StringResponseModel> validateOtp(Map<String, dynamic> body) async {
    try {
      final res = await _apiServices.getPostApiResponse(ApiEndpoints.validateOtp, body);
      return res.fold(
            (error) => Left(error),
            (data) => Right(StringResponseModel.fromRaw(data)),
      );
    } on AppException catch (e) {
      return Left(e);
    }
  }

  @override
  ResultFuture<UserProfileModel> getUserProfile(String mobileNum,Map<String, dynamic> body) async {
    try {
      final res = await _apiServices.getGetApiResponse(ApiEndpoints.getUserProfile(mobileNum), body);
      print("getProfile : $res");

      return res.fold(
            (error) => Left(error),
            (data) => Right(UserProfileModel.fromMap(data)),
      );
    } on AppException catch (e) {
      return Left(e);
    }
  }

  @override
  ResultFuture<StringResponseModel> registerFcmToken(
      Map<String, dynamic> body) async {
    try {
      final res =
      await _apiServices.getPostApiResponse(ApiEndpoints.registerFcmToken, body);
      print("Body : $body");
      return res.fold(
            (error) => Left(error),
            (data) => Right(StringResponseModel.fromRaw(data)),
      );
    } on AppException catch (e) {
      return Left(e);
    }
  }
  // @override
  // ResultFuture<LoginModel> completeProfile(
  //     Map<String, String> dic,
  //     dynamic fileBytes,
  //     String fileName,
  //     String uploadFileKeyName,
  //     String token,
  //     String reqMehod) async {
  //   try {
  //     final res = await _apiServices.getPostUploadMultiPartApiResponse(
  //         ApiURL.completeProfile,
  //         dic,
  //         fileBytes,
  //         fileName,
  //         uploadFileKeyName,
  //         token,
  //         reqMehod);
  //     return res.fold(
  //           (error) => Left(error),
  //           (data) => Right(LoginModel.fromMap(data)),
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
  //
  // @override
  // ResultFuture<ResendOTPModel> resendOTP(Map<String, dynamic> body) async {
  //   try {
  //     final res = await _apiServices.getPostApiResponse(ApiURL.resendOtp, body);
  //     return res.fold(
  //           (error) => Left(error),
  //           (data) => Right(ResendOTPModel.fromMap(data)),
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
  //
  // @override
  // ResultFuture<LoginModel> googleSignIn(Map<String, dynamic> body) async {
  //   try {
  //     final res =
  //     await _apiServices.getPostApiResponse(ApiURL.googleAuth, body);
  //     return res.fold(
  //           (error) => Left(error),
  //           (data) => Right(LoginModel.fromMap(data)),
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
  //
  // @override
  // ResultFuture<LoginModel> appleSignIn(Map<String, dynamic> body) async {
  //   try {
  //     final res = await _apiServices.getPostApiResponse(ApiURL.appleAuth, body);
  //     return res.fold(
  //           (error) => Left(error),
  //           (data) => Right(LoginModel.fromMap(data)),
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
  //
  // @override
  // ResultFuture<ForgotSendOtpModel> forgotSendOTP(
  //     Map<String, dynamic> body) async {
  //   try {
  //     final res =
  //     await _apiServices.getPostApiResponse(ApiURL.forgotPassword, body);
  //     return res.fold(
  //           (error) => Left(error),
  //           (data) => Right(ForgotSendOtpModel.fromMap(data)),
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
  //
  // @override
  // ResultFuture<dynamic> resetPassword(Map<String, dynamic> body) async {
  //   try {
  //     final res =
  //     await _apiServices.getPostApiResponse(ApiURL.resetpassword, body);
  //     return res.fold(
  //           (error) => Left(error),
  //           (data) => Right(data),
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
  //
  // @override
  // ResultFuture<dynamic> logout(Map<String, dynamic> body) async {
  //   try {
  //     final res = await _apiServices.getPostApiResponse(ApiURL.logout, body);
  //     return res.fold(
  //           (error) => Left(error),
  //           (data) => Right(data),
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
  //
  // @override
  // ResultFuture<dynamic> updateFCMtoken(Map<String, dynamic> body) async {
  //   try {
  //     final res = await _apiServices.getPostApiResponse(ApiURL.fcm, body);
  //     return res.fold(
  //           (error) => Left(error),
  //           (data) => Right(data),
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
  //
  // @override
  // ResultFuture<ThrowbacksWrapper> getThrowBacks(Map<String, dynamic> body) async {
  //   try {
  //     final res = await _apiServices.getGetApiResponse(ApiURL.throwbacks, body);
  //     return res.fold(
  //             (error) => Left(error),
  //             (data) {
  //           // List<ThrowbacksResponse> parsedData = (data as List).map((item) {
  //           //   return ThrowbacksResponse.fromJson(item);
  //           //}).toList();
  //           return Right(ThrowbacksWrapper.fromJson(data));
  //         }
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
  //
  // @override
  // ResultFuture<List<CountDownModel>> getCountDown(Map<String, dynamic> body) async {
  //   try {
  //     final res = await _apiServices.getGetApiResponse(ApiURL.countdown, body);
  //     return res.fold(
  //             (error) => Left(error),
  //             (data) {
  //           List<CountDownModel> parsedData = (data as List).map((item) {
  //             return CountDownModel.fromJson(item);
  //           }).toList();
  //           return Right(parsedData);
  //         }
  //     );
  //   } on AppException catch (e) {
  //     return Left(e);
  //   }
  // }
}
