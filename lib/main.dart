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
  final TextEditingController budgetController = TextEditingController();

  double dailyBudget = 0.0;
  double totalCost = 0.0;
  DateTime selectedDate = DateTime.now();

  final Set<int> selectedItems = {};

  @override
  void initState() {
    super.initState();
    menuItems = DatabaseHelper.instance.getFoodItems();
  }

  void updateBudget() {
    final double newBudget =
        double.tryParse(budgetController.text) ?? 0.0;

    setState(() {
      dailyBudget = newBudget > 0 ? newBudget : 0.0;

      // Clear selections if the new budget is too small.
      if (totalCost > dailyBudget) {
        selectedItems.clear();
        totalCost = 0.0;
      }
    });
  }

  Future<void> pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null && mounted) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dusty's Mexican Kitchen"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: budgetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Daily Budget (\$)',
                hintText: 'Enter your spending limit',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
              onChanged: (value) {
                updateBudget();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: OutlinedButton.icon(
              onPressed: pickDate,
              icon: const Icon(Icons.calendar_today),
              label: Text(
                'Order Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: \$${totalCost.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Remaining: \$${(dailyBudget - totalCost).toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xFFB7472A),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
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
              final int itemId = item['id'] as int;
              final double price = (item['price'] as num).toDouble();
              final bool isSelected = selectedItems.contains(itemId);

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: ListTile(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        selectedItems.remove(itemId);
                        totalCost -= price;
                      } else if (dailyBudget > 0 &&
                          totalCost + price <= dailyBudget + 0.000001) {
                        selectedItems.add(itemId);
                        totalCost += price;
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Cannot add item. Daily budget would be exceeded.',
                            ),
                          ),
                        );
                      }
                    });
                  },
                  selectedTileColor: const Color(0xFFFFE0D2),
                  tileColor: isSelected ? const Color(0xFFFFE0D2) : null,
                  leading: Icon(
                    isSelected ? Icons.check_circle : Icons.restaurant,
                    color: isSelected
                        ? Colors.green
                        : const Color(0xFFB7472A),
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
        ), // FutureBuilder
      ), // Expanded
    ], // Column children
  ), // Column
  ); // Scaffold
    } // build
  } // _HomeScreenState
