import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import 'database_service.dart';

class FinanceService extends ChangeNotifier {
  List<Transaction> _transactions = [];
  List<TransactionCategory> _categories = [];
  bool _isLoading = true;

  bool get isLoading => _isLoading;
  List<Transaction> get transactions => [..._transactions];
  List<TransactionCategory> get categories => [..._categories];
  
  List<TransactionCategory> get incomeCategories => 
      _categories.where((c) => c.type == CategoryType.income).toList();
      
  List<TransactionCategory> get expenseCategories => 
      _categories.where((c) => c.type == CategoryType.expense).toList();

  FinanceService() {
    _loadData();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();
    
    _categories = await DatabaseService.instance.getAllCategories();
    _transactions = await DatabaseService.instance.getAllTransactions(_categories);
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTransaction(Transaction transaction) async {
    await DatabaseService.instance.insertTransaction(transaction);
    _transactions.insert(0, transaction);
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  Future<void> addCategory(TransactionCategory category) async {
    await DatabaseService.instance.insertCategory(category);
    _categories.add(category);
    notifyListeners();
  }

  double get totalIncome => _transactions
      .where((t) => t.category.type == CategoryType.income)
      .fold(0, (sum, item) => sum + item.amount);

  double get totalExpense => _transactions
      .where((t) => t.category.type == CategoryType.expense)
      .fold(0, (sum, item) => sum + item.amount);

  double get balance => totalIncome - totalExpense;
}
