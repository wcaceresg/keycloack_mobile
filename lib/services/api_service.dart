import 'dart:convert';
import 'package:http/http.dart' as http;
import 'keycloak_service.dart';

class ApiService {
  // API de prueba - JSONPlaceholder (no requiere autenticación)
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';
  
  // Ejemplo de API que requiere autenticación (ajusta según tu API)
  // static const String protectedApiUrl = 'https://your-api.com/api';
  
  // Obtener posts de la API de prueba
  static Future<List<dynamic>> getPosts() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body) as List;
      } else {
        throw Exception('Error al obtener posts: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error en la petición: $e');
    }
  }
  
  // Obtener un post específico
  static Future<Map<String, dynamic>> getPost(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/posts/$id'),
        headers: {'Content-Type': 'application/json'},
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Error al obtener post: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error en la petición: $e');
    }
  }
  
  // Ejemplo de llamada a API protegida con token de Keycloak
  static Future<dynamic> getProtectedData() async {
    try {
      final token = await KeycloakService.getAccessToken();
      
      if (token == null) {
        throw Exception('No hay token de acceso disponible');
      }
      
      // Descomenta y ajusta cuando tengas una API protegida
      /*
      final response = await http.get(
        Uri.parse('$protectedApiUrl/data'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error: ${response.statusCode}');
      }
      */
      
      // Por ahora retornamos datos de ejemplo
      return {
        'message': 'Esta sería una llamada a API protegida',
        'token': token.substring(0, 20) + '...',
        'note': 'Configura tu API protegida en api_service.dart'
      };
    } catch (e) {
      throw Exception('Error en la petición protegida: $e');
    }
  }
}
