import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:flutterappln1/utils/app_theme.dart';
import 'package:flutterappln1/providers/auth_provider.dart';
import 'package:flutterappln1/providers/employee_provider.dart';
import 'package:flutterappln1/providers/attendance_provider.dart';
import 'package:flutterappln1/providers/task_provider.dart';
import 'package:flutterappln1/providers/notification_provider.dart';
import 'package:flutterappln1/providers/incentive_provider.dart';

import 'package:flutterappln1/screens/dashboard_screen.dart';
import 'package:flutterappln1/screens/assigned_tasks_screen.dart';
import 'package:flutterappln1/screens/incentives_overview_screen.dart';
import 'package:flutterappln1/screens/performance_dashboard_screen.dart';
import 'package:flutterappln1/screens/login_screen.dart';
import 'package:flutterappln1/screens/employee_profile_screen.dart';

Widget wrapWithApp(Widget child, [Size size = const Size(375, 812)]) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
      ChangeNotifierProvider<EmployeeProvider>(create: (_) => EmployeeProvider()),
      ChangeNotifierProvider<AttendanceProvider>(create: (_) => AttendanceProvider()),
      ChangeNotifierProvider<TaskProvider>(create: (_) => TaskProvider()),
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
    const Size(320, 568), // Compact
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
