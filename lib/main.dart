import 'package:flutter/material.dart';
import 'database/database_helper.dart';

void main() {
  runApp(const DustysApp());
}

class DustysApp extends StatelessWidget {
  const DustysApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Dusty's",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFFFF8ED),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB7472A),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFB7472A),
          foregroundColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}


class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Map<String, dynamic>>> menuItems;

  @override
  void initState() {
    super.initState();
    menuItems = DatabaseHelper.instance.getFoodItems();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dusty's Mexican Kitchen"),
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: menuItems,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error loading menu: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final items = snapshot.data!;

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final item = items[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: ListTile(
                  leading: const Icon(
                    Icons.restaurant,
                    color: Color(0xFFB7472A),
                  ),
                  title: Text(item['name'] as String),
                  trailing: Text(
                    '\$${(item['price'] as num).toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
