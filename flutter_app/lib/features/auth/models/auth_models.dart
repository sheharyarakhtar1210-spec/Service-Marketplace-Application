import 'package:service_marketplace/core/models/user_model.dart';

class LoginRequest {
  final String phone;

  const LoginRequest({
    required this.phone,
  });

  Map<String, dynamic> toJson() => {
        'phone': phone,
      };

  factory LoginRequest.fromJson(Map<String, dynamic> json) {
    return LoginRequest(
      phone: json['phone'] as String,
    );
  }
}

class SignupRequest {
  final String phone;
  final String name;
  final String? email;
  final String role;

  const SignupRequest({
    required this.phone,
    required this.name,
    this.email,
    this.role = 'client',
  });

  Map<String, dynamic> toJson() => {
        'phone': phone,
        'name': name,
        'email': email,
        'role': role,
      };

  factory SignupRequest.fromJson(Map<String, dynamic> json) {
    return SignupRequest(
      phone: json['phone'] as String,
      name: json['name'] as String,
      email: json['email'] as String?,
      role: json['role'] as String? ?? 'client',
    );
  }
}

class AuthResponse {
  final String token;
  final User user;
  final String message;

  const AuthResponse({
    required this.token,
    required this.user,
    required this.message,
  });

  Map<String, dynamic> toJson() => {
        'token': token,
        'user': user.toJson(),
        'message': message,
      };

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'] as String,
      user: User.fromJson(json['user'] as Map<String, dynamic>),
      message: json['message'] as String? ?? '',
    );
  }
}
