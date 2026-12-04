import 'dart:convert';
import 'api_client.dart';
import 'api_endpoints.dart';
import '../models/attendance_model.dart';

class AttendanceService {
  final ApiClient _apiClient = ApiClient();

  Future<List<AttendanceModel>> getAttendanceHistory() async {
    final response = await _apiClient.get(ApiEndpoints.attendanceLogs);
    final data = jsonDecode(response.body);
    final payload = data['data'] ?? data;
    final List list = payload is List
        ? payload
        : (payload['records'] ?? payload['logs'] ?? payload['attendance'] ?? []);
    return list
        .map((item) => AttendanceModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<AttendanceModel> clockIn(AttendanceModel record) async {
    final response = await _apiClient.post(
      ApiEndpoints.clockIn,
      body: {
        'latitude': record.checkInLatitude,
        'longitude': record.checkInLongitude,
        'accuracy': record.locationAccuracy ?? 0.0,
      },
    );
    final data = jsonDecode(response.body);
    final payload = data['data'] ?? data;
    return AttendanceModel.fromJson(Map<String, dynamic>.from(payload['attendance'] ?? payload));
  }

  Future<AttendanceModel> clockOut(String attendanceId, Map<String, dynamic> updateData) async {
    final response = await _apiClient.post(
      ApiEndpoints.clockOut,
      body: {
        'latitude': updateData['checkOutLatitude'],
        'longitude': updateData['checkOutLongitude'],
      },
    );
    final data = jsonDecode(response.body);
    final payload = data['data'] ?? data;
    return AttendanceModel.fromJson(Map<String, dynamic>.from(payload['attendance'] ?? payload));
  }
}
