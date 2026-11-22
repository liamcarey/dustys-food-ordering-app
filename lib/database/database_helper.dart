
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
    version: 2,
    onCreate: _createDB,
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await _createOrderTables(db);
      }
    },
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
    await _createOrderTables(db);
  }

  // Create tables for saved order plans and their food items.
  Future<void> _createOrderTables(Database db) async {
    await db.execute('''
      CREATE TABLE order_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_date TEXT NOT NULL,
        daily_budget REAL NOT NULL,
        total_cost REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE order_plan_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        order_plan_id INTEGER NOT NULL,
        food_item_id INTEGER NOT NULL,
        FOREIGN KEY (order_plan_id) REFERENCES order_plans(id),
        FOREIGN KEY (food_item_id) REFERENCES food_items(id)
      )
    ''');
  }

  // Retrieve all food items, sorted alphabetically.
  Future<List<Map<String, dynamic>>> getFoodItems() async {
    final db = await database;

    return await db.query(
      'food_items',
      orderBy: 'name ASC',
    );
  }

  // Save an order plan and its selected food items together.
  Future<int> saveOrderPlan({
    required DateTime date,
    required double budget,
    required List<int> foodItemIds,
  })async {
    final db = await database;

    if (budget <= 0 || foodItemIds.isEmpty) {
      throw ArgumentError('Enter a valid budget and select food items.');
    }

    return await db.transaction((txn) async {
      double total = 0.0;

      // Read prices directly from the database.
      for (final foodId in foodItemIds) {
        final results = await txn.query(
          'food_items',
          columns: ['price'],
          where: 'id = ?',
          whereArgs: [foodId],
        );

        if (results.isEmpty) {
          throw Exception('Food item $foodId was not found.');
        }

        total += (results.first['price'] as num).toDouble();
      }

      if (total > budget + 0.000001) {
        throw Exception('Order exceeds the daily budget.');
      }

      // Store the date without a time component.
      final orderDate =
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';

      final orderId = await txn.insert('order_plans', {
        'order_date': orderDate,
        'daily_budget': budget,
        'total_cost': total,
      });

      for (final foodId in foodItemIds) {
        await txn.insert('order_plan_items', {
          'order_plan_id': orderId,
          'food_item_id': foodId,
        });
      }

      return orderId;
    });
  }

  // Retrieve all saved orders, newest first.
Future<List<Map<String, dynamic>>> getOrderPlans() async {
  final db = await database;

  return await db.query(
    'order_plans',
    orderBy: 'order_date DESC, id DESC',
  );
}

  // Retrieve all order plans saved for a specific date.
  Future<List<Map<String, dynamic>>> getOrdersByDate(
    DateTime date,
  ) async {
    final db = await database;

    final formattedDate =
        '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    return await db.query(
      'order_plans',
      where: 'order_date = ?',
      whereArgs: [formattedDate],
      orderBy: 'id DESC',
    );
  }


  // Retrieve the food items belonging to a saved order.
  Future<List<Map<String, dynamic>>> getOrderItems(int orderId) async {
    final db = await database;

    return await db.rawQuery('''
      SELECT food_items.id, food_items.name, food_items.price
      FROM order_plan_items
      INNER JOIN food_items
        ON order_plan_items.food_item_id = food_items.id
      WHERE order_plan_items.order_plan_id = ?
      ORDER BY food_items.name ASC
    ''', [orderId]);
  }



}
