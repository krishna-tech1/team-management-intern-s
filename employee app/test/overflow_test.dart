import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutterappln1/utils/app_theme.dart';
import 'package:flutterappln1/models/task_model.dart';
import 'package:flutterappln1/providers/auth_provider.dart';
import 'package:flutterappln1/providers/employee_provider.dart';
import 'package:flutterappln1/providers/attendance_provider.dart';
import 'package:flutterappln1/providers/task_provider.dart';
import 'package:flutterappln1/providers/notification_provider.dart';
import 'package:flutterappln1/providers/incentive_provider.dart';

import 'package:flutterappln1/screens/dashboard_screen.dart';
import 'package:flutterappln1/screens/assigned_tasks_screen.dart';
import 'package:flutterappln1/screens/task_details_screen.dart';
import 'package:flutterappln1/screens/submit_work_update_screen.dart';
import 'package:flutterappln1/screens/gps_attendance_screen.dart';
import 'package:flutterappln1/screens/document_center_screen.dart';
import 'package:flutterappln1/screens/incentives_overview_screen.dart';
import 'package:flutterappln1/screens/performance_dashboard_screen.dart';
import 'package:flutterappln1/screens/login_screen.dart';
import 'package:flutterappln1/screens/employee_profile_screen.dart';

Widget wrapWithApp(Widget child, [Size size = const Size(375, 812)]) {
  final taskProvider = TaskProvider();
  taskProvider.selectTask(
    TaskModel(
      id: '#T-1',
      employeeId: '8',
      client: 'Reliance Industries Ltd - Compliance Division',
      location: 'Maker Chambers IV, Nariman Point, Mumbai, Maharashtra',
      dueDate: DateTime(2026, 12, 15),
      priority: 'HIGH',
      status: 'In Progress',
      hasBonus: true,
      title: 'GSTR-3B Monthly Compliance Filing & Verification',
      description: 'Verify input tax credit and submit GST returns.',
      progress: 0.45,
    ),
  );

  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
      ChangeNotifierProvider<EmployeeProvider>(create: (_) => EmployeeProvider()),
      ChangeNotifierProvider<AttendanceProvider>(create: (_) => AttendanceProvider()),
      ChangeNotifierProvider<TaskProvider>.value(value: taskProvider),
      ChangeNotifierProvider<NotificationProvider>(create: (_) => NotificationProvider()),
      ChangeNotifierProvider<IncentiveProvider>(create: (_) => IncentiveProvider()),
    ],
    child: MaterialApp(
      theme: AppTheme.lightTheme,
      home: MediaQuery(
        data: MediaQueryData(size: size),
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: Scaffold(body: child),
        ),
      ),
    ),
  );
}

void main() {
  final sizes = [
    const Size(320, 568), // Compact / iPhone SE
    const Size(375, 667), // Standard
    const Size(390, 844), // Modern
    const Size(412, 915), // Large
  ];

  for (final size in sizes) {
    group('Screen Overflow Tests at ${size.width}x${size.height}', () {
      testWidgets('DashboardScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const DashboardScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });

      testWidgets('AssignedTasksScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const AssignedTasksScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });

      testWidgets('TaskDetailsScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const TaskDetailsScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });

      testWidgets('SubmitWorkUpdateScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const SubmitWorkUpdateScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });

      testWidgets('GpsAttendanceScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const GpsAttendanceScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });

      testWidgets('DocumentCenterScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const DocumentCenterScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });

      testWidgets('IncentivesOverviewScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const IncentivesOverviewScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });

      testWidgets('PerformanceDashboardScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const PerformanceDashboardScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });

      testWidgets('LoginScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const LoginScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });

      testWidgets('EmployeeProfileScreen renders without overflow', (tester) async {
        tester.view.physicalSize = size * 2.0;
        tester.view.devicePixelRatio = 2.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(wrapWithApp(const EmployeeProfileScreen(), size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull);
      });
    });
  }
}
