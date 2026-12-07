
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../models/transaction_model.dart';

class SpendingChart extends StatelessWidget {
  final List<FinanceTransaction> transactions;

  const SpendingChart({
    super.key,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final values = List<double>.filled(7, 0);
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    // تجميع مصروفات آخر سبعة أيام
    for (final transaction in transactions) {
      if (transaction.type != TransactionType.expense) continue;

      final date = transaction.date;

      final difference = DateTime(now.year, now.month, now.day)
          .difference(DateTime(date.year, date.month, date.day))
          .inDays;

      if (difference >= 0 && difference < 7) {
        values[date.weekday - 1] += transaction.amount;
      }
    }

    final maxValue = values.fold<double>(
      0,
      (previous, value) =>
          value > previous ? value : previous,
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spending Analytics',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          const Text(
            'Expenses over the last 7 days',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 135,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(7, (index) {
                final height = maxValue == 0
                    ? 5.0
                    : (values[index] / maxValue * 95)
                        .clamp(5.0, 95.0);

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Tooltip(
                      message:
                          '\$${values[index].toStringAsFixed(2)}',
                      child: Container(
                        width: 20,
                        height: height,
                        decoration: BoxDecoration(
                          color: index == now.weekday - 1
                              ? AppColors.green
                              : AppColors.teal,
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      days[index],
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
