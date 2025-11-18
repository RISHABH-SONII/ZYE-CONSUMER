

import '../../../../core/config/network/network_api_service.dart';
import '../../data/model/login_response_model.dart';
import '../../data/model/string_response_model.dart';
import '../../data/model/user_profile_response_model.dart';

abstract class AuthRemoteRepo {
  ResultFuture<LoginResponseModel> login(Map<String, dynamic> body);
  ResultFuture<StringResponseModel> validateOtp(Map<String, dynamic> body);
  ResultFuture<UserProfileModel> getUserProfile(String mobileNum,Map<String, dynamic> body);
  ResultFuture<StringResponseModel> registerFcmToken(Map<String, dynamic> body);
}
