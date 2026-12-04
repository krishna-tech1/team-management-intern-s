import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'utils/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/employee_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/task_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/incentive_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TraxaApp());
}

class TraxaApp extends StatefulWidget {
  const TraxaApp({super.key});

  @override
  State<TraxaApp> createState() => _TraxaAppState();
}

class _TraxaAppState extends State<TraxaApp> {
  String? _initializedUid;

  @override
  void initState() {
    super.initState();
    _requestStartupPermissions();
  }

  Future<void> _requestStartupPermissions() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final statuses = await [
        Permission.location,
        Permission.camera,
        Permission.phone,
        Permission.storage,
      ].request();

      // Request photos access as fallback for Android 13+
      if (statuses[Permission.storage]?.isDenied ?? false) {
        await Permission.photos.request();
      }
    } catch (e) {
      debugPrint('Error requesting startup permissions: $e');
    }
  }

  void _initializeUserProviders(BuildContext context, String uid) {
    if (_initializedUid == uid) return;
    _initializedUid = uid;
    Future.microtask(() {
      if (!context.mounted) return;
      context.read<EmployeeProvider>().loadEmployeeProfile(uid);
      context.read<AttendanceProvider>().initializeAttendance(uid);
      context.read<TaskProvider>().initializeTasks(uid);
      context.read<NotificationProvider>().initializeNotifications(uid);
      context.read<IncentiveProvider>().loadIncentives();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider()..initializeAuth(),
        ),
        ChangeNotifierProvider<EmployeeProvider>(
          create: (_) => EmployeeProvider(),
        ),
        ChangeNotifierProvider<AttendanceProvider>(
          create: (_) => AttendanceProvider(),
        ),
        ChangeNotifierProvider<TaskProvider>(
          create: (_) => TaskProvider(),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          create: (_) => NotificationProvider(),
        ),
        ChangeNotifierProvider<IncentiveProvider>(
          create: (_) => IncentiveProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Traxa Operations',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            if (authProvider.isAuthenticated && authProvider.currentUser != null) {
              _initializeUserProviders(context, authProvider.currentUser!.uid);
              return const DashboardScreen();
            } else {
              _initializedUid = null;
              return const LoginScreen();
            }
          },
        ),
      ),
    );
  }
}
