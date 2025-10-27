import 'package:equatable/equatable.dart';

class Language extends Equatable {
  final String code;
  final String name;

  const Language({required this.code, required this.name});

  @override
  List<Object?> get props => [code, name];

  Map<String, dynamic> toJson() => {'code': code, 'name': name};

  static Language fromJson(Map<String, dynamic> json) =>
      Language(code: json['code'] as String, name: json['name'] as String);
}
