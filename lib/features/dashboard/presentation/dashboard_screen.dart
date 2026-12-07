
import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';

import '../data/demo_transactions.dart';
import '../models/transaction_model.dart';

import '../widgets/balance_card.dart';
import '../widgets/summary_card.dart';
import '../widgets/budget_card.dart';
import '../widgets/savings_card.dart';
import '../widgets/spending_chart.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/insight_card.dart';
import '../widgets/transaction_form_sheet.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  // الصفحة المحددة في Bottom Navigation
  int _selectedIndex = 0;

  // نسخة قابلة للتعديل من المعاملات التجريبية
  late List<FinanceTransaction> _transactions;

  // قيم الميزانية والادخار التجريبية
  static const double _monthlyBudget = 1000;
  static const double _savingsTarget = 2000;

  @override
  void initState() {
    super.initState();

    _transactions =
        List<FinanceTransaction>.from(demoTransactions);
  }

  // حساب إجمالي الدخل
  double get _totalIncome {
    return _transactions
        .where((item) => item.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  // حساب إجمالي المصروفات
  double get _totalExpenses {
    return _transactions
        .where((item) => !item.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  // حساب الرصيد الكلي
  double get _balance {
    return _totalIncome - _totalExpenses;
  }

  // حساب المبلغ المتاح لهدف الادخار
  double get _savedAmount {
    return _balance > 0 ? _balance : 0;
  }

  // إضافة معاملة جديدة أو تعديل معاملة موجودة
  Future<void> _openTransactionForm({
    FinanceTransaction? transaction,
  }) async {
    try {
      final result =
          await showModalBottomSheet<FinanceTransaction>(
        context: context,
        isScrollControlled: true,
        backgroundColor: AppColors.background,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        builder: (_) => TransactionFormSheet(
          transaction: transaction,
        ),
      );

      if (!mounted || result == null) return;

      setState(() {
        final index = _transactions.indexWhere(
          (item) => item.id == result.id,
        );

        if (index >= 0) {
          // Update
          _transactions[index] = result;
        } else {
          // Create
          _transactions.insert(0, result);
        }

        // ترتيب المعاملات من الأحدث إلى الأقدم
        _transactions.sort(
          (a, b) => b.date.compareTo(a.date),
        );
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            transaction == null
                ? 'Transaction added successfully'
                : 'Transaction updated successfully',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save transaction: $error'),
        ),
      );
    }
  }

  // حذف المعاملة بعد تأكيد المستخدم
  Future<void> _deleteTransaction(
    FinanceTransaction transaction,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: const Text('Delete Transaction?'),
          content: Text(
            'Are you sure you want to delete "${transaction.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: AppColors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      // Delete
      _transactions.removeWhere(
        (item) => item.id == transaction.id,
      );
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Transaction deleted'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    // الصفحات المرتبطة بقائمة التنقل السفلية
    final pages = [
      _buildHome(),
      _buildTransactions(),
      _buildStatistics(),
      _buildProfile(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
      ),

      // زر إضافة معاملة
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openTransactionForm(),
        backgroundColor: AppColors.green,
        foregroundColor: AppColors.background,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, size: 30),
      ),

      floatingActionButtonLocation:
          FloatingActionButtonLocation.centerDocked,

      // Bottom Navigation
      bottomNavigationBar: BottomAppBar(
        color: AppColors.card,
        shape: const CircularNotchedRectangle(),
        notchMargin: 9,
        child: SizedBox(
          height: 65,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(Icons.home_rounded, 'Home', 0),
              _navItem(Icons.receipt_long, 'Activity', 1),
              const SizedBox(width: 45),
              _navItem(Icons.bar_chart_rounded, 'Statistics', 2),
              _navItem(Icons.person_outline, 'Profile', 3),
            ],
          ),
        ),
      ),
    );
  }

  // عنصر التنقل بين الصفحات
  Widget _navItem(
    IconData icon,
    String label,
    int index,
  ) {
    final selected = _selectedIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 65,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: selected
                  ? AppColors.green
                  : AppColors.muted,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: selected
                    ? AppColors.green
                    : AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // الصفحة الرئيسية Dashboard
  Widget _buildHome() {

    final recent = [..._transactions]
      ..sort(
        (a, b) => b.date.compareTo(a.date),
      );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.account_balance_wallet,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Smart Finance',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No new notifications'),
                    ),
                  );
                },
                icon: const Icon(Icons.notifications_none),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Total Balance
          BalanceCard(
            balance: _balance,
            income: _totalIncome,
            expenses: _totalExpenses,
          ),

          const SizedBox(height: 18),

          // Income and Expenses
          Row(
            children: [
              Expanded(
                child: SummaryCard(
                  title: 'Income',
                  amount: _totalIncome,
                  icon: Icons.trending_up,
                  color: AppColors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SummaryCard(
                  title: 'Expenses',
                  amount: _totalExpenses,
                  icon: Icons.trending_down,
                  color: AppColors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 27),

          _sectionTitle(
            'Monthly Budget',
            'This month',
          ),

          const SizedBox(height: 13),

          BudgetCard(
            spent: _totalExpenses,
            limit: _monthlyBudget,
          ),

          const SizedBox(height: 27),

          _sectionTitle(
            'Savings Goal',
            'Monthly target',
          ),

          const SizedBox(height: 13),

          SavingsCard(
            saved: _savedAmount,
            target: _savingsTarget,
          ),

          const SizedBox(height: 27),

          _sectionTitle(
            'Spending Analytics',
            'Last 7 days',
          ),

          const SizedBox(height: 13),

          SpendingChart(
            transactions: _transactions,
          ),

          const SizedBox(height: 27),

          _sectionTitle(
            'Recent Transactions',
            'Latest activity',
          ),

          const SizedBox(height: 13),

          if (recent.isEmpty)
            _emptyState(
              'No transactions yet. Tap + to add one.',
            )
          else
            ...recent.take(4).map(
              (item) => TransactionTile(
                transaction: item,
                onEdit: () {
                  _openTransactionForm(
                    transaction: item,
                  );
                },
                onDelete: () {
                  _deleteTransaction(item);
                },
              ),
            ),

          const SizedBox(height: 17),

          // Smart Financial Insight
          InsightCard(
            expenses: _totalExpenses,
            budget: _monthlyBudget,
          ),
        ],
      ),
    );
  }

  // عنوان الأقسام
  Widget _sectionTitle(
    String title,
    String subtitle,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // صفحة جميع المعاملات
  Widget _buildTransactions() {

    final sorted = [..._transactions]
      ..sort(
        (a, b) => b.date.compareTo(a.date),
      );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 100),
      children: [
        const Text(
          'All Transactions',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Track and manage your income and expenses.',
          style: TextStyle(color: AppColors.muted),
        ),

        const SizedBox(height: 24),

        if (sorted.isEmpty)
          _emptyState(
            'No transactions yet. Tap + to add one.',
          )
        else
          ...sorted.map(
            (item) => TransactionTile(
              transaction: item,
              onEdit: () {
                _openTransactionForm(
                  transaction: item,
                );
              },
              onDelete: () {
                _deleteTransaction(item);
              },
            ),
          ),
      ],
    );
  }

  // صفحة الإحصائيات
  Widget _buildStatistics() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 100),
      children: [
        const Text(
          'Statistics',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'A quick overview of your financial activity.',
          style: TextStyle(color: AppColors.muted),
        ),

        const SizedBox(height: 24),

        SummaryCard(
          title: 'Total Income',
          amount: _totalIncome,
          icon: Icons.trending_up,
          color: AppColors.green,
        ),

        const SizedBox(height: 13),

        SummaryCard(
          title: 'Total Expenses',
          amount: _totalExpenses,
          icon: Icons.trending_down,
          color: AppColors.red,
        ),

        const SizedBox(height: 13),

        SpendingChart(
          transactions: _transactions,
        ),

        const SizedBox(height: 13),

        BudgetCard(
          spent: _totalExpenses,
          limit: _monthlyBudget,
        ),
      ],
    );
  }

  // صفحة الملف الشخصي
  Widget _buildProfile() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 43,
              backgroundColor: AppColors.card,
              child: Icon(
                Icons.person,
                size: 46,
                color: AppColors.green,
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'Finance User',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Manage your personal account',
              style: TextStyle(color: AppColors.muted),
            ),

            const SizedBox(height: 25),

            OutlinedButton.icon(
              onPressed: () {
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }

  // حالة عدم وجود معاملات
  Widget _emptyState(String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            color: AppColors.muted,
            size: 35,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}
