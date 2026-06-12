import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/finance_service.dart';
import '../../models/category.dart';
import 'package:intl/intl.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final financeService = context.watch<FinanceService>();
    final transactions = financeService.transactions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        centerTitle: true,
      ),
      body: transactions.isEmpty
          ? const Center(child: Text('No transactions yet.'))
          : ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final transaction = transactions[index];
                final isExpense = transaction.category.type == CategoryType.expense;
                
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: transaction.category.color,
                    child: Icon(transaction.category.icon, color: Colors.white),
                  ),
                  title: Text(transaction.title),
                  subtitle: Text(DateFormat('MMM dd, yyyy').format(transaction.date)),
                  trailing: Text(
                    '${isExpense ? '-' : '+'}\$${transaction.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: isExpense ? Colors.red : Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
