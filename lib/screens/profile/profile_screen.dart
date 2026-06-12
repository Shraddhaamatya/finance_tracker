import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/finance_service.dart';
import '../../models/category.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  CategoryType _selectedType = CategoryType.expense;
  Color _selectedColor = Colors.blue;
  IconData _selectedIcon = Icons.category;

  final List<Color> _colors = [
    Colors.red, Colors.green, Colors.blue, Colors.orange, 
    Colors.purple, Colors.teal, Colors.pink, Colors.brown
  ];

  final List<IconData> _icons = [
    Icons.shopping_cart, Icons.restaurant, Icons.directions_bus, 
    Icons.movie, Icons.medical_services, Icons.school, 
    Icons.home, Icons.build, Icons.payment, Icons.work
  ];

  void _addCategory() {
    if (_nameController.text.isEmpty) return;

    final financeService = context.read<FinanceService>();
    final newCategory = TransactionCategory(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      icon: _selectedIcon,
      color: _selectedColor,
      type: _selectedType,
    );

    financeService.addCategory(newCategory);
    _nameController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Category Added Successfully!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<FinanceService>().categories;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Categories')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Add Custom Category', 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Category Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Type: '),
                ChoiceChip(
                  label: const Text('Expense'),
                  selected: _selectedType == CategoryType.expense,
                  onSelected: (val) => setState(() => _selectedType = CategoryType.expense),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('Income'),
                  selected: _selectedType == CategoryType.income,
                  onSelected: (val) => setState(() => _selectedType = CategoryType.income),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('Select Icon:'),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _icons.length,
                itemBuilder: (context, index) => IconButton(
                  icon: Icon(_icons[index], color: _selectedIcon == _icons[index] ? Colors.teal : Colors.grey),
                  onPressed: () => setState(() => _selectedIcon = _icons[index]),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Select Color:'),
            SizedBox(
              height: 50,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _colors.length,
                itemBuilder: (context, index) => GestureDetector(
                  onTap: () => setState(() => _selectedColor = _colors[index]),
                  child: Container(
                    width: 40,
                    height: 40,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: _colors[index],
                      shape: BoxShape.circle,
                      border: _selectedColor == _colors[index] ? Border.all(width: 3, color: Colors.black) : null,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _addCategory,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                child: const Text('Create Category'),
              ),
            ),
            const Divider(height: 40),
            const Text('Existing Categories', 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ...categories.map((cat) => ListTile(
              leading: CircleAvatar(backgroundColor: cat.color, child: Icon(cat.icon, color: Colors.white, size: 20)),
              title: Text(cat.name),
              subtitle: Text(cat.type.name.toUpperCase()),
            )),
          ],
        ),
      ),
    );
  }
}
