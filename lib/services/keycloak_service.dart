import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KeycloakService {
  static const FlutterAppAuth _appAuth = FlutterAppAuth();
  
  // Configuración de Keycloak - AJUSTA ESTOS VALORES SEGÚN TU SERVIDOR KEYCLOAK
  // 
  // Para desarrollo local con Docker:
  // - Android Emulator: usa 'http://10.0.2.2:8080'
  // - iOS Simulator: usa 'http://localhost:8080'
  // - Dispositivo físico: usa la IP de tu máquina (ej: 'http://192.168.1.100:8080')
  //
  // Para producción: usa HTTPS y tu dominio real
  static const String _issuer = 'http://localhost:8080/realms/master';
  static const String _clientId = 'flutter-app';
  static const String _redirectUrl = 'com.example.flutterapp://callback';
  static const String _discoveryUrl = '$_issuer/.well-known/openid-configuration';
  
  // Guardar token
  static Future<void> saveToken(String? accessToken, String? refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    if (accessToken != null) {
      await prefs.setString('access_token', accessToken);
    }
    if (refreshToken != null) {
      await prefs.setString('refresh_token', refreshToken);
    }
  }
  
  // Obtener token
  static Future<String?> getAccessToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_token');
  }
  
  // Limpiar tokens
  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }
  
  // Iniciar sesión
  static Future<AuthorizationTokenResponse?> login() async {
    try {
      final result = await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          _clientId,
          _redirectUrl,
          issuer: _issuer,
          discoveryUrl: _discoveryUrl,
          scopes: ['openid', 'profile', 'email'],
        ),
      );
      
      await saveToken(result.accessToken, result.refreshToken);
      return result;
    } catch (e) {
      print('Error en login: $e');
      return null;
    }
  }
  
  // Cerrar sesión
  static Future<void> logout() async {
    try {
      await _appAuth.endSession(
        EndSessionRequest(
          idTokenHint: null,
          postLogoutRedirectUrl: _redirectUrl,
          issuer: _issuer,
          discoveryUrl: _discoveryUrl,
        ),
      );
    } catch (e) {
      print('Error en logout: $e');
    } finally {
      await clearTokens();
    }
  }
  
  // Verificar si hay sesión activa
  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
