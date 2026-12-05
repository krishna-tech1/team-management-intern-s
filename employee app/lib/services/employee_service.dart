import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/app_config.dart';
import 'api_client.dart';
import 'api_endpoints.dart';
import '../models/employee.dart';

class EmployeeService {
  final ApiClient _apiClient = ApiClient();

  Future<Employee> getEmployeeProfile() async {
    final response = await _apiClient.get(ApiEndpoints.employeeProfile);
    final data = jsonDecode(response.body);
    final payload = data['data'] ?? data;
    return Employee.fromJson(payload['employee'] ?? payload);
  }

  Future<Employee> updateProfile(Map<String, dynamic> updates) async {
    final response = await _apiClient.put(
      ApiEndpoints.updateProfile,
      body: updates,
    );
    final data = jsonDecode(response.body);
    final payload = data['data'] ?? data;
    return Employee.fromJson(payload['employee'] ?? payload);
  }

  Future<String> uploadProfilePicture(String localImagePath) async {
    final token = await _apiClient.getToken();
    final uri = Uri.parse('${AppConfig.apiBaseUrl}${ApiEndpoints.uploadAvatar}');
    final request = http.MultipartRequest('PUT', uri);
    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }
    request.headers['Accept'] = 'application/json';
    request.files.add(await http.MultipartFile.fromPath('profilePhoto', localImagePath));

    final streamedResponse = await request.send();
    final responseBody = await streamedResponse.stream.bytesToString();
    final data = jsonDecode(responseBody);
    if (streamedResponse.statusCode < 200 || streamedResponse.statusCode >= 300) {
      final msg = data['error']?['message'] ?? data['message'] ?? 'Profile photo upload failed';
      throw HttpException(msg.toString());
    }
    final payload = data['data'] ?? data;
    return payload['profilePictureUrl']?.toString() ?? payload['profilePhotoUrl']?.toString() ?? '';
  }

  Future<Map<String, dynamic>> getEmployeePerformance() async {
    final response = await _apiClient.get(ApiEndpoints.performance);
    final data = jsonDecode(response.body);
    return Map<String, dynamic>.from(data['data'] ?? data);
  }
}
