
import 'package:flutter/material.dart';
import 'database/database_helper.dart';

class ManageMenuScreen extends StatefulWidget {
  const ManageMenuScreen({super.key});

  @override
  State<ManageMenuScreen> createState() => _ManageMenuScreenState();
}

class _ManageMenuScreenState extends State<ManageMenuScreen> {
  late Future<List<Map<String, dynamic>>> menuItems;

  @override
  void initState() {
    super.initState();
    refreshMenu();
  }

  // Reload menu items after database changes.
  void refreshMenu() {
    setState(() {
      menuItems = DatabaseHelper.instance.getFoodItems();
    });
  }

  // Display a form for adding or editing food items.
  Future<void> showFoodDialog({
    Map<String, dynamic>? food,
  }) async {
    final nameController = TextEditingController(
      text: food?['name'] as String? ?? '',
    );

    final priceController = TextEditingController(
      text: food == null ? '' : food['price'].toString(),
    );

    final isEditing = food != null;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(isEditing ? 'Edit Food Item' : 'Add Food Item'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Food Name',
                  ),
                ),
                TextField(
                  controller: priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Price (\$)',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final name = nameController.text.trim();
                  final price = double.tryParse(priceController.text);

                  if (name.isEmpty ||
                      price == null ||
                      !price.isFinite ||
                      price <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Enter a valid name and price.'),
                      ),
                    );
                    return;
                  }

                  try {
                    if (isEditing) {
                      await DatabaseHelper.instance.updateFoodItem(
                        food['id'] as int,
                        name,
                        price,
                      );
                    } else {
                      await DatabaseHelper.instance.addFoodItem(
                        name,
                        price,
                      );
                    }

                    if (!mounted) return;

                    Navigator.pop(dialogContext);
                    refreshMenu();
                  } catch (e) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                },
                child: Text(isEditing ? 'Update' : 'Add'),
              ),
            ],
          );
        },
      );
    } finally {
      // Allow the dialog transition to finish before disposing.
      await Future<void>.delayed(const Duration(milliseconds: 300));
      nameController.dispose();
      priceController.dispose();
    }
  }

  // Ask for confirmation before deleting a food item.
  Future<void> deleteFood(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Food Item'),
        content: const Text(
          'Are you sure you want to delete this food item?',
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
      await DatabaseHelper.instance.deleteFoodItem(id);

      if (!mounted) return;
      refreshMenu();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error deleting item: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Menu'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showFoodDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Add Food'),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: menuItems,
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

          final items = snapshot.data!;

          if (items.isEmpty) {
            return const Center(
              child: Text('No food items available.'),
            );
          }

          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) {
              final food = items[index];

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: ListTile(
                  title: Text(food['name'] as String),
                  subtitle: Text(
                    '\$${(food['price'] as num).toStringAsFixed(2)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        tooltip: 'Edit food item',
                        onPressed: () => showFoodDialog(food: food),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        tooltip: 'Delete food item',
                        onPressed: () =>
                            deleteFood(food['id'] as int),
                      ),
                    ],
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
