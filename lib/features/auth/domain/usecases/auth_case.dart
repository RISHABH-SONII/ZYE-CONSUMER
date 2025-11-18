
import '../../../../core/config/network/network_api_service.dart';
import '../../data/model/login_response_model.dart';
import '../../data/model/string_response_model.dart';
import '../../data/model/user_profile_response_model.dart';
import '../repositories/auth_remote_repo.dart';

class AuthCase {
  final AuthRemoteRepo authRemoteRepo;
  AuthCase(this.authRemoteRepo);

  ResultFuture<LoginResponseModel> loginCall(Map<String, dynamic> body) {
    return authRemoteRepo.login(body);
  }

  ResultFuture<StringResponseModel> validateOtpCall(Map<String, dynamic> body) {
    return authRemoteRepo.validateOtp(body);
  }

  ResultFuture<UserProfileModel> getUserProfileCall(String id,Map<String, dynamic>
  body) {
    return authRemoteRepo.getUserProfile(id,body);
  }

  ResultFuture<StringResponseModel> registerFcmTokenCall(Map<String, dynamic> body) {
    return authRemoteRepo.registerFcmToken(body);
  }
}
