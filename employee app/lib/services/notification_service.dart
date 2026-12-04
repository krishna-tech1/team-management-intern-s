import 'dart:convert';
import 'api_client.dart';
import 'api_endpoints.dart';
import '../models/notification_model.dart';
import '../models/announcement_model.dart';

class NotificationService {
  final ApiClient _apiClient = ApiClient();

  Future<List<NotificationModel>> getNotifications() async {
    final response = await _apiClient.get(ApiEndpoints.notifications);
    final data = jsonDecode(response.body);
    final payload = data is Map ? (data['data'] ?? data['notifications'] ?? []) : data;
    final List list = payload is List ? payload : [];
    return list
        .map((item) => NotificationModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<List<AnnouncementModel>> getAnnouncements() async {
    final response = await _apiClient.get(ApiEndpoints.announcements);
    final data = jsonDecode(response.body);
    final payload = data is Map ? (data['data'] ?? data['notifications'] ?? []) : data;
    final List list = payload is List ? payload : [];
    return list
        .where((item) => item is Map && item['type'] == 'ANNOUNCEMENT')
        .map((item) => AnnouncementModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> markNotificationAsRead(String id) async {
    await _apiClient.patch(ApiEndpoints.markNotificationRead(id));
  }
}
