import 'dart:convert';

import 'package:app/bases/Strings/base_ui_strings.dart';
import 'package:app/core/constans/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/core/services/storage_service.dart';
import 'package:app/crypto/aes_crypto.dart';
import 'package:app/presentation/screens/home/home_page.dart';
import 'package:app/utils/logs/logger.dart';
import 'login_model.dart';

class LoginServices {
  static String get _authBaseUrl => AppConst.authUrl;
  final _textStrings = const LoginStrings();
  final _storageService = Get.find<StorageService>();

  Future<void> handleLogin(BuildContext context, String email, String password, LoginModel model) async {
    try {
      final encryptedEmail = AESCrypto.encryptField(email);
      final encryptedPassword = AESCrypto.encryptField(password);
      final encryptedData = {'email': encryptedEmail, 'password': encryptedPassword};

      final response = await _signInEncrypted(encryptedData);

      if (response.isSuccess) {
        await _saveUserData(response);

        if (context.mounted) {
          await _handleSuccessfulLogin(context, response);
        }
      } else {
        await _storageService.clearAuthData();

        if (context.mounted) {
          _showErrorSnackbar(context, response.message ?? response.description ?? _textStrings.unknownError);
        }
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      await _storageService.clearAuthData();

      if (context.mounted) {
        _showErrorSnackbar(context, e.toString());
      }
    }
  }

  Future<void> _saveUserData(AuthResponse response) async {
    await _storageService.saveToken(response.token!);

    if (response.idEmpresa != null) {
      await _storageService.saveCompanyId(response.idEmpresa!);
    }

    if (response.idUser != null) {
      await _storageService.saveUserId(response.idUser!);
    }

    if (response.username != null) {
      await _storageService.saveUserName(response.username!);
    }

    if (response.email != null) {
      await _storageService.saveUserEmail(response.email!);
    }

    if (response.cryptoPassword != null) {
      await _storageService.saveUserCryptoPassword(response.cryptoPassword!);
    }

    if (response.rolesBC?.isNotEmpty ?? false) {
      await _storageService.saveRole(response.rolesBC!.first);
    }
  }

  Future<void> _handleSuccessfulLogin(BuildContext context, AuthResponse response) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_textStrings.authTokenKey, response.token!);
      await prefs.setInt('userId', response.idUser!);
      await prefs.setString('username', response.username!);
      await prefs.setString('email', response.email!);

      if (!context.mounted) return;

      final welcomeData = _determineWelcomeMessageAndRole(response);
      final welcomeMessage = welcomeData.$1;
      final role = welcomeData.$2;

      if (role != null) {
        await prefs.setString('role', role);
      }

      // Verificación antes de mostrar snackbar
      if (context.mounted) {
        _showWelcomeSnackbar(context: context, username: response.username!, welcomeMessage: welcomeMessage);

        // Navegación solo si el contexto sigue montado
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const HomePage()));
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');

      if (context.mounted) {
        _showErrorSnackbar(context, 'Ocurrió un error durante el inicio de sesión');
      }
    }
  }

  (String, String?) _determineWelcomeMessageAndRole(AuthResponse response) {
    if (response.rolesBC?.contains('ROLE_EXPLORER') ?? false) {
      return (_textStrings.welcomeExplorer, 'ROLE_EXPLORER');
    } else if (response.rolesBC?.contains('ROLE_EXPORT') ?? false) {
      return (_textStrings.welcomeExport, 'ROLE_EXPORT');
    } else if (response.rolesBC?.contains('ROLE_IMPORT') ?? false) {
      return (_textStrings.welcomeImport, 'ROLE_IMPORT');
    }
    return (_textStrings.welcomeDefault, null);
  }

  void _showWelcomeSnackbar({required BuildContext context, required String username, required String welcomeMessage}) {
    Get.snackbar(
      '${_textStrings.welcomeTitlePrefix}$username',
      welcomeMessage,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_textStrings.errorPrefix}$message')));
  }

  Future<AuthResponse> _signInEncrypted(Map<String, String> encryptedData) async {
    final url = Uri.parse('$_authBaseUrl${AppConst.signinUrl}');

    try {
      final response = await http.post(url, headers: {'Content-Type': _textStrings.contentTypeJson}, body: jsonEncode(encryptedData));

      if (response.statusCode == 200) {
        return AuthResponse.fromJson(jsonDecode(response.body));
      } else {
        try {
          return AuthResponse.fromJson(jsonDecode(response.body));
        } catch (e) {
          Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
          return AuthResponse(success: false, message: '${_textStrings.parsingErrorMessage} ${response.statusCode}: ${response.reasonPhrase}');
        }
      }
    } catch (e) {
      Logger.err('${AppConst.step}ERR', 'Error: ${e.toString()}');
      return AuthResponse(success: false, message: '${_textStrings.networkErrorMessage}: ${e.toString()}');
    }
  }
}
