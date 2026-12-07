
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class SavingsCard extends StatelessWidget {
  final double saved;
  final double target;

  const SavingsCard({
    super.key,
    required this.saved,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    // حماية من القسمة على صفر
    final safeTarget = target > 0 ? target : 1.0;
    final progress = (saved / safeTarget).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.savings_outlined,
                color: AppColors.green,
              ),
              SizedBox(width: 10),
              Text(
                'My Savings Goal',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '\$${saved.toStringAsFixed(2)} saved',
                style: const TextStyle(color: AppColors.green),
              ),
              Text(
                '\$${target.toStringAsFixed(2)}',
                style: const TextStyle(color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: AppColors.background,
              valueColor: const AlwaysStoppedAnimation(
                AppColors.green,
              ),
            ),
          ),
          const SizedBox(height: 9),
          Text(
            '${(progress * 100).round()}% completed',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
