import 'dart:convert';

class AssignmentResponseAuto {
  final AssignmentStatus? status;

  AssignmentResponseAuto({this.status});

  factory AssignmentResponseAuto.fromJson(Map<String, dynamic> json) {
    return AssignmentResponseAuto(
      status: json['status'] != null
          ? AssignmentStatus.fromJson(json['status'] as Map<String, dynamic>)
          : null,
    );
  }
}

class AssignmentStatus {
  final String? otp;
  final String? status;        // e.g. "ASSIGNED"
  final String? assignedTo;    // driver id
  final DateTime? timestamp;

  /// Raw details as a map (whether it came as string or object)
  final Map<String, dynamic>? rawDetails;

  /// Parsed driver details
  final DriverDetails? driver;

  AssignmentStatus({
    this.otp,
    this.status,
    this.assignedTo,
    this.timestamp,
    this.rawDetails,
    this.driver,
  });

  factory AssignmentStatus.fromJson(Map<String, dynamic> json) {
    final detailsValue = json['details'];
    Map<String, dynamic>? detailsMap;

    // Support BOTH old and new structures:
    // 1) old: "details": "{\"id\":\"...\" ... }"  (String)
    // 2) new: "details": { "id": "...", ... }    (Map)
    if (detailsValue is String) {
      if (detailsValue.isNotEmpty) {
        try {
          detailsMap = jsonDecode(detailsValue) as Map<String, dynamic>;
        } catch (e) {
          print('Failed to decode string details: $e');
        }
      }
    } else if (detailsValue is Map<String, dynamic>) {
      detailsMap = detailsValue;
    }

    DriverDetails? driver;
    if (detailsMap != null) {
      try {
        driver = DriverDetails.fromJson(detailsMap);
      } catch (e) {
        print('Failed to parse driver details: $e');
      }
    }

    return AssignmentStatus(
      otp: json['otp'] as String?,
      status: json['status'] as String?,
      assignedTo: json['assignedTo'] as String?,
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String)
          : null,
      rawDetails: detailsMap,
      driver: driver,
    );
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
  });

  factory DriverDetails.fromJson(Map<String, dynamic> json) {
    return DriverDetails(
      id: json['id'] as String?,
      name: json['name'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
      phoneVerified: json['phoneVerified'] as bool?,
      detailedAddress: json['detailedAddress'] as String?,
      city: json['city'] as String?,
      roles: (json['roles'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      status: json['status'] as String?,
      kycStatus: json['kycStatus'] as String?,
    );
  }
}
