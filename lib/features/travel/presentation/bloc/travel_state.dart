import 'package:equatable/equatable.dart';
import 'package:zye/core/constants/app_strings.dart';

enum TravelStatus { initial, loading, loaded, error }

class TravelState extends Equatable {
  final TravelStatus status;
  final String? userName;
  final String selectedService;
  final bool isCabPressed;
  final bool isAutoPressed;
  final String? errorMessage;

  const TravelState({
    required this.status,
    this.userName,
    required this.selectedService,
    required this.isCabPressed,
    required this.isAutoPressed,
    this.errorMessage,
  });

  factory TravelState.initial() => const TravelState(
        status: TravelStatus.initial,
        selectedService: AppStrings.cab,
        isCabPressed: false,
        isAutoPressed: false,
      );

  TravelState copyWith({
    TravelStatus? status,
    String? userName,
    String? selectedService,
    bool? isCabPressed,
    bool? isAutoPressed,
    String? errorMessage,
  }) {
    return TravelState(
      status: status ?? this.status,
      userName: userName ?? this.userName,
      selectedService: selectedService ?? this.selectedService,
      isCabPressed: isCabPressed ?? this.isCabPressed,
      isAutoPressed: isAutoPressed ?? this.isAutoPressed,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        userName,
        selectedService,
        isCabPressed,
        isAutoPressed,
        errorMessage
      ];
}
