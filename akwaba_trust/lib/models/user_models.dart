import 'package:json_annotation/json_annotation.dart';

part 'user_models.g.dart';

@JsonSerializable()
class User {
  final int id;
  final String email;
  final String username;
  final String full_name;
  final String? phone;
  final String? avatar_url;
  final String role;
  final String status;
  final double tokens_balance;
  final DateTime created_at;

  User({
    required this.id,
    required this.email,
    required this.username,
    required this.full_name,
    this.phone,
    this.avatar_url,
    required this.role,
    required this.status,
    required this.tokens_balance,
    required this.created_at,
  });

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
  Map<String, dynamic> toJson() => _$UserToJson(this);
}

@JsonSerializable()
class LoginRequest {
  final String email;
  final String password;

  LoginRequest({required this.email, required this.password});

  factory LoginRequest.fromJson(Map<String, dynamic> json) => _$LoginRequestFromJson(json);
  Map<String, dynamic> toJson() => _$LoginRequestToJson(this);
}

@JsonSerializable()
class RegisterRequest {
  final String email;
  final String password;
  final String full_name;
  final String username;
  final String? phone;

  RegisterRequest({
    required this.email,
    required this.password,
    required this.full_name,
    required this.username,
    this.phone,
  });

  factory RegisterRequest.fromJson(Map<String, dynamic> json) => _$RegisterRequestFromJson(json);
  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);
}

@JsonSerializable()
class AuthResponse {
  final String access_token;
  final String token_type;
  final User user;

  AuthResponse({
    required this.access_token,
    required this.token_type,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => _$AuthResponseFromJson(json);
  Map<String, dynamic> toJson() => _$AuthResponseToJson(this);
}
