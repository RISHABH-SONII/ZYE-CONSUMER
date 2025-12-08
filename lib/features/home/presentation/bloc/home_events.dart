import 'package:equatable/equatable.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => [];
}

class HomeStarted extends HomeEvent {}

class HomePageChanged extends HomeEvent {
  final int page;
  const HomePageChanged(this.page);

  @override
  List<Object?> get props => [page];
}

class HomeAutoScrollTriggered extends HomeEvent {}

class CarouselUserScrollStart extends HomeEvent {}
class CarouselUserScrollEnd extends HomeEvent {}