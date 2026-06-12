import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/finance_service.dart';
import '../../models/category.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final financeService = context.watch<FinanceService>();
    final transactions = financeService.transactions;

    final income = financeService.totalIncome;
    final expense = financeService.totalExpense;
    final total = income + expense;

    return Scaffold(
      appBar: AppBar(title: const Text('Detailed Analysis')),
      body: total == 0 
        ? const Center(child: Text('Add some transactions to see analysis'))
        : SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('Income vs Expense', 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                SizedBox(
                  height: 250,
                  child: PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(
                          color: Colors.green,
                          value: income,
                          title: 'Income\n${income > 0 ? (income / total * 100).toStringAsFixed(1) : 0}%',
                          radius: 80,
                          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                        PieChartSectionData(
                          color: Colors.red,
                          value: expense,
                          title: 'Expense\n${expense > 0 ? (expense / total * 100).toStringAsFixed(1) : 0}%',
                          radius: 80,
                          titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                      centerSpaceRadius: 0,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                const Text('Top Spending Categories', 
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                _buildExpenseRanking(transactions),
              ],
            ),
          ),
    );
  }

  Widget _buildExpenseRanking(List transactions) {
    final Map<String, double> categoryTotals = {};
    for (var t in transactions) {
      if (t.category.type == CategoryType.expense) {
        categoryTotals[t.category.name] = (categoryTotals[t.category.name] ?? 0) + t.amount;
      }
    }

    final sortedEntries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    if (sortedEntries.isEmpty) return const Text('No expenses to rank');

    return Column(
      children: sortedEntries.map((entry) {
        return Card(
          child: ListTile(
            title: Text(entry.key),
            trailing: Text('\$${entry.value.toStringAsFixed(2)}', 
              style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        );
      }).toList(),
    );
  }
}
