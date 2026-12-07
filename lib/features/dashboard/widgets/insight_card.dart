
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class InsightCard extends StatelessWidget {
  final double expenses;
  final double budget;

  const InsightCard({
    super.key,
    required this.expenses,
    required this.budget,
  });

  @override
  Widget build(BuildContext context) {
    // اختيار النصيحة حسب نسبة الإنفاق
    final message = expenses > budget
        ? 'Your expenses are above your monthly budget. Review non-essential spending.'
        : expenses >= budget * 0.8
            ? 'You have used most of your monthly budget. Watch your upcoming expenses.'
            : 'Your spending is within your budget. Keep tracking your transactions.';

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF073D35),
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline,
            color: AppColors.green,
            size: 25,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Smart Financial Insight',
                  style: TextStyle(
                    color: AppColors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
