import 'package:flutter/material.dart';
import '../models/attendance_model.dart';
import '../services/attendance_service.dart';

/// The AttendanceProvider manages the attendance state including
/// check-in/out operations and attendance history.
class AttendanceProvider extends ChangeNotifier {
  final AttendanceService _attendanceService = AttendanceService();
  List<AttendanceModel> _attendanceHistory = [];
  AttendanceModel? _todayAttendance;
  String? _error;
  bool _isLoading = false;
  bool _isClockedIn = false;

  AttendanceProvider();

  // Getters
  List<AttendanceModel> get attendanceHistory => _attendanceHistory;
  AttendanceModel? get todayAttendance => _todayAttendance;
  String? get error => _error;
  bool get isLoading => _isLoading;
  bool get isClockedIn => _isClockedIn;

  bool _isTodayRecord(AttendanceModel record) {
    final now = DateTime.now();
    final ref = record.checkInTime ?? DateTime.tryParse(record.date)?.toLocal();
    if (ref == null) {
      final todayStr = now.toIso8601String().split('T').first;
      return record.date.startsWith(todayStr);
    }
    return ref.year == now.year && ref.month == now.month && ref.day == now.day;
  }

  /// Initializes the provider with logs from the service.
  Future<void> initializeAttendance(String employeeId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _attendanceHistory = await _attendanceService.getAttendanceHistory();

      final todayMatches = _attendanceHistory.where(_isTodayRecord).toList();
      if (todayMatches.isNotEmpty) {
        _todayAttendance = todayMatches.first;
      } else {
        _todayAttendance = null;
      }
      _isClockedIn = _todayAttendance != null &&
          _todayAttendance!.checkInTime != null &&
          _todayAttendance!.checkOutTime == null;
    } catch (e) {
      _error = e.toString().replaceAll('HttpException: ', '');
      _attendanceHistory = [];
      _todayAttendance = null;
      _isClockedIn = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clocks in the employee with the provided record.
  Future<bool> clockIn(AttendanceModel record) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final savedRecord = await _attendanceService.clockIn(record);
      _attendanceHistory.removeWhere(_isTodayRecord);
      _attendanceHistory.insert(0, savedRecord);
      _todayAttendance = savedRecord;
      _isClockedIn = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('HttpException: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clocks out the employee by updating their attendance record.
  Future<bool> clockOut(String attendanceId, Map<String, dynamic> updateData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final updatedRecord = await _attendanceService.clockOut(attendanceId, updateData);
      final index = _attendanceHistory.indexWhere((record) => record.id == attendanceId);
      if (index != -1) {
        _attendanceHistory[index] = updatedRecord;
      }
      if (_todayAttendance?.id == attendanceId || _isTodayRecord(updatedRecord)) {
        _todayAttendance = updatedRecord;
      }
      _isClockedIn = false;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('HttpException: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Reloads today's attendance record from backend DB.
  Future<void> loadTodayAttendance(String employeeId, String dateString) async {
    await initializeAttendance(employeeId);
  }

  /// Clears the error message.
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
