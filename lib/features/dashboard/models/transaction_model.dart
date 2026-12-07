
import 'package:flutter/material.dart';

// أنواع المعاملات المالية
enum TransactionType {
  income,
  expense,
}

// نموذج يمثل معاملة مالية واحدة
class FinanceTransaction {
  final String id;
  final String title;
  final String category;
  final double amount;
  final TransactionType type;
  final DateTime date;
  final String note;

  const FinanceTransaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.type,
    required this.date,
    this.note = '',
  });

  bool get isIncome => type == TransactionType.income;

  // اختيار الأيقونة حسب التصنيف
  IconData get icon {
    if (isIncome) return Icons.account_balance_wallet_outlined;

    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'transport':
        return Icons.directions_car_outlined;
      case 'bills':
        return Icons.receipt_long_outlined;
      case 'health':
        return Icons.medical_services_outlined;
      case 'education':
        return Icons.school_outlined;
      default:
        return Icons.payments_outlined;
    }
  }

  // إنشاء نسخة جديدة عند تعديل المعاملة
  FinanceTransaction copyWith({
    String? id,
    String? title,
    String? category,
    double? amount,
    TransactionType? type,
    DateTime? date,
    String? note,
  }) {
    return FinanceTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      date: date ?? this.date,
      note: note ?? this.note,
    );
  }
}
