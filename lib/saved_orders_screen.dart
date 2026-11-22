import 'package:flutter/material.dart';
import 'database/database_helper.dart';

class SavedOrdersScreen extends StatefulWidget {
  const SavedOrdersScreen({super.key});

  @override
  State<SavedOrdersScreen> createState() =>
      _SavedOrdersScreenState();
}

class _SavedOrdersScreenState extends State<SavedOrdersScreen> {
  late Future<List<Map<String, dynamic>>> orders;
  DateTime selectedDate = DateTime.now();
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    loadOrders();
  }

  // Load saved order plans from SQLite.
  void loadOrders() {
    orders = DatabaseHelper.instance.getOrderPlans();
  }


  // Open a calendar to choose the order date.
  Future<void> pickSearchDate() async {
    final picked = await showDatePicker(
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

  // Search for orders matching the selected date.
  void searchOrders() {
    setState(() {
      isSearching = true;
      orders = DatabaseHelper.instance.getOrdersByDate(selectedDate);
    });
  }

  // Return to the complete list of saved orders.
  void showAllOrders() {
    setState(() {
      isSearching = false;
      loadOrders();
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Orders'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                OutlinedButton.icon(
                  onPressed: pickSearchDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    'Search Date: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: searchOrders,
                        child: const Text('Search Orders'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: showAllOrders,
                        child: const Text('Show All'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(

        future: orders,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final orderList = snapshot.data!;

          if (orderList.isEmpty) {
            return Center(
              child: Text(
                isSearching
                    ? 'No orders found for this date.'
                    : 'No saved orders found.',
              ),
            );
          }

          return ListView.builder(
            itemCount: orderList.length,
            itemBuilder: (context, index) {
              final order = orderList[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.receipt_long,
                    color: Color(0xFFB7472A),
                  ),
                  title: Text(
                    'Order #${order['id']}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Date: ${order['order_date']}\n'
                    'Budget: \$${(order['daily_budget'] as num).toStringAsFixed(2)}\n'
                    'Total: \$${(order['total_cost'] as num).toStringAsFixed(2)}',
                  ),
                  children: [
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: DatabaseHelper.instance.getOrderItems(
                        order['id'] as int,
                      ),
                      builder: (context, itemSnapshot) {
                        if (itemSnapshot.hasError) {
                          return const ListTile(
                            title: Text('Error loading food items.'),
                          );
                        }

                        if (!itemSnapshot.hasData) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(),
                          );
                        }

                        final foodItems = itemSnapshot.data!;

                        if (foodItems.isEmpty) {
                          return const ListTile(
                            title: Text('No food items found.'),
                          );
                        }

                        return Column(
                          children: foodItems.map((food) {
                            return ListTile(
                              leading: const Icon(
                                Icons.restaurant_menu,
                                color: Color(0xFFB7472A),
                              ),
                              title: Text(food['name'] as String),
                              trailing: Text(
                                '\$${(food['price'] as num).toStringAsFixed(2)}',
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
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
      } // _SavedOrdersScreenState