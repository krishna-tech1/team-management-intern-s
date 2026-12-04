import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../utils/app_constants.dart';
import '../widgets/fieldcore_bottom_nav.dart';
import '../providers/auth_provider.dart';
import '../providers/employee_provider.dart';
import '../providers/task_provider.dart';
import '../providers/attendance_provider.dart';
import '../providers/incentive_provider.dart';
import 'performance_dashboard_screen.dart';
import 'assigned_tasks_screen.dart';
import 'document_center_screen.dart';
import 'incentives_overview_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _refreshAll(BuildContext context) async {
    final uid = context.read<AuthProvider>().currentUser?.uid ?? '';
    await Future.wait([
      context.read<EmployeeProvider>().loadEmployeeProfile(uid),
      context.read<TaskProvider>().initializeTasks(uid),
      context.read<AttendanceProvider>().initializeAttendance(uid),
      context.read<IncentiveProvider>().loadIncentives(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8),
          child: CircleAvatar(
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.person, color: Colors.white, size: 20),
          ),
        ),
        title: const Text(
          AppConstants.appName,
          style: TextStyle(
            color: Color(0xFF966314),
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const AssignedTasksScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
            onPressed: () => _refreshAll(context),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refreshAll(context),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting Card
              _GreetingCard(),
              const SizedBox(height: 16),
              // Performance Score Card
              _PerformanceScoreCard(),
              const SizedBox(height: 16),
              // Stats Grid
              _StatsGrid(),
              const SizedBox(height: 16),
              // Quick Actions
              const Text('Quick Actions', style: AppTextStyles.headlineMedium),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.upload_file_outlined,
                      label: 'Documents',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const DocumentCenterScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickActionTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Incentives',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const IncentivesOverviewScreen()),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const FieldCoreBottomNav(currentIndex: 0),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.divider, width: 0.8),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.accentLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: AppColors.accent),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.titleLarge,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GreetingCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<EmployeeProvider, TaskProvider>(
      builder: (context, employeeProvider, taskProvider, _) {
        final employee = employeeProvider.employee;
        final taskCount = taskProvider.tasks.length;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'WELCOME BACK',
                style: AppTextStyles.labelLarge.copyWith(color: AppColors.textMuted),
              ),
              const SizedBox(height: 6),
              Text(
                'Good Morning, ${employee?.name ?? 'Employee'}',
                style: AppTextStyles.displayMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'You have $taskCount assigned tasks.',
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PerformanceScoreCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer2<EmployeeProvider, TaskProvider>(
      builder: (context, employeeProvider, taskProvider, _) {
        final employee = employeeProvider.employee;
        final score = employee?.performanceScore ?? 0;
        final totalTasks = taskProvider.tasks.length;
        final completedTasks = taskProvider.tasks.where((t) => t.status == 'Completed').length;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider, width: 0.8),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFAF6F0),
                    border: Border.all(
                      color: const Color(0xFF966314),
                      width: 5,
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$score',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF966314),
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'SCORE',
                          style: TextStyle(
                            fontSize: 9,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Performance\nScore', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const PerformanceDashboardScreen()),
                        );
                      },
                      child: const Text(
                        'View Details >',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF966314)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD194),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.trending_up, size: 14, color: Color(0xFF966314)),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '$completedTasks of $totalTasks completed',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 10, color: Color(0xFF966314), fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer3<TaskProvider, AttendanceProvider, EmployeeProvider>(
      builder: (context, taskProvider, attendanceProvider, employeeProvider, _) {
        final allTasks = taskProvider.tasks;
        final assignedCount = allTasks.length;
        final completedCount = allTasks.where((t) => t.status == 'Completed').length;
        final pendingCount = allTasks.where((t) => t.status != 'Completed').length;
        final isClockedIn = attendanceProvider.isClockedIn;

        final stats = [
          {
            'icon': Icons.assignment_outlined,
            'label': 'ASSIGNED TASKS',
            'value': '$assignedCount',
            'color': const Color(0xFF966314),
            'bgColor': const Color(0xFFEBE1D5),
            'highlight': false
          },
          {
            'icon': Icons.check_circle_outline,
            'label': 'COMPLETED',
            'value': '$completedCount',
            'color': const Color(0xFF966314),
            'bgColor': const Color(0xFFFFD194),
            'highlight': false
          },
          {
            'icon': Icons.pending_actions,
            'label': 'PENDING TASKS',
            'value': '$pendingCount',
            'color': const Color(0xFFD32F2F),
            'bgColor': const Color(0xFFFFEBEE),
            'highlight': false
          },
          {
            'icon': Icons.location_on,
            'label': 'CHECK-IN STATUS',
            'value': isClockedIn ? 'Active' : 'Inactive',
            'color': isClockedIn ? const Color(0xFF1976D2) : const Color(0xFFD32F2F),
            'bgColor': isClockedIn ? const Color(0xFFE3F2FD) : const Color(0xFFFFEBEE),
            'highlight': true
          },
        ];
        return GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.05,
          children: stats.map((s) {
            final highlight = s['highlight'] as bool;
            final color = s['color'] as Color;
            final bgColor = s['bgColor'] as Color;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.divider, width: 0.8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
                    child: Icon(s['icon'] as IconData, size: 18, color: color),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        s['label'] as String,
                        style: AppTextStyles.labelMedium.copyWith(fontSize: 10),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        s['value'] as String,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: highlight ? const Color(0xFF966314) : AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
