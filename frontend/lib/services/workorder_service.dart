import 'dart:convert';
import 'package:http/http.dart' as http;

class WorkOrderService {
  static const String baseUrl = 'http://localhost:3000';

  static Future<List<dynamic>> getWorkOrders() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/workorders'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data as List<dynamic>;
      } else {
        throw Exception('Failed to load work orders: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching work orders: $e');
      throw Exception('Failed to connect to server');
    }
  }
}
