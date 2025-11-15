class RecentRide {
  final String pickupText;
  final double pickupLat;
  final double pickupLng;

  final String dropText;
  final double dropLat;
  final double dropLng;

  RecentRide({
    required this.pickupText,
    required this.pickupLat,
    required this.pickupLng,
    required this.dropText,
    required this.dropLat,
    required this.dropLng,
  });

  Map<String, dynamic> toJson() => {
    "pickupText": pickupText,
    "pickupLat": pickupLat,
    "pickupLng": pickupLng,
    "dropText": dropText,
    "dropLat": dropLat,
    "dropLng": dropLng,
  };

  factory RecentRide.fromJson(Map<String, dynamic> json) => RecentRide(
    pickupText: json["pickupText"],
    pickupLat: json["pickupLat"],
    pickupLng: json["pickupLng"],
    dropText: json["dropText"],
    dropLat: json["dropLat"],
    dropLng: json["dropLng"],
  );
}
