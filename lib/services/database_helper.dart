import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/food_item.dart';
import '../models/seed_data.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  // Getter that initializes the database if it hasn't been created yet.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('moms_kitchen.db');
    return _database!;
  }

  // Opens the database and runs onCreate if it's the first time installing.
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Creates the tables and seeds the 20 food items.
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        cost REAL NOT NULL
      )
    ''');

    // Insert all our seed items into the table immediately after creating it.
    for (var item in seedFoodItems) {
      await db.insert('food_items', item.toMap());
    }
  }

  // A method to fetch all food items from the database.
  Future<List<FoodItem>> getAllFoodItems() async {
    final db = await instance.database;
    final result = await db.query('food_items', orderBy: 'name ASC');
    return result.map((json) => FoodItem.fromMap(json)).toList();
  }
}