import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';
import '../widgets/fieldcore_bottom_nav.dart';
import '../providers/incentive_provider.dart';
import '../providers/employee_provider.dart';
import '../models/payment_model.dart';

class IncentivesOverviewScreen extends StatefulWidget {
  const IncentivesOverviewScreen({super.key});

  @override
  State<IncentivesOverviewScreen> createState() => _IncentivesOverviewScreenState();
}

class _IncentivesOverviewScreenState extends State<IncentivesOverviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<IncentiveProvider>().loadIncentives();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final incentiveProvider = context.watch<IncentiveProvider>();
    final employeeProvider = context.watch<EmployeeProvider>();
    final incentive = incentiveProvider.incentive;

    final totalEarned = incentive?.totalEarned ?? 0.0;
    final currentMonthTotal = incentive?.currentMonthTotal ?? 0.0;
    final currentMonthLabel = (incentive?.currentMonth.isNotEmpty ?? false)
        ? incentive!.currentMonth
        : DateFormat('yyyy-MM').format(DateTime.now());
    final rankText = incentive?.leaderboardPosition != null
        ? 'Rank #${incentive!.leaderboardPosition}'
        : 'Current Standing';

    final score = employeeProvider.employee?.performanceScore ?? 0;
    final String tierName = score >= 90
        ? 'Gold Tier'
        : score >= 70
            ? 'Silver Tier'
            : 'Standard Tier';
    final double progressVal = (score.clamp(0, 100)) / 100.0;

    final history = incentive?.history ?? [];
    final approvedTotal = history
        .where((p) => p.status.toUpperCase() == 'APPROVED' || p.status.toUpperCase() == 'PAID')
        .length;
    final pendingCount = history
        .where((p) => p.status.toUpperCase() == 'PENDING')
        .length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.accent),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Incentives',
          style: TextStyle(color: AppColors.accent, fontSize: 20, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
            onPressed: () => context.read<IncentiveProvider>().loadIncentives(),
          ),
        ],
      ),
      body: incentiveProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () => context.read<IncentiveProvider>().loadIncentives(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL INCENTIVES EARNED',
                      style: AppTextStyles.labelLarge.copyWith(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '₹${totalEarned.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.accentLight,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.leaderboard_outlined, size: 13, color: AppColors.accent),
                              const SizedBox(width: 4),
                              Text(
                                rankText,
                                style: const TextStyle(fontSize: 12, color: AppColors.accent, fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Current Month Earnings Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.divider, width: 0.8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Current Month Earnings', style: AppTextStyles.headlineMedium),
                                    Text('Cycle: $currentMonthLabel', style: AppTextStyles.bodySmall),
                                  ],
                                ),
                              ),
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: AppColors.accentLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.account_balance_wallet_outlined, size: 20, color: AppColors.accent),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '₹${currentMonthTotal.toStringAsFixed(2)}',
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(child: Text(tierName, style: AppTextStyles.bodyMedium)),
                              Text('$score / 100 score', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.accent)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progressVal,
                              minHeight: 8,
                              backgroundColor: AppColors.accentLight,
                              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accent),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${history.length} incentive record(s) synced from database',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text('Incentive Summary', style: AppTextStyles.headlineLarge),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.1,
                      children: [
                        _BreakdownCard(
                          icon: Icons.account_balance_wallet_outlined,
                          label: 'THIS MONTH',
                          amount: '₹${currentMonthTotal.toStringAsFixed(0)}',
                          badgeLabel: 'LIVE',
                          hasBadge: true,
                        ),
                        _BreakdownCard(
                          icon: Icons.verified_outlined,
                          label: 'APPROVED ENTRIES',
                          amount: '$approvedTotal',
                          hasBadge: false,
                        ),
                        _BreakdownCard(
                          icon: Icons.pending_actions_outlined,
                          label: 'PENDING APPROVAL',
                          amount: '$pendingCount',
                          hasBadge: false,
                          iconBgColor: const Color(0xFFE3F2FF),
                          iconColor: Colors.blue,
                        ),
                        _BreakdownCard(
                          icon: Icons.stars_outlined,
                          label: 'PERFORMANCE SCORE',
                          amount: '$score%',
                          hasBadge: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Payment History', style: AppTextStyles.headlineLarge, overflow: TextOverflow.ellipsis),
                        ),
                        Text(
                          '${history.length} Records',
                          style: const TextStyle(fontSize: 13, color: AppColors.accent, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (history.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Text('No payment history records found.', style: AppTextStyles.bodyMedium),
                      )
                    else
                      ...history.map((p) => _PaymentHistoryItem(payment: p)),
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const FieldCoreBottomNav(currentIndex: 3),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String amount;
  final bool hasBadge;
  final String? badgeLabel;
  final Color? iconBgColor;
  final Color? iconColor;

  const _BreakdownCard({
    required this.icon,
    required this.label,
    required this.amount,
    required this.hasBadge,
    this.badgeLabel,
    this.iconBgColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBgColor ?? AppColors.iconBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: iconColor ?? AppColors.primary),
              ),
              if (hasBadge) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.statusSuccess, borderRadius: BorderRadius.circular(4)),
                    child: Text(
                      badgeLabel ?? '',
                      style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                amount,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentHistoryItem extends StatelessWidget {
  final PaymentModel payment;
  const _PaymentHistoryItem({required this.payment});

  @override
  Widget build(BuildContext context) {
    final isPending = payment.status.toUpperCase() == 'PENDING';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider, width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isPending ? AppColors.surfaceVariant : AppColors.accentLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isPending ? Icons.schedule : Icons.check_circle_outline,
              size: 18,
              color: isPending ? AppColors.textMuted : AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(payment.month, style: AppTextStyles.titleLarge, overflow: TextOverflow.ellipsis),
                Text(payment.date, style: AppTextStyles.bodySmall, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(payment.amount, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              Text(
                payment.status,
                style: TextStyle(
                  fontSize: 11,
                  color: isPending ? Colors.orange.shade700 : AppColors.statusSuccess,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
