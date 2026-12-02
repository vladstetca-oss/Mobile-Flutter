import 'package:flutter/material.dart';
import 'models/food_item.dart';
import 'services/database_helper.dart';
import 'theme.dart';

class ManageItemsScreen extends StatefulWidget {
  const ManageItemsScreen({super.key});

  @override
  State<ManageItemsScreen> createState() => _ManageItemsScreenState();
}

class _ManageItemsScreenState extends State<ManageItemsScreen> {
  late Future<List<FoodItem>> _itemsFuture;

  @override
  void initState() {
    super.initState();
    _refreshItems();
  }

  void _refreshItems() {
    setState(() {
      _itemsFuture = DatabaseHelper.instance.getAllFoodItems();
    });
  }

  // Show a dialog to Add or Edit an item
  void _showItemDialog({FoodItem? item}) {
    final nameController = TextEditingController(text: item?.name ?? '');
    final costController = TextEditingController(text: item?.cost.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(item == null ? 'Add Food Item' : 'Edit Food Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Item Name'),
            ),
            TextField(
              controller: costController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Cost (\$)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text;
              final cost = double.tryParse(costController.text) ?? 0.0;
              if (name.isEmpty || cost <= 0) return;

              if (item == null) {
                await DatabaseHelper.instance.insertFoodItem(FoodItem(name: name, cost: cost));
              } else {
                await DatabaseHelper.instance.updateFoodItem(FoodItem(id: item.id, name: name, cost: cost));
              }

              if (!context.mounted) return;
              Navigator.pop(context);
              _refreshItems();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteItem(int id) async {
    await DatabaseHelper.instance.deleteFoodItem(id);
    _refreshItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Manage Menu Items")),
      body: FutureBuilder<List<FoodItem>>(
        future: _itemsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No items in menu.'));
          }

          final items = snapshot.data!;
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: ListTile(
                  title: Text(item.name),
                  subtitle: Text('\$${item.cost.toStringAsFixed(2)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => _showItemDialog(item: item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteItem(item.id!),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showItemDialog(),
        backgroundColor: AppColors.brickRed,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}