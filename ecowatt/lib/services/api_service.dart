import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // Use 127.0.0.1 for Web/Desktop, or 10.0.2.2 for Android Emulator
  static const String baseUrl = 'http://127.0.0.1:5000';

  static Future<Map<String, dynamic>> getPrediction({
    required double acHours,
    required double fridgeUsage,
    required double fanUsage,
    required double solarGeneration,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/predict'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'AC_hours': acHours,
        'Fridge_usage': fridgeUsage,
        'Fan_usage': fanUsage,
        'Solar_generation': solarGeneration,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get prediction');
    }
  }

  static Future<Map<String, dynamic>> checkLeak({
    required double unitsConsumed,
    required double acHours,
    required double fridgeUsage,
    required double fanUsage,
    required double solarGeneration,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/leak'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'Units_consumed': unitsConsumed,
        'AC_hours': acHours,
        'Fridge_usage': fridgeUsage,
        'Fan_usage': fanUsage,
        'Solar_generation': solarGeneration,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to check leak');
    }
  }

  static Future<Map<String, dynamic>> getCoachTip({
    required double acHours,
    required double fridgeUsage,
    required double fanUsage,
    required double solarGeneration,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/coach'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'AC_hours': acHours,
        'Fridge_usage': fridgeUsage,
        'Fan_usage': fanUsage,
        'Solar_generation': solarGeneration,
      }),
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get coach tip');
    }
  }
}
