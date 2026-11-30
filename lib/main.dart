import 'package:flutter/material.dart';
import 'package:mobile_3/theme.dart';
import 'services/database_helper.dart';
import 'models/food_item.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MomsKitchenApp());
}

class MomsKitchenApp extends StatelessWidget {
  const MomsKitchenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Mom's Kitchen",
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const OrderScreen(),
    );
  }
}

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  late Future<List<FoodItem>> _foodItemsFuture;

  final TextEditingController _targetCostController = TextEditingController();
  final Set<int> _selectedItemIds = {};
  double _currentTotal = 0.0;
  double _targetCost = 0.0;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _foodItemsFuture = DatabaseHelper.instance.getAllFoodItems();
  }

  void _updateTotal(List<FoodItem> allItems) {
    double newTotal = 0.0;
    for (var item in allItems) {
      if (_selectedItemIds.contains(item.id)) {
        newTotal += item.cost;
      }
    }
    setState(() {
      _currentTotal = newTotal;
    });
  }

  // NEW: Date Picker function
  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // NEW: Save function
  Future<void> _savePlan() async {
    if (_selectedItemIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one item to save.')),
      );
      return;
    }

    final dateString = DateFormat('yyyy-MM-dd').format(_selectedDate);

    await DatabaseHelper.instance.saveOrderPlan(
      date: dateString,
      targetCost: _targetCost,
      totalCost: _currentTotal,
      foodItemIds: _selectedItemIds.toList(),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order plan saved successfully!'), backgroundColor: Colors.green),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mom's Kitchen - Order"),
        actions: [
          // Date Picker Button
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _pickDate,
            tooltip: 'Pick Date',
          ),
        ],
      ),
      body: Column(
        children: [
          // Date Display
          Container(
            width: double.infinity,
            color: Colors.brown[100],
            padding: const EdgeInsets.all(12.0),
            child: Text(
              'Date selected: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _targetCostController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Target Cost per Day (\$)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
              onChanged: (value) {
                setState(() {
                  _targetCost = double.tryParse(value) ?? 0.0;
                });
              },
            ),
          ),

          Expanded(
            child: FutureBuilder<List<FoodItem>>(
              future: _foodItemsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No items found.'));
                }

                final items = snapshot.data!;
                return ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final isSelected = _selectedItemIds.contains(item.id);

                    return CheckboxListTile(
                      title: Text(item.name),
                      subtitle: Text('\$${item.cost.toStringAsFixed(2)}'),
                      value: isSelected,
                      onChanged: (bool? value) {
                        if (value == true) {
                          if (_currentTotal + item.cost > _targetCost) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Over budget! Increase target or remove items.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          _selectedItemIds.add(item.id!);
                        } else {
                          _selectedItemIds.remove(item.id);
                        }
                        _updateTotal(items);
                      },
                    );
                  },
                );
              },
            ),
          ),

          // Total & Save Button section
          Container(
            padding: const EdgeInsets.all(16.0),
            color: AppColors.sage,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total:', style: TextStyle(color: Colors.white, fontSize: 16)),
                    Text(
                      '\$${_currentTotal.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _savePlan,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Plan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brickRed,
                    foregroundColor: Colors.white,
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}