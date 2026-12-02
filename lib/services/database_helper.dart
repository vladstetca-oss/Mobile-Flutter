import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/food_item.dart';
import '../models/seed_data.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('moms_kitchen.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Bumped to version 3 to add the quantity column
    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        cost REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        target_cost REAL NOT NULL,
        total_cost REAL NOT NULL
      )
    ''');

    // Added 'quantity' column here!
    await db.execute('''
      CREATE TABLE order_plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        food_item_id INTEGER NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (plan_id) REFERENCES order_plans (id) ON DELETE CASCADE,
        FOREIGN KEY (food_item_id) REFERENCES food_items (id)
      )
    ''');

    for (var item in seedFoodItems) {
      await db.insert('food_items', item.toMap());
    }
  }

  Future<List<FoodItem>> getAllFoodItems() async {
    final db = await instance.database;
    final result = await db.query('food_items', orderBy: 'name ASC');
    return result.map((json) => FoodItem.fromMap(json)).toList();
  }

  // Accepts a Map of ItemID -> Quantity
  Future<int> saveOrderPlan({
    required String date,
    required double targetCost,
    required double totalCost,
    required Map<int, int> itemQuantities,
  }) async {
    final db = await instance.database;

    return await db.transaction((txn) async {
      final planId = await txn.insert('order_plans', {
        'date': date,
        'target_cost': targetCost,
        'total_cost': totalCost,
      });

      // Loop through the map and save each item with its quantity
      for (var entry in itemQuantities.entries) {
        await txn.insert('order_plan_items', {
          'plan_id': planId,
          'food_item_id': entry.key,
          'quantity': entry.value,
        });
      }

      return planId;
    });
  }

  Future<Map<String, dynamic>?> getOrderPlanByDate(String date) async {
    final db = await instance.database;
    final result = await db.query('order_plans', where: 'date = ?', whereArgs: [date]);
    if (result.isNotEmpty) return result.first;
    return null;
  }

  Future<List<Map<String, dynamic>>> getAllOrderPlansDescending() async {
    final db = await instance.database;
    return await db.query('order_plans', orderBy: 'date DESC');
  }
  Future<int> insertFoodItem(FoodItem item) async {
    final db = await instance.database;
    return await db.insert('food_items', item.toMap());
  }

  Future<int> updateFoodItem(FoodItem item) async {
    final db = await instance.database;
    return await db.update(
      'food_items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteFoodItem(int id) async {
    final db = await instance.database;
    return await db.delete(
      'food_items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}