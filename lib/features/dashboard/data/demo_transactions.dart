
import '../models/transaction_model.dart';

// بيانات تجريبية لعرض التطبيق قبل ربط قاعدة البيانات
final List<FinanceTransaction> demoTransactions = [
  FinanceTransaction(
    id: 'demo-1',
    title: 'Monthly Salary',
    category: 'Salary',
    amount: 2500,
    type: TransactionType.income,
    date: DateTime.now().subtract(const Duration(days: 1)),
  ),
  FinanceTransaction(
    id: 'demo-2',
    title: 'Shopping',
    category: 'Shopping',
    amount: 150,
    type: TransactionType.expense,
    date: DateTime.now().subtract(const Duration(days: 1)),
  ),
  FinanceTransaction(
    id: 'demo-3',
    title: 'Food & Drinks',
    category: 'Food',
    amount: 85.50,
    type: TransactionType.expense,
    date: DateTime.now().subtract(const Duration(days: 2)),
  ),
  FinanceTransaction(
    id: 'demo-4',
    title: 'Transportation',
    category: 'Transport',
    amount: 45,
    type: TransactionType.expense,
    date: DateTime.now().subtract(const Duration(days: 3)),
  ),
  FinanceTransaction(
    id: 'demo-5',
    title: 'Freelance Project',
    category: 'Freelance',
    amount: 350,
    type: TransactionType.income,
    date: DateTime.now().subtract(const Duration(days: 4)),
  ),
  FinanceTransaction(
    id: 'demo-6',
    title: 'Internet Bill',
    category: 'Bills',
    amount: 35,
    type: TransactionType.expense,
    date: DateTime.now().subtract(const Duration(days: 5)),
  ),
];
