// import 'package:equatable/equatable.dart';
//
// class ProfileState extends Equatable {
//   final bool isLoading;
//   final bool logoutSuccess;
//   Map<String, dynamic>? userData;
//
//   ProfileState({required this.isLoading, this.userData});
//
//   factory ProfileState.initial() =>
//       ProfileState(isLoading: false, userData: const {});
//
//   ProfileState copyWith({bool? isLoading, Map<String, dynamic>? userData}) {
//     return ProfileState(
//         isLoading: isLoading ?? this.isLoading,
//         userData: userData ?? this.userData);
//   }
//
//   @override
//   List<Object?> get props => [isLoading, userData];
// }
//
//

import 'package:equatable/equatable.dart';

/// Enum for representing various states of the profile feature
enum ProfileStatus {
  initial,
  loading,
  loaded,
  logoutSuccess,
  error,
}

class ProfileState extends Equatable {
  final ProfileStatus status;
  final Map<String, dynamic> userData;
  final String? errorMessage;

  const ProfileState({
    required this.status,
    required this.userData,
    this.errorMessage,
  });

  /// Initial state factory
  factory ProfileState.initial() => const ProfileState(
    status: ProfileStatus.initial,
    userData: {},
    errorMessage: null,
  );

  /// Copy method for immutability
  ProfileState copyWith({
    ProfileStatus? status,
    Map<String, dynamic>? userData,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      userData: userData ?? this.userData,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, userData, errorMessage];
}


