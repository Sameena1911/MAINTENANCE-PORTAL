import 'package:http/http.dart' as http;
import 'dart:convert';

class PlantService {
  static const String baseUrl = 'http://localhost:3000/api';

  static Future<Map<String, dynamic>?> getPlantInfo(String plantCode) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/plant/$plantCode'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return data['data'];
        } else {
          print('Failed to get plant info: ${data['message']}');
          return null;
        }
      } else {
        print('HTTP Error: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error fetching plant info: $e');
      return null;
    }
  }

  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/plant/test-connection'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      } else {
        return false;
      }
    } catch (e) {
      print('Error testing connection: $e');
      return false;
    }
  }
}
