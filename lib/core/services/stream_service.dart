import 'dart:async';

class RideRequestProvider {
  static final StreamController<Map<String, dynamic>> _rideStreamController =
  StreamController.broadcast();

  static Stream<Map<String, dynamic>> get rideStream =>
      _rideStreamController.stream;

  static void addRide(Map<String, dynamic> data) {
    _rideStreamController.add(data);
  }
}
