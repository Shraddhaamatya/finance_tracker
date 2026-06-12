import 'package:sqflite/sqflite.dart' as sqlite;
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import 'package:flutter/material.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static sqlite.Database? _database;

  DatabaseService._init();

  Future<sqlite.Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('finance.db');
    return _database!;
  }

  Future<sqlite.Database> _initDB(String filePath) async {
    final dbPath = await sqlite.getDatabasesPath();
    final path = join(dbPath, filePath);

    return await sqlite.openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(sqlite.Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        iconCode INTEGER NOT NULL,
        colorValue INTEGER NOT NULL,
        type TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        date TEXT NOT NULL,
        categoryId TEXT NOT NULL,
        note TEXT,
        FOREIGN KEY (categoryId) REFERENCES categories (id)
      )
    ''');
    
    // Insert initial categories
    final initialCategories = [
      ['1', 'Salary', Icons.money.codePoint, Colors.green.toARGB32(), 'income'],
      ['2', 'Freelance', Icons.work.codePoint, Colors.lightGreen.toARGB32(), 'income'],
      ['3', 'Grocery', Icons.shopping_cart.codePoint, Colors.red.toARGB32(), 'expense'],
      ['4', 'Shopping', Icons.shopping_bag.codePoint, Colors.orange.toARGB32(), 'expense'],
      ['5', 'Rent', Icons.home.codePoint, Colors.redAccent.toARGB32(), 'expense'],
    ];

    for (var cat in initialCategories) {
      await db.insert('categories', {
        'id': cat[0],
        'name': cat[1],
        'iconCode': cat[2],
        'colorValue': cat[3],
        'type': cat[4],
      });
    }
  }

  Future<List<TransactionCategory>> getAllCategories() async {
    final db = await instance.database;
    final result = await db.query('categories');

    return result.map((json) {
      return TransactionCategory(
        id: json['id'] as String,
        name: json['name'] as String,
        // ignore: icon_and_font_color_from_constants
        icon: IconData(json['iconCode'] as int, fontFamily: 'MaterialIcons'),
        color: Color(json['colorValue'] as int),
        type: json['type'] == 'income' ? CategoryType.income : CategoryType.expense,
      );
    }).toList();
  }

  Future<void> insertCategory(TransactionCategory category) async {
    final db = await instance.database;
    await db.insert('categories', {
      'id': category.id,
      'name': category.name,
      'iconCode': category.icon.codePoint,
      'colorValue': category.color.toARGB32(),
      'type': category.type == CategoryType.income ? 'income' : 'expense',
    });
  }

  Future<void> insertTransaction(Transaction trans) async {
    final db = await instance.database;
    await db.insert('transactions', {
      'id': trans.id,
      'title': trans.title,
      'amount': trans.amount,
      'date': trans.date.toIso8601String(),
      'categoryId': trans.category.id,
      'note': trans.note,
    });
  }

  Future<List<Transaction>> getAllTransactions(List<TransactionCategory> categories) async {
    final db = await instance.database;
    final result = await db.query('transactions', orderBy: 'date DESC');

    return result.map((json) {
      final category = categories.firstWhere((cat) => cat.id == json['categoryId']);
      return Transaction(
        id: json['id'] as String,
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
        category: category,
        note: json['note'] as String?,
      );
    }).toList();
  }
}
