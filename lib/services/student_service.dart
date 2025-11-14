// services/student_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class StudentService {
  static const String baseUrl = "http://172.23.179.252:8000/api";

  static Future<Map<String, dynamic>> getStudents({String? search}) async {
    String url = "$baseUrl/students";
    if (search != null && search.isNotEmpty) {
      url += "?search=$search";
    }

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer ${AuthService.token}"
        },
      );

      print('Response status: ${response.statusCode}'); // Debug
      print('Response body: ${response.body}'); // Debug

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // La API ya devuelve {success: true, data: {...}}
        // Solo necesitamos verificar el éxito y devolver los datos directamente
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
          'message': errorData['message'] ?? 'Error al cargar estudiantes'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  static Future<Map<String, dynamic>> getStudentReport(
      String documentNumber) async {
    final url = Uri.parse("$baseUrl/students/report?search=$documentNumber");

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer ${AuthService.token}"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {'success': true, 'data': data['data']};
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
          'message': errorData['message'] ?? 'Error al cargar reporte'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  static Future<Map<String, dynamic>> getStudentById(int id) async {
    final url = Uri.parse("$baseUrl/students/$id");

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer ${AuthService.token}"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {'success': true, 'data': data['data']};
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
          'message': errorData['message'] ?? 'Error al cargar estudiante'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }

  // services/student_service.dart - Agregar este método
  static Future<Map<String, dynamic>> getStudentNovelties(int studentId) async {
    final url = Uri.parse("$baseUrl/students/$studentId");

    try {
      final response = await http.get(
        url,
        headers: {"Authorization": "Bearer ${AuthService.token}"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return {'success': true, 'data': data['data']};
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
          'message': errorData['message'] ?? 'Error al cargar estudiante'
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Error de conexión: $e'};
    }
  }
}
