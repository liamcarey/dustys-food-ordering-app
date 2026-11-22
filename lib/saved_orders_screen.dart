import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'edit_order_screen.dart';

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

  Future<void> deleteOrder(int orderId) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Delete Order'),
      content: const Text(
        'Are you sure you want to delete this saved order?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true || !mounted) return;

  try {
    await DatabaseHelper.instance.deleteOrderPlan(orderId);

    if (!mounted) return;

    setState(() {
      if (isSearching && selectedDate != null) {
        orders = DatabaseHelper.instance.getOrdersByDate(selectedDate!);
      } else {
        orders = DatabaseHelper.instance.getOrderPlans();
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order deleted successfully!'),
      ),
    );
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Error deleting order: $e'),
      ),
    );
  }
}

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
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.edit,
                          color: Colors.blue,
                        ),
                        tooltip: 'Edit Order',
                        onPressed: () async {
                          final updated = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditOrderScreen(
                                order: order,
                              ),
                            ),
                          );

                          if (!mounted) return;

                          if (updated == true) {
                            setState(() {
                              if (isSearching && selectedDate != null) {
                                orders = DatabaseHelper.instance.getOrdersByDate(
                                  selectedDate!,
                                );
                              } else {
                                orders = DatabaseHelper.instance.getOrderPlans();
                              }
                            });
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        tooltip: 'Delete Order',
                        onPressed: () {
                          deleteOrder(order['id'] as int);
                        },
                      ),
                    ],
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