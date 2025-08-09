import 'package:http/http.dart' as http;
import 'dart:convert';

class NotificationService {
  static const String baseUrl = 'http://localhost:3000/api';

  static Future<List<Map<String, dynamic>>> getNotifications([String plantCode = '0001']) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notifications/$plantCode'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['data'] != null) {
          return List<Map<String, dynamic>>.from(data['data']);
        } else {
          print('Failed to get notifications: ${data['message']}');
          return [];
        }
      } else {
        print('HTTP Error: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching notifications: $e');
      return [];
    }
  }

  static Future<bool> testConnection() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notifications/test/connection'),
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
      print('Error testing notification connection: $e');
      return false;
    }
  }
}
