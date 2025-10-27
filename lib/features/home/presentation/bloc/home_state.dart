import 'package:equatable/equatable.dart';

class HomeState extends Equatable {
  final String? userName;
  final String? userPhone;
  final bool isLoading;
  final int currentPage;
  final List<String> carouselImages;


  const HomeState({
    this.userName,
    this.userPhone,
    this.isLoading = true,
    this.currentPage = 0,
    this.carouselImages = const [],
  });

  HomeState copyWith({
    String? userName,
    String? userPhone,
    bool? isLoading,
    int? currentPage,
    List<String>? carouselImages,

  }) {
    return HomeState(
      userName: userName ?? this.userName,
      userPhone: userPhone ?? this.userPhone,
      isLoading: isLoading ?? this.isLoading,
      currentPage: currentPage ?? this.currentPage,
      carouselImages: carouselImages ?? this.carouselImages,

    );
  }

  @override
  List<Object?> get props => [userName, userPhone, isLoading, currentPage,carouselImages];
}
