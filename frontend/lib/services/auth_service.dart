import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/user.dart';

class AuthService {
  static const String sapBaseUrl = 'http://AZKTLDS5CP.kcloud.com:8000/sap/opu/odata/SAP/ZMP_ODATA_SRV';
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  
  // Storage keys
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // Login user with SAP backend
  static Future<Map<String, dynamic>> login(String userId, String password) async {
    try {
      // Call our Node.js backend proxy instead of direct SAP access
      final response = await http.post(
        Uri.parse('http://localhost:3000/api/auth/sap-login'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'userId': userId,
          'password': password,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          // Parse user data from backend response
          final userData = data['user'];
          final sapData = data['sapData']; // Get SAP data from response
          
          final user = User(
            id: userData['id'],
            email: userData['email'],
            name: userData['name'],
            role: userData['role'],
            createdAt: DateTime.parse(userData['createdAt']),
            sapData: sapData, // Include SAP data
          );
          
          // Store authentication data
          await _storage.write(key: _tokenKey, value: data['token']);
          await _storage.write(key: _userKey, value: json.encode(user.toJson()));
          
          return {
            'success': true,
            'user': user,
            'token': data['token'],
            'message': data['message'],
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Login failed',
          };
        }
      } else if (response.statusCode == 401) {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Invalid credentials. Please check your User ID and Password.',
        };
      } else {
        final errorData = json.decode(response.body);
        return {
          'success': false,
          'message': errorData['message'] ?? 'Server error. Please try again later.',
        };
      }
    } catch (e) {
      print('Login Error: $e');
      return {
        'success': false,
        'message': 'Network error. Please check your connection and try again.',
      };
    }
  }



  // Register user - Not needed for SAP integration, but keeping for completeness
  static Future<Map<String, dynamic>> register(String name, String email, String password) async {
    // SAP systems typically don't allow self-registration
    // This would need to be handled by SAP administrators
    return {
      'success': false,
      'message': 'Registration not available. Please contact your system administrator.',
    };
  }

  // Get stored token
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // Get stored user
  static Future<User?> getStoredUser() async {
    try {
      final userJson = await _storage.read(key: _userKey);
      if (userJson != null) {
        final userData = json.decode(userJson);
        return User.fromJson(userData);
      }
    } catch (e) {
      print('Error getting stored user: $e');
    }
    return null;
  }

  // Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    final user = await getStoredUser();
    return token != null && user != null;
  }

  // Logout user
  static Future<void> logout() async {
    try {
      // For SAP, we might not need to call the backend for logout
      // Just clear local storage
      print('Logging out user');
    } catch (e) {
      print('Error during logout: $e');
    } finally {
      // Always clear local storage
      await _storage.delete(key: _tokenKey);
      await _storage.delete(key: _userKey);
    }
  }

  // Get auth headers for API calls
  static Future<Map<String, String>> getAuthHeaders() async {
    final token = await getToken();
    final headers = {'Content-Type': 'application/json'};
    
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    
    return headers;
  }

  // Refresh token - Not typically needed for SAP OData services
  static Future<bool> refreshToken() async {
    // SAP OData services typically use session-based authentication
    // Token refresh would depend on your specific SAP setup
    return true; // Assume token is still valid
  }
}
