// import 'dart:convert';
//
// class AssignmentResponse {
//   final AssignmentStatus? status;
//
//   AssignmentResponse({this.status});
//
//   factory AssignmentResponse.fromJson(Map<String, dynamic> json) {
//     return AssignmentResponse(
//       status: json['status'] != null
//           ? AssignmentStatus.fromJson(json['status'] as Map<String, dynamic>)
//           : null,
//     );
//   }
// }
//
// class AssignmentStatus {
//   final String? otp;
//   final String? status;        // e.g. "ASSIGNED"
//   final String? assignedTo;    // driver id
//   final DateTime? timestamp;
//
//   /// Raw details as a map (whether it came as string or object)
//   final Map<String, dynamic>? rawDetails;
//
//   /// Parsed driver details
//   final DriverDetails? driver;
//
//   AssignmentStatus({
//     this.otp,
//     this.status,
//     this.assignedTo,
//     this.timestamp,
//     this.rawDetails,
//     this.driver,
//   });
//
//   factory AssignmentStatus.fromJson(Map<String, dynamic> json) {
//     final detailsValue = json['details'];
//     Map<String, dynamic>? detailsMap;
//
//     // Support BOTH old and new structures:
//     // 1) old: "details": "{\"id\":\"...\" ... }"  (String)
//     // 2) new: "details": { "id": "...", ... }    (Map)
//     if (detailsValue is String) {
//       if (detailsValue.isNotEmpty) {
//         try {
//           detailsMap = jsonDecode(detailsValue) as Map<String, dynamic>;
//         } catch (e) {
//           print('Failed to decode string details: $e');
//         }
//       }
//     } else if (detailsValue is Map<String, dynamic>) {
//       detailsMap = detailsValue;
//     }
//
//     DriverDetails? driver;
//     if (detailsMap != null) {
//       try {
//         driver = DriverDetails.fromJson(detailsMap);
//       } catch (e) {
//         print('Failed to parse driver details: $e');
//       }
//     }
//
//     return AssignmentStatus(
//       otp: json['otp'] as String?,
//       status: json['status'] as String?,
//       assignedTo: json['assignedTo'] as String?,
//       timestamp: json['timestamp'] != null
//           ? DateTime.tryParse(json['timestamp'] as String)
//           : null,
//       rawDetails: detailsMap,
//       driver: driver,
//     );
//   }
// }
//
// class DriverDetails {
//   final String? id;
//   final String? name;
//   final String? phoneNumber;
//   final String? email;
//   final bool? phoneVerified;
//   final String? detailedAddress;
//   final String? city;
//   final List<String>? roles;
//   final String? status;
//   final String? kycStatus;
//
//   DriverDetails({
//     this.id,
//     this.name,
//     this.phoneNumber,
//     this.email,
//     this.phoneVerified,
//     this.detailedAddress,
//     this.city,
//     this.roles,
//     this.status,
//     this.kycStatus,
//   });
//
//   factory DriverDetails.fromJson(Map<String, dynamic> json) {
//     return DriverDetails(
//       id: json['id'] as String?,
//       name: json['name'] as String?,
//       phoneNumber: json['phoneNumber'] as String?,
//       email: json['email'] as String?,
//       phoneVerified: json['phoneVerified'] as bool?,
//       detailedAddress: json['detailedAddress'] as String?,
//       city: json['city'] as String?,
//       roles: (json['roles'] as List<dynamic>?)
//           ?.map((e) => e.toString())
//           .toList(),
//       status: json['status'] as String?,
//       kycStatus: json['kycStatus'] as String?,
//     );
//   }
// }

// class AssignmentResponse {
//   final AssignmentStatus? status;
//
//   AssignmentResponse({this.status});
//
//   factory AssignmentResponse.fromJson(Map<String, dynamic> json) {
//     return AssignmentResponse(
//       status: json['status'] != null
//           ? AssignmentStatus.fromJson(json['status'] as Map<String, dynamic>)
//           : null,
//     );
//   }
// }
//
// class AssignmentStatus {
//   final String? otp;
//   final String? status;
//   final String? assignedTo;
//   final DateTime? timestamp;
//
//   final DriverDetails? driverDetails;
//   final ConsumerDetails? consumerDetails;
//
//   AssignmentStatus({
//     this.otp,
//     this.status,
//     this.assignedTo,
//     this.timestamp,
//     this.driverDetails,
//     this.consumerDetails,
//   });
//
//   factory AssignmentStatus.fromJson(Map<String, dynamic> json) {
//     return AssignmentStatus(
//       otp: json['otp'] as String?,
//       status: json['status'] as String?,
//       assignedTo: json['assignedTo'] as String?,
//       timestamp: json['timestamp'] != null
//           ? DateTime.tryParse(json['timestamp'])
//           : null,
//
//       driverDetails: json['driverDetails'] != null
//           ? DriverDetails.fromJson(json['driverDetails'])
//           : null,
//
//       consumerDetails: json['consumerDetails'] != null
//           ? ConsumerDetails.fromJson(json['consumerDetails'])
//           : null,
//     );
//   }
// }
//
// class DriverDetails {
//   final String? id;
//   final String? name;
//   final String? phoneNumber;
//   final String? email;
//   final bool? phoneVerified;
//   final String? detailedAddress;
//   final String? city;
//   final List<String>? roles;
//   final String? status;
//   final String? kycStatus;
//   final List<String>? documentUrls;
//   final List<VehicleInfo>? vehicles;
//
//   DriverDetails({
//     this.id,
//     this.name,
//     this.phoneNumber,
//     this.email,
//     this.phoneVerified,
//     this.detailedAddress,
//     this.city,
//     this.roles,
//     this.status,
//     this.kycStatus,
//     this.documentUrls,
//     this.vehicles,
//   });
//
//   factory DriverDetails.fromJson(Map<String, dynamic> json) {
//     return DriverDetails(
//       id: json['id'],
//       name: json['name'],
//       phoneNumber: json['phoneNumber'],
//       email: json['email'],
//       phoneVerified: json['phoneVerified'],
//       detailedAddress: json['detailedAddress'],
//       city: json['city'],
//       roles: (json['roles'] as List?)?.map((e) => e.toString()).toList(),
//       status: json['status'],
//       kycStatus: json['kycStatus'],
//       documentUrls: (json['documentUrls'] as List?)
//           ?.map((e) => e.toString())
//           .toList(),
//       vehicles: (json['vehicles'] as List?)
//           ?.map((v) => VehicleInfo.fromJson(v))
//           .toList(),
//     );
//   }
// }
//
// class VehicleInfo {
//   final String? model;
//   final String? registrationNumber;
//
//   VehicleInfo({
//     this.model,
//     this.registrationNumber,
//   });
//
//   factory VehicleInfo.fromJson(Map<String, dynamic> json) {
//     return VehicleInfo(
//       model: json['model'],
//       registrationNumber: json['registrationNumber'],
//     );
//   }
// }
//
// class ConsumerDetails {
//   final String? name;
//   final String? phoneNumber;
//   final String? email;
//
//   ConsumerDetails({
//     this.name,
//     this.phoneNumber,
//     this.email,
//   });
//
//   factory ConsumerDetails.fromJson(Map<String, dynamic> json) {
//     return ConsumerDetails(
//       name: json['name'],
//       phoneNumber: json['phoneNumber'],
//       email: json['email'],
//     );
//   }
// }

// class AssignmentResponse {
//   final AssignmentStatus? status;
//
//   AssignmentResponse({this.status});
//
//   factory AssignmentResponse.fromJson(Map<String, dynamic> json) {
//     return AssignmentResponse(
//       status: json['status'] != null
//           ? AssignmentStatus.fromJson(json['status'])
//           : null,
//     );
//   }
// }
//
// class AssignmentStatus {
//   final String? otp;
//   final String? status;
//   final String? assignedTo;
//   final DateTime? timestamp;
//
//   final DriverDetails? driverDetails;
//   final ConsumerDetails? consumerDetails;
//   final DriverLiveLocation? driverLiveLocation;
//
//   AssignmentStatus({
//     this.otp,
//     this.status,
//     this.assignedTo,
//     this.timestamp,
//     this.driverDetails,
//     this.consumerDetails,
//     this.driverLiveLocation,
//   });
//
//   factory AssignmentStatus.fromJson(Map<String, dynamic> json) {
//     return AssignmentStatus(
//       otp: json['otp'],
//       status: json['status'],
//       assignedTo: json['assignedTo'],
//       timestamp: json['timestamp'] != null
//           ? DateTime.tryParse(json['timestamp'])
//           : null,
//
//       driverDetails: json['driverDetails'] != null
//           ? DriverDetails.fromJson(json['driverDetails'])
//           : null,
//
//       consumerDetails: json['consumerDetails'] != null
//           ? ConsumerDetails.fromJson(json['consumerDetails'])
//           : null,
//
//       driverLiveLocation: json['driverLiveLocation'] != null
//           ? DriverLiveLocation.fromJson(json['driverLiveLocation'])
//           : null,
//     );
//   }
// }
//
// class DriverDetails {
//   final String? id;
//   final String? name;
//   final String? phoneNumber;
//   final String? email;
//   final bool? phoneVerified;
//   final String? detailedAddress;
//   final String? city;
//   final List<String>? roles;
//   final String? status;
//   final String? kycStatus;
//   final List<String>? documentUrls;
//   final List<VehicleInfo>? vehicles;
//
//   DriverDetails({
//     this.id,
//     this.name,
//     this.phoneNumber,
//     this.email,
//     this.phoneVerified,
//     this.detailedAddress,
//     this.city,
//     this.roles,
//     this.status,
//     this.kycStatus,
//     this.documentUrls,
//     this.vehicles,
//   });
//
//   factory DriverDetails.fromJson(Map<String, dynamic> json) {
//     return DriverDetails(
//       id: json['id'],
//       name: json['name'],
//       phoneNumber: json['phoneNumber'],
//       email: json['email'],
//       phoneVerified: json['phoneVerified'],
//       detailedAddress: json['detailedAddress'],
//       city: json['city'],
//       roles: (json['roles'] as List?)?.map((e) => e.toString()).toList(),
//       status: json['status'],
//       kycStatus: json['kycStatus'],
//       documentUrls:
//       (json['documentUrls'] as List?)?.map((e) => e.toString()).toList(),
//       vehicles: (json['vehicles'] as List?)
//           ?.map((v) => VehicleInfo.fromJson(v))
//           .toList(),
//     );
//   }
// }
//
// class VehicleInfo {
//   final String? model;
//   final String? registrationNumber;
//
//   VehicleInfo({this.model, this.registrationNumber});
//
//   factory VehicleInfo.fromJson(Map<String, dynamic> json) {
//     return VehicleInfo(
//       model: json['model'],
//       registrationNumber: json['registrationNumber'],
//     );
//   }
// }
//
// class ConsumerDetails {
//   final String? name;
//   final String? phoneNumber;
//   final String? email;
//
//   ConsumerDetails({
//     this.name,
//     this.phoneNumber,
//     this.email,
//   });
//
//   factory ConsumerDetails.fromJson(Map<String, dynamic> json) {
//     return ConsumerDetails(
//       name: json['name'],
//       phoneNumber: json['phoneNumber'],
//       email: json['email'],
//     );
//   }
// }
//
// class DriverLiveLocation {
//   final String? driverId;
//   final String? vehicleId;
//   final double? latitude;
//   final double? longitude;
//   final String? timestamp;
//   final String? rideId;
//
//   DriverLiveLocation({
//     this.driverId,
//     this.vehicleId,
//     this.latitude,
//     this.longitude,
//     this.timestamp,
//     this.rideId,
//   });
//
//   factory DriverLiveLocation.fromJson(Map<String, dynamic> json) {
//     return DriverLiveLocation(
//       driverId: json['driverId'],
//       vehicleId: json['vehicleId'],
//       latitude: (json['latitude'] as num?)?.toDouble(),
//       longitude: (json['longitude'] as num?)?.toDouble(),
//       timestamp: json['timestamp'],
//       rideId: json['rideId'],
//     );
//   }
// }

class AssignmentStatus {
  final String? status;                 // PENDING, NO_DRIVERS_FOUND, ASSIGNED
  final String? otp;                    // For ASSIGNED
  final String? assignedTo;             // Driver ID
  final DateTime? timestamp;            // For PENDING / ASSIGNED

  final int? attempts;                  // For NO_DRIVERS_FOUND
  final DateTime? lastChecked;

  final DriverDetails? driverDetails;   // For ASSIGNED
  final ConsumerDetails? consumerDetails;
  final DriverLiveLocation? driverLiveLocation;

  AssignmentStatus({
    this.status,
    this.otp,
    this.assignedTo,
    this.timestamp,
    this.attempts,
    this.lastChecked,
    this.driverDetails,
    this.consumerDetails,
    this.driverLiveLocation,
  });

  factory AssignmentStatus.fromJson(Map<String, dynamic> json) {
    return AssignmentStatus(
      status: json["status"],
      otp: json["otp"],
      assignedTo: json["assignedTo"],

      timestamp: json["timestamp"] != null
          ? DateTime.tryParse(json["timestamp"])
          : null,

      attempts: json["attempts"],
      lastChecked: json["lastChecked"] != null
          ? DateTime.tryParse(json["lastChecked"])
          : null,

      driverDetails: json["driverDetails"] != null
          ? DriverDetails.fromJson(json["driverDetails"])
          : null,

      consumerDetails: json["consumerDetails"] != null
          ? ConsumerDetails.fromJson(json["consumerDetails"])
          : null,

      driverLiveLocation: json["driverLiveLocation"] != null
          ? DriverLiveLocation.fromJson(json["driverLiveLocation"])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "status": status,
      "otp": otp,
      "assignedTo": assignedTo,
      "timestamp": timestamp?.toIso8601String(),
      "attempts": attempts,
      "lastChecked": lastChecked?.toIso8601String(),
      "driverDetails": driverDetails?.toJson(),
      "consumerDetails": consumerDetails?.toJson(),
      "driverLiveLocation": driverLiveLocation?.toJson(),
    };
  }
}

class DriverDetails {
  final String? id;
  final String? name;
  final String? phoneNumber;
  final String? email;
  final bool? phoneVerified;
  final String? detailedAddress;
  final String? city;
  final List<String>? roles;
  final String? status;
  final String? kycStatus;
  final List<String>? documentUrls;
  final List<VehicleInfo>? vehicles;

  DriverDetails({
    this.id,
    this.name,
    this.phoneNumber,
    this.email,
    this.phoneVerified,
    this.detailedAddress,
    this.city,
    this.roles,
    this.status,
    this.kycStatus,
    this.documentUrls,
    this.vehicles,
  });

  factory DriverDetails.fromJson(Map<String, dynamic> json) {
    return DriverDetails(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      email: json['email'],
      phoneVerified: json['phoneVerified'],
      detailedAddress: json['detailedAddress'],
      city: json['city'],
      roles: (json['roles'] as List?)?.map((e) => e.toString()).toList(),
      status: json['status'],
      kycStatus: json['kycStatus'],
      documentUrls:
      (json['documentUrls'] as List?)?.map((e) => e.toString()).toList(),
      vehicles: (json['vehicles'] as List?)
          ?.map((v) => VehicleInfo.fromJson(v))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "name": name,
      "phoneNumber": phoneNumber,
      "email": email,
      "phoneVerified": phoneVerified,
      "detailedAddress": detailedAddress,
      "city": city,
      "roles": roles,
      "status": status,
      "kycStatus": kycStatus,
      "documentUrls": documentUrls,
      "vehicles": vehicles?.map((v) => v.toJson()).toList(),
    };
  }
}

class VehicleInfo {
  final String? model;
  final String? registrationNumber;

  VehicleInfo({this.model, this.registrationNumber});

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      model: json['model'],
      registrationNumber: json['registrationNumber'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "model": model,
      "registrationNumber": registrationNumber,
    };
  }
}

class ConsumerDetails {
  final String? name;
  final String? phoneNumber;
  final String? email;

  ConsumerDetails({
    this.name,
    this.phoneNumber,
    this.email,
  });

  factory ConsumerDetails.fromJson(Map<String, dynamic> json) {
    return ConsumerDetails(
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      email: json['email'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "name": name,
      "phoneNumber": phoneNumber,
      "email": email,
    };
  }
}

class DriverLiveLocation {
  final String? driverId;
  final String? vehicleId;
  final double? latitude;
  final double? longitude;
  final String? timestamp;
  final String? rideId;

  DriverLiveLocation({
    this.driverId,
    this.vehicleId,
    this.latitude,
    this.longitude,
    this.timestamp,
    this.rideId,
  });

  factory DriverLiveLocation.fromJson(Map<String, dynamic> json) {
    return DriverLiveLocation(
      driverId: json['driverId'],
      vehicleId: json['vehicleId'],
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      timestamp: json['timestamp'],
      rideId: json['rideId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "driverId": driverId,
      "vehicleId": vehicleId,
      "latitude": latitude,
      "longitude": longitude,
      "timestamp": timestamp,
      "rideId": rideId,
    };
  }
}