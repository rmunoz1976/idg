import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  late final SharedPreferences _prefs;

  // Constructor privado
  StorageService._internal();

  // Factory constructor para uso externo
  factory StorageService() => _instance;

  // Método de inicialización asíncrona
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveToken(String token) async {
    await _prefs.setString('auth_token', token);
  }

  Future<void> saveCompanyId(int idCompany) async {
    await _prefs.setInt('id_empresa', idCompany);
  }

  Future<void> saveUserId(int idUser) async {
    await _prefs.setInt('userId', idUser);
  }

  Future<void> saveUserName(String userName) async {
    await _prefs.setString('username', userName);
  }

  Future<void> saveUserEmail(String userEmail) async {
    await _prefs.setString('email', userEmail);
  }

  Future<void> saveUserCryptoPassword(String cryptoPassword) async {
    await _prefs.setString('cryptoPassword', cryptoPassword);
  }

  Future<void> saveRole(String userRole) async {
    await _prefs.setString('role', userRole);
  }

  String? getToken() => _prefs.getString('auth_token');
  int? getCompanyId() => _prefs.getInt('id_empresa') ?? 0;
  int getUserId() => _prefs.getInt('userId') ?? 0;
  String getUserName() => _prefs.getString('username') ?? '';
  String getUserEmail() => _prefs.getString('email') ?? '';
  String getUserCryptoPassword() => _prefs.getString('cryptoPassword') ?? '';
  String getUserRole() => _prefs.getString('role') ?? '';

  // --- Limpieza de sesión ---
  Future<void> clearAuthData() async {
    await _prefs.remove('auth_token');
    await _prefs.remove('id_empresa');
    await _prefs.remove('userId');
    await _prefs.remove('username');
    await _prefs.remove('email');
    await _prefs.remove('cryptoPassword');
    await _prefs.remove('role');
  }

  // --- Verificación rápida de sesión ---
  bool hasSession() => getToken() != null;
}
