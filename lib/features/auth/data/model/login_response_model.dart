import 'dart:convert';

class LoginResponseModel {
  final String message;
  final bool isNewUser;

  LoginResponseModel({
    required this.message,
    required this.isNewUser,
  });

  LoginResponseModel copyWith({
    String? message,
    bool? isNewUser,
  }) =>
      LoginResponseModel(
        message: message ?? this.message,
        isNewUser: isNewUser ?? this.isNewUser,
      );

  factory LoginResponseModel.fromJson(String str) =>
      LoginResponseModel.fromMap(json.decode(str));

  String toJson() => json.encode(toMap());

  factory LoginResponseModel.fromMap(Map<String, dynamic> json) => LoginResponseModel(
    message: json["message"]?.toString() ?? '',
    isNewUser: json["isNewUser"] ?? false,
  );

  Map<String, dynamic> toMap() => {
    "message": message,
    "isNewUser": isNewUser,
  };
}
