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

    // Increment version to 2 to force a database upgrade
    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // 1. Create food_items table
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        cost REAL NOT NULL
      )
    ''');

    // 2. Create order_plans table
    await db.execute('''
      CREATE TABLE order_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        target_cost REAL NOT NULL,
        total_cost REAL NOT NULL
      )
    ''');

    // 3. Create order_plan_items (Join table)
    await db.execute('''
      CREATE TABLE order_plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        food_item_id INTEGER NOT NULL,
        FOREIGN KEY (plan_id) REFERENCES order_plans (id) ON DELETE CASCADE,
        FOREIGN KEY (food_item_id) REFERENCES food_items (id)
      )
    ''');

    // Seed the initial items
    for (var item in seedFoodItems) {
      await db.insert('food_items', item.toMap());
    }
  }

  Future<List<FoodItem>> getAllFoodItems() async {
    final db = await instance.database;
    final result = await db.query('food_items', orderBy: 'name ASC');
    return result.map((json) => FoodItem.fromMap(json)).toList();
  }

  // NEW: Save the order plan and its items in a transaction
  Future<int> saveOrderPlan({
    required String date,
    required double targetCost,
    required double totalCost,
    required List<int> foodItemIds,
  }) async {
    final db = await instance.database;

    // Use a transaction so if something fails, nothing is saved
    return await db.transaction((txn) async {
      // 1. Insert the order plan
      final planId = await txn.insert('order_plans', {
        'date': date,
        'target_cost': targetCost,
        'total_cost': totalCost,
      });

      // 2. Insert the selected items linked to this plan
      for (var itemId in foodItemIds) {
        await txn.insert('order_plan_items', {
          'plan_id': planId,
          'food_item_id': itemId,
        });
      }

      return planId;
    });
  }
}