// services/novelty_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class NoveltyService {
  static const String baseUrl = "http://172.23.179.252:8000/api";

  static Future<Map<String, dynamic>> getNovelties(
      {String? search, String? type}) async {
    String query = '';
    if (search != null && search.isNotEmpty) query += 'search=$search&';
    if (type != null && type.isNotEmpty) query += 'type=$type&';

    final url = Uri.parse("$baseUrl/novelties?$query");

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer ${AuthService.token}"},
      );

      print('Novelties response status: ${response.statusCode}'); // Debug
      print('Novelties response body: ${response.body}'); // Debug

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // La API ya devuelve {success: true, data: {...}}
        if (data['success'] == true) {
          return {
            'success': true,
            'data': data['data']
          }; // <- data['data'] contiene la paginación
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Error en la respuesta'
          };
        }
      } else {
        final errorData = jsonDecode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Error al cargar novedades'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  static Future<Map<String, dynamic>> createNovelty(
      Map<String, dynamic> data) async {
    final url = Uri.parse("$baseUrl/novelties");

    try {
      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${AuthService.token}"
        },
        body: jsonEncode(data),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['success'] == true) {
          return {
            'success': true,
            'message': result['message'],
            'data': result['data']
          };
        } else {
          return {
            'success': false,
            'message': result['message'] ?? 'Error al crear novedad'
          };
        }
      } else {
        final error = jsonDecode(response.body);
        return {
          'success': false,
          'message': error['message'] ?? 'Error al crear novedad'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }
}
