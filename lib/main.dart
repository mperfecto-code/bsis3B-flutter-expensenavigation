import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class Expense {
  String title;
  double amount;

  Expense({required this.title, required this.amount});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Expense Tracker",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ExpenseListScreen(),
    );
  }
}

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {

  List<Expense> expenses = [
    Expense(title: "Groceries", amount: 450.20),
    Expense(title: "Coffee", amount: 120.50),
    Expense(title: "Transport", amount: 60.00),
  ];

  double get totalExpenses {
    double total = 0;
    for (var e in expenses) {
      total += e.amount;
    }
    return total;
  }

  Future<void> addExpense() async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddExpenseScreen(),
      ),
    );

    if (result != null && result is Expense) {
      setState(() {
        expenses.add(result);
      });
    }
  }

  Future<void> editExpense(int index) async {

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddExpenseScreen(
          expense: expenses[index],
        ),
      ),
    );

    if (result != null && result is Expense) {
      setState(() {
        expenses[index] = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Expense Tracker"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            /// TOTAL CARD
            Card(
              elevation: 4,
              color: Colors.deepPurple,

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [

                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Total Expenses",
                          style: TextStyle(
                            color: Colors.white70,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "This Month",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    Text(
                      "₱${totalExpenses.toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            /// EXPENSE LIST
            Expanded(
              child: ListView.builder(
                itemCount: expenses.length,

                itemBuilder: (context, index) {

                  final expense = expenses[index];

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.only(bottom: 12),

                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: Colors.deepPurple,
                        child: Icon(Icons.payments, color: Colors.white),
                      ),

                      title: Text(
                        expense.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      subtitle: const Text("Tap to edit"),

                      trailing: Text(
                        "₱${expense.amount.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.green,
                        ),
                      ),

                      onTap: () {
                        editExpense(index);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: addExpense,
        icon: const Icon(Icons.add),
        label: const Text("Add Expense"),
      ),
    );
  }
}

class AddExpenseScreen extends StatefulWidget {

  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {

  final _formKey = GlobalKey<FormState>();

  final TextEditingController titleController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.expense != null) {
      titleController.text = widget.expense!.title;
      amountController.text = widget.expense!.amount.toString();
    }
  }

  void saveExpense() {

    if (_formKey.currentState!.validate()) {

      final expense = Expense(
        title: titleController.text,
        amount: double.parse(amountController.text),
      );

      Navigator.pop(context, expense);
    }
  }

  void cancel() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {

    final isEditing = widget.expense != null;

    return Scaffold(

      appBar: AppBar(
        title: Text(isEditing ? "Edit Expense" : "Add Expense"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,

          child: Column(
            children: [

              TextFormField(
                controller: titleController,

                decoration: const InputDecoration(
                  labelText: "Expense Title",
                  border: OutlineInputBorder(),
                ),

                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return "Title cannot be empty";
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: amountController,

                decoration: const InputDecoration(
                  labelText: "Amount (₱)",
                  border: OutlineInputBorder(),
                ),

                keyboardType: TextInputType.number,

                validator: (value) {

                  if (value == null || value.isEmpty) {
                    return "Enter amount";
                  }

                  final number = double.tryParse(value);

                  if (number == null || number <= 0) {
                    return "Amount must be greater than 0";
                  }

                  return null;
                },
              ),

              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                children: [

                  ElevatedButton.icon(
                    onPressed: saveExpense,
                    icon: const Icon(Icons.save),
                    label: const Text("Save"),
                  ),

                  OutlinedButton.icon(
                    onPressed: cancel,
                    icon: const Icon(Icons.close),
                    label: const Text("Cancel"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}