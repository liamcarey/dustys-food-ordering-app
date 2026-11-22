
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Use one database helper throughout the app.
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  // Open the existing database or create it if needed.
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'dustys.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Create the menu table and seed the initial food items.
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE food_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        price REAL NOT NULL
      )
    ''');

    final menuItems = <Map<String, Object>>[
      {'name': 'Beef Tacos', 'price': 12.99},
      {'name': 'Chicken Tacos', 'price': 11.99},
      {'name': 'Fish Tacos', 'price': 14.99},
      {'name': 'Shrimp Tacos', 'price': 15.99},
      {'name': 'Carnitas Tacos', 'price': 13.99},
      {'name': 'Beef Burrito', 'price': 14.99},
      {'name': 'Chicken Burrito', 'price': 13.99},
      {'name': 'Bean Burrito', 'price': 10.99},
      {'name': 'Steak Quesadilla', 'price': 15.99},
      {'name': 'Chicken Quesadilla', 'price': 13.99},
      {'name': 'Cheese Quesadilla', 'price': 9.99},
      {'name': 'Loaded Nachos', 'price': 12.99},
      {'name': 'Chicken Enchiladas', 'price': 15.99},
      {'name': 'Beef Enchiladas', 'price': 16.99},
      {'name': 'Steak Fajitas', 'price': 19.99},
      {'name': 'Chicken Fajitas', 'price': 17.99},
      {'name': 'Mexican Rice', 'price': 4.99},
      {'name': 'Refried Beans', 'price': 4.99},
      {'name': 'Guacamole and Chips', 'price': 7.99},
      {'name': 'Churros', 'price': 6.99},
    ];

    final batch = db.batch();

    for (final item in menuItems) {
      batch.insert('food_items', item);
    }

    await batch.commit(noResult: true);
  }

  // Retrieve all food items, sorted alphabetically.
  Future<List<Map<String, dynamic>>> getFoodItems() async {
    final db = await database;

    return await db.query(
      'food_items',
      orderBy: 'name ASC',
    );
  }
}
