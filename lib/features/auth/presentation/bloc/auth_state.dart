import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final bool isNewUser;
  final String phoneNumber;

  const AuthSuccess({required this.isNewUser, required this.phoneNumber});

  @override
  List<Object?> get props => [isNewUser, phoneNumber];
}

class AuthFailure extends AuthState {
  final String message;

  const AuthFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

class OtpVerificationSuccess extends AuthState {
  final bool isNewUser;
  const OtpVerificationSuccess(this.isNewUser);

  @override
  List<Object?> get props => [isNewUser];
}

class ResendOtpSuccess extends AuthState {
  final String message;
  const ResendOtpSuccess(this.message);
}

class UserProfileFetched extends AuthState {
  final bool isNewUser;
  const UserProfileFetched(this.isNewUser);
}
