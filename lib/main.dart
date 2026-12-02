import 'package:flutter/material.dart';
import 'package:mobile_3/theme.dart';
import 'services/database_helper.dart';
import 'models/food_item.dart';
import 'package:intl/intl.dart';
import 'history_screen.dart';
import 'manage_items_screen.dart';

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
  // Map to track how many of each item is selected
  final Map<int, int> _itemQuantities = {};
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
      if (_itemQuantities.containsKey(item.id)) {
        newTotal += (item.cost * _itemQuantities[item.id]!);
      }
    }
    setState(() {
      _currentTotal = newTotal;
    });
  }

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

  Future<void> _savePlan() async {
    if (_itemQuantities.isEmpty) {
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
      itemQuantities: _itemQuantities, // Pass the map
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
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Manage Menu',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ManageItemsScreen()),
              ).then((_) => setState(() {
                // Refresh food list when returning
                _foodItemsFuture = DatabaseHelper.instance.getAllFoodItems();
              }));
            },
          ),
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Order History',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const HistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: _pickDate,
            tooltip: 'Pick Date',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.brown[100],
            padding: const EdgeInsets.all(12.0),
            child: Text(
              'Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}',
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
                    final quantity = _itemQuantities[item.id] ?? 0;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        title: Text(item.name),
                        subtitle: Text('\$${item.cost.toStringAsFixed(2)} each'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Minus Button
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                              onPressed: quantity > 0 ? () {
                                setState(() {
                                  if (quantity == 1) {
                                    _itemQuantities.remove(item.id);
                                  } else {
                                    _itemQuantities[item.id!] = quantity - 1;
                                  }
                                });
                                _updateTotal(items);
                              } : null,
                            ),
                            // Quantity Display
                            Text('$quantity', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            // Plus Button
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                              onPressed: () {
                                if (_currentTotal + item.cost > _targetCost) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Over budget! Increase target or remove items.'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }
                                setState(() {
                                  _itemQuantities[item.id!] = quantity + 1;
                                });
                                _updateTotal(items);
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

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