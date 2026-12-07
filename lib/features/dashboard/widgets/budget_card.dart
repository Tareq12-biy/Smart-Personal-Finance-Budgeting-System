
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class BudgetCard extends StatelessWidget {
  final double spent;
  final double limit;

  const BudgetCard({
    super.key,
    required this.spent,
    required this.limit,
  });

  @override
  Widget build(BuildContext context) {
    // منع القسمة على صفر
    final safeLimit = limit > 0 ? limit : 1.0;
    final progress = (spent / safeLimit).clamp(0.0, 1.0);
    final exceeded = spent > limit;
    final remaining = (limit - spent).clamp(0.0, double.infinity);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.pie_chart_outline,
                color: AppColors.green,
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Monthly Budget',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Text(
                exceeded ? 'Over budget' : '${(progress * 100).round()}%',
                style: TextStyle(
                  color: exceeded ? AppColors.red : AppColors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 17),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.background,
              valueColor: AlwaysStoppedAnimation(
                exceeded ? AppColors.red : AppColors.green,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Spent: \$${spent.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                ),
              ),
              Text(
                'Limit: \$${limit.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            exceeded
                ? 'Over budget by \$${(spent - limit).toStringAsFixed(2)}'
                : '\$${remaining.toStringAsFixed(2)} remaining',
            style: TextStyle(
              color: exceeded ? AppColors.red : AppColors.green,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
