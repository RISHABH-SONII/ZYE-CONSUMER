abstract class TravelEvent {}

class LoadUserData extends TravelEvent {}

class SelectService extends TravelEvent {
  final String serviceType;

  SelectService(this.serviceType);
}

class CabPressed extends TravelEvent {}

class AutoPressed extends TravelEvent {}
