import 'package:flutter/material.dart';
import 'package:app/bases/widget/form_validators.dart';

class LoginModel {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier(false);
  final ValueNotifier<bool> isPasswordVisible = ValueNotifier(false);
  final ValueNotifier<String?> passwordError = ValueNotifier<String?>(null);

  /// Lista de cuentas de prueba para desarrollo
  static const List<String> testAccounts = [
    'hugoimp123Z@gmail.com',
    'mariaimp123Z@gmail.com',
    'juanimp123Z@gmail.com',
    'Maryimp123Z@gmail.com',
    'rickimp123Z@gmail.com',
    'fantasiaexp123Z@gmail.com',
    'macarenaexp123Z@gmail.com',
    'abcexp123Z@gmail.com',
    'anieexp123Z@gmail.com',
  ];

  void initControllers() {
    emailController.text = testAccounts.first;
    passwordController.clear();
  }

  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    isLoadingNotifier.dispose();
    isPasswordVisible.dispose();
    passwordError.dispose();
  }

  void setLoading(bool value) => isLoadingNotifier.value = value;

  void validatePassword(String value) {
    passwordError.value = FormValidators.validatePassword(value);
  }

  void handleTestAccountAutoFill(String value) {
    final username = value.replaceAll('@gmail.com', '');
    passwordController.text = username;
  }
}

class AuthResponse {
  final String? token;
  final String? type;
  final int? idUser;
  final String? username;
  final String? email;
  final String? cryptoPassword;
  final List<String>? rolesBC;
  final int? idEmpresa;
  final bool? success;
  final String? action;
  final String? code;
  final String? key;
  final String? description;
  final String? message;
  final String? detail;

  AuthResponse({
    this.token,
    this.type,
    this.idUser,
    this.username,
    this.email,
    this.cryptoPassword,
    this.rolesBC,
    this.idEmpresa,
    this.success,
    this.action,
    this.code,
    this.key,
    this.description,
    this.message,
    this.detail,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      token: json['token'],
      type: json['type'],
      idUser: json['idUser'],
      username: json['username'],
      email: json['email'],
      cryptoPassword: json['cryptoPassword'],
      rolesBC:
          json['rolesBC'] != null ? List<String>.from(json['rolesBC']) : null,
      idEmpresa: json['idEmpresa'],
      success: json['success'],
      action: json['action'],
      code: json['code'],
      key: json['key'],
      description: json['description'],
      message: json['message'],
      detail: json['detail'],
    );
  }

  bool get isSuccess => (success == true) && token != null;

  Map<String, dynamic> toJson() => {
    'token': token,
    'type': type,
    'idUser': idUser,
    'username': username,
    'email': email,
    'rolesBC': rolesBC,
    'idEmpresa': idEmpresa,
    'success': success,
    'action': action,
    'code': code,
    'key': key,
    'description': description,
    'message': message,
    'detail': detail,
  };
}
