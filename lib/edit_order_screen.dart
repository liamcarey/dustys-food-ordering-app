
import 'package:flutter/material.dart';
import 'database/database_helper.dart';

class EditOrderScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const EditOrderScreen({
    super.key,
    required this.order,
  });

  @override
  State<EditOrderScreen> createState() => _EditOrderScreenState();
}

class _EditOrderScreenState extends State<EditOrderScreen> {
  final budgetController = TextEditingController();

  List<Map<String, dynamic>> foodItems = [];
  Set<int> selectedItems = {};

  late DateTime selectedDate;
  double dailyBudget = 0;
  double totalCost = 0;

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    selectedDate = DateTime.parse(widget.order['order_date'] as String);
    dailyBudget = (widget.order['daily_budget'] as num).toDouble();
    budgetController.text = dailyBudget.toStringAsFixed(2);

    loadOrder();
  }

  Future<void> loadOrder() async {
    try {
      final menu = await DatabaseHelper.instance.getFoodItems();
      final existingItems = await DatabaseHelper.instance.getOrderItems(
        widget.order['id'] as int,
      );

      if (!mounted) return;

      setState(() {
        foodItems = menu;
        selectedItems = existingItems
            .map((item) => item['id'] as int)
            .toSet();
        calculateTotal();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading order: $e')),
      );
    }
  }

  void calculateTotal() {
    totalCost = 0;

    for (final food in foodItems) {
      if (selectedItems.contains(food['id'])) {
        totalCost += (food['price'] as num).toDouble();
      }
    }
  }

  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> saveChanges() async {
    final budget = double.tryParse(budgetController.text);

    if (budget == null || !budget.isFinite || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid daily budget.')),
      );
      return;
    }

    if (selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one food item.')),
      );
      return;
    }

    if (totalCost > budget) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order exceeds the daily budget.')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      await DatabaseHelper.instance.updateOrderPlan(
        orderId: widget.order['id'] as int,
        date: selectedDate,
        budget: budget,
        foodItemIds: selectedItems.toList(),
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating order: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Order'),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: budgetController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Daily Budget (\$)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (value) {
                          setState(() {
                            dailyBudget =
                                double.tryParse(value) ?? 0;
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton.icon(
                        onPressed: pickDate,
                        icon: const Icon(Icons.calendar_today),
                        label: Text(
                          'Date: ${selectedDate.year}-'
                          '${selectedDate.month.toString().padLeft(2, '0')}-'
                          '${selectedDate.day.toString().padLeft(2, '0')}',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Total: \$${totalCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Remaining: \$${(dailyBudget - totalCost).toStringAsFixed(2)}',
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: foodItems.length,
                    itemBuilder: (context, index) {
                      final food = foodItems[index];
                      final id = food['id'] as int;
                      final price = (food['price'] as num).toDouble();
                      final isSelected = selectedItems.contains(id);

                      return CheckboxListTile(
                        title: Text(food['name'] as String),
                        subtitle: Text(
                          '\$${price.toStringAsFixed(2)}',
                        ),
                        value: isSelected,
                        onChanged: (checked) {
                          setState(() {
                            if (checked == true) {
                              if (totalCost + price > dailyBudget) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'This item exceeds your budget.',
                                    ),
                                  ),
                                );
                                return;
                              }
                              selectedItems.add(id);
                            } else {
                              selectedItems.remove(id);
                            }

                            calculateTotal();
                          });
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveChanges,
                      child: Text(
                        isSaving ? 'Saving...' : 'Save Changes',
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
