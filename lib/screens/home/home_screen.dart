import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/finance_service.dart';
import '../../models/category.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final financeService = context.watch<FinanceService>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dashboard'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Daily'),
              Tab(text: 'Monthly'),
              Tab(text: 'Yearly'),
            ],
          ),
        ),
        body: financeService.isLoading 
          ? const Center(child: CircularProgressIndicator())
          : const TabBarView(
              children: [
                DashboardOverview(period: 'day'),
                DashboardOverview(period: 'month'),
                DashboardOverview(period: 'year'),
              ],
            ),
      ),
    );
  }
}

class DashboardOverview extends StatelessWidget {
  final String period;
  const DashboardOverview({super.key, required this.period});

  @override
  Widget build(BuildContext context) {
    final financeService = context.watch<FinanceService>();
    final transactions = financeService.transactions;
    
    final now = DateTime.now();
    final filteredTransactions = transactions.where((t) {
      if (period == 'day') {
        return t.date.day == now.day && t.date.month == now.month && t.date.year == now.year;
      } else if (period == 'month') {
        return t.date.month == now.month && t.date.year == now.year;
      } else {
        return t.date.year == now.year;
      }
    }).toList();

    final totalIncome = filteredTransactions
        .where((t) => t.category.type == CategoryType.income)
        .fold(0.0, (sum, t) => sum + t.amount);
        
    final totalExpense = filteredTransactions
        .where((t) => t.category.type == CategoryType.expense)
        .fold(0.0, (sum, t) => sum + t.amount);

    if (filteredTransactions.isEmpty) {
      return Column(
        children: [
          const SizedBox(height: 16),
          _buildSummaryCards(totalIncome, totalExpense),
          const Expanded(child: Center(child: Text('No data for this period'))),
        ],
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildSummaryCards(totalIncome, totalExpense),
          const SizedBox(height: 24),
          if (totalExpense > 0) ...[
            const Text('Expenditure Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: _buildChartSections(filteredTransactions, CategoryType.expense),
                  centerSpaceRadius: 40,
                  sectionsSpace: 2,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _buildCategoryList(filteredTransactions, CategoryType.expense),
          ] else
            const Center(child: Padding(
              padding: EdgeInsets.all(40.0),
              child: Text('No expenses recorded for this period.'),
            )),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(double income, double expense) {
    return Row(
      children: [
        Expanded(child: _summaryCard('Income', income, Colors.green)),
        const SizedBox(width: 16),
        Expanded(child: _summaryCard('Expense', expense, Colors.red)),
      ],
    );
  }

  Widget _summaryCard(String title, double amount, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            FittedBox(
              child: Text(
                '\$${amount.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<PieChartSectionData> _buildChartSections(List transactions, CategoryType type) {
    final Map<String, double> categoryTotals = {};
    double total = 0;

    for (var t in transactions) {
      if (t.category.type == type) {
        categoryTotals[t.category.name] = (categoryTotals[t.category.name] ?? 0) + t.amount;
        total += t.amount;
      }
    }

    if (total == 0) return [];

    return categoryTotals.entries.map((entry) {
      final category = transactions.firstWhere((t) => t.category.name == entry.key).category;
      final percentage = (entry.value / total) * 100;
      return PieChartSectionData(
        color: category.color,
        value: entry.value,
        title: '${percentage.toStringAsFixed(1)}%',
        radius: 50,
        titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
  }

  Widget _buildCategoryList(List transactions, CategoryType type) {
    final Map<String, double> categoryTotals = {};
    double total = 0;

    for (var t in transactions) {
      if (t.category.type == type) {
        categoryTotals[t.category.name] = (categoryTotals[t.category.name] ?? 0) + t.amount;
        total += t.amount;
      }
    }

    if (total == 0) return const SizedBox.shrink();

    return Column(
      children: categoryTotals.entries.map((entry) {
        final category = transactions.firstWhere((t) => t.category.name == entry.key).category;
        return ListTile(
          leading: CircleAvatar(backgroundColor: category.color, child: Icon(category.icon, color: Colors.white, size: 18)),
          title: Text(entry.key),
          trailing: Text('\$${entry.value.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
        );
      }).toList(),
    );
  }
}
