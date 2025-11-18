class StringResponseModel {
  final String token;

  StringResponseModel({required this.token});

  StringResponseModel copyWith({String? token}) =>
      StringResponseModel(token: token ?? this.token);

  /// Use when API returns a raw string token (not JSON)
  factory StringResponseModel.fromRaw(String str) =>
      StringResponseModel(token: str.trim());

  /// For cases where token might be part of a JSON map (rare)
  factory StringResponseModel.fromMap(Map<String, dynamic> json) =>
      StringResponseModel(token: json["token"]?.toString() ?? '');

  Map<String, dynamic> toMap() => {"token": token};

  String toJson() => token;
}
