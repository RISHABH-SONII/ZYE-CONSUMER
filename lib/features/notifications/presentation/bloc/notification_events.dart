import 'package:equatable/equatable.dart';

abstract class NotificationEvents extends Equatable{
  const NotificationEvents();

  @override
  List<Object?> get props => [];
}

class LoadUserData extends NotificationEvents {}

class RefreshUserData extends NotificationEvents {}