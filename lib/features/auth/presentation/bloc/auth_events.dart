import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class PhoneNumberSubmitted extends AuthEvent {
  final String phoneNumber;
  final String countryCode;
  final String? selectedLanguage;

  const PhoneNumberSubmitted({
    required this.phoneNumber,
    required this.countryCode,
    this.selectedLanguage,
  });

  @override
  List<Object?> get props => [phoneNumber, countryCode, selectedLanguage];
}

class OtpSubmitted extends AuthEvent {
  final String phoneNumber;
  final String otp;
  final String? selectedLanguage;
  final bool isNewUser;

  const OtpSubmitted({
    required this.phoneNumber,
    required this.otp,
    this.selectedLanguage,
    required this.isNewUser,
  });

  @override
  List<Object?> get props => [phoneNumber,otp, selectedLanguage,isNewUser];
}

class ResendOtpRequested extends AuthEvent {
  final String phoneNumber;
  final String? selectedLanguage;
  const ResendOtpRequested({
    required this.phoneNumber,
    this.selectedLanguage,
  });
}

class FetchUserProfile extends AuthEvent {
  final String phoneNumber;
  final bool isNewUser;
  final String token;
  final String? selectedLanguage;
  const FetchUserProfile({
    required this.phoneNumber,
    required this.token,
    required this.isNewUser,
    this.selectedLanguage,
  });
}

class AuthReset extends AuthEvent {}


