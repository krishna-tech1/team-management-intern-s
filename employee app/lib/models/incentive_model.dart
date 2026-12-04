import 'package:intl/intl.dart';
import 'payment_model.dart';

class IncentiveModel {
  final double totalEarned;
  final double currentMonthTotal;
  final String currentMonth;
  final int? leaderboardPosition;
  final List<PaymentModel> history;
  final List<Map<String, dynamic>> monthlyBreakdown;

  IncentiveModel({
    required this.totalEarned,
    required this.currentMonthTotal,
    this.currentMonth = '',
    this.leaderboardPosition,
    required this.history,
    this.monthlyBreakdown = const [],
  });

  factory IncentiveModel.fromJson(Map<String, dynamic> json) {
    final List histJson = json['history'] ?? [];
    final List<PaymentModel> histList = histJson.map((item) {
      if (item is Map) {
        String formattedDate = item['createdAt']?.toString() ?? item['date']?.toString() ?? '';
        final parsed = DateTime.tryParse(formattedDate);
        if (parsed != null) {
          formattedDate = DateFormat('MMM dd, yyyy').format(parsed.toLocal());
        }
        return PaymentModel(
          month: item['reason']?.toString() ?? item['month']?.toString() ?? 'Incentive Payout',
          date: formattedDate,
          amount: item['amount'] != null ? '₹${item['amount']}' : '₹0',
          status: item['status']?.toString() ?? 'PENDING',
        );
      }
      return PaymentModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    final List breakdownRaw = json['monthlyBreakdown'] ?? [];
    final List<Map<String, dynamic>> breakdownList =
        breakdownRaw.map((e) => Map<String, dynamic>.from(e)).toList();

    return IncentiveModel(
      totalEarned: (json['totalEarned'] as num?)?.toDouble() ?? 0.0,
      currentMonthTotal: (json['currentMonthTotal'] as num?)?.toDouble() ?? 0.0,
      currentMonth: json['currentMonth']?.toString() ?? '',
      leaderboardPosition: (json['leaderboardPosition'] as num?)?.toInt(),
      history: histList,
      monthlyBreakdown: breakdownList,
    );
  }
}
