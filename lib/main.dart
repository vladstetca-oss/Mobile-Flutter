import 'package:flutter/material.dart';
import 'package:mobile_3/theme.dart';
import 'services/database_helper.dart';
import 'models/food_item.dart';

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

  // State variables for the order logic
  final TextEditingController _targetCostController = TextEditingController();
  final Set<int> _selectedItemIds = {};
  double _currentTotal = 0.0;
  double _targetCost = 0.0;

  @override
  void initState() {
    super.initState();
    _foodItemsFuture = DatabaseHelper.instance.getAllFoodItems();
  }

  // Recalculates total cost whenever an item is checked/unchecked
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mom's Kitchen - Order")),
      body: Column(
        children: [
          // Top section: Target Cost Input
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

          // Middle section: List of items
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
                        // Budget Validation Logic
                        if (value == true) {
                          if (_currentTotal + item.cost > _targetCost) {
                            // Show warning if going over budget
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Over budget! Increase target or remove items.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return; // Do not select the item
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

          // Bottom section: Total display
          Container(
            padding: const EdgeInsets.all(16.0),
            color: AppColors.sage,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Current Total:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  '\$${_currentTotal.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}