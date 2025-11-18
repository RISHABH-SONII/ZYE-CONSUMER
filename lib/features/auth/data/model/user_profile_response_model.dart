import 'dart:convert';

class UserProfileModel {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final dynamic passwordHash;
  final dynamic roles;
  final dynamic systemGeneratedOtp;
  final dynamic otpExpiration;
  final dynamic currentCity;
  final dynamic currentState;
  final dynamic currentCountry;
  final dynamic actualCreatedOn;
  final int? createdOn;

  UserProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.passwordHash,
    this.roles,
    this.systemGeneratedOtp,
    this.otpExpiration,
    this.currentCity,
    this.currentState,
    this.currentCountry,
    this.actualCreatedOn,
    this.createdOn,
  });

  UserProfileModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phoneNumber,
    dynamic passwordHash,
    dynamic roles,
    dynamic systemGeneratedOtp,
    dynamic otpExpiration,
    dynamic currentCity,
    dynamic currentState,
    dynamic currentCountry,
    dynamic actualCreatedOn,
    int? createdOn,
  }) =>
      UserProfileModel(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        passwordHash: passwordHash ?? this.passwordHash,
        roles: roles ?? this.roles,
        systemGeneratedOtp: systemGeneratedOtp ?? this.systemGeneratedOtp,
        otpExpiration: otpExpiration ?? this.otpExpiration,
        currentCity: currentCity ?? this.currentCity,
        currentState: currentState ?? this.currentState,
        currentCountry: currentCountry ?? this.currentCountry,
        actualCreatedOn: actualCreatedOn ?? this.actualCreatedOn,
        createdOn: createdOn ?? this.createdOn,
      );

  factory UserProfileModel.fromJson(String str) =>
      UserProfileModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory UserProfileModel.fromMap(Map<String, dynamic> json) =>
      UserProfileModel(
        id: json["id"]?.toString() ?? '',
        name: json["name"]?.toString() ?? '',
        email: json["email"]?.toString() ?? '',
        phoneNumber: json["phoneNumber"]?.toString() ?? '',
        passwordHash: json["passwordHash"],
        roles: json["roles"],
        systemGeneratedOtp: json["systemGeneratedOtp"],
        otpExpiration: json["otpExpiration"],
        currentCity: json["currentCity"],
        currentState: json["currentState"],
        currentCountry: json["currentCountry"],
        actualCreatedOn: json["actualCreatedOn"],
        createdOn: json["createdOn"],
      );

  Map<String, dynamic> toMap() => {
    "id": id,
    "name": name,
    "email": email,
    "phoneNumber": phoneNumber,
    "passwordHash": passwordHash,
    "roles": roles,
    "systemGeneratedOtp": systemGeneratedOtp,
    "otpExpiration": otpExpiration,
    "currentCity": currentCity,
    "currentState": currentState,
    "currentCountry": currentCountry,
    "actualCreatedOn": actualCreatedOn,
    "createdOn": createdOn,
  };
}
