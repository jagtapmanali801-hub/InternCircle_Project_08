import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

void main() => runApp(const ExpenseTrackerApp());

const categories = ['Food', 'Travel', 'Shopping', 'Bills', 'Health', 'Other'];
const navy = Color(0xFF172554);
const blue = Color(0xFF2563EB);

class Expense {
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  const Expense(this.title, this.amount, this.category, this.date);
}

double totalOf(List<Expense> items) =>
    items.fold(0.0, (sum, expense) => sum + expense.amount);

Map<String, double> totalsByCategory(List<Expense> items) {
  final totals = <String, double>{};
  for (final expense in items) {
    totals[expense.category] =
        (totals[expense.category] ?? 0.0) + expense.amount;
  }
  return totals;
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Expense Tracker',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: blue),
          scaffoldBackgroundColor: const Color(0xFFF5F7FB),
          fontFamily: 'Roboto',
        ),
        home: const DashboardPage(),
      );
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final List<Expense> _expenses = [
    Expense('Groceries', 850, 'Food', DateTime(2026, 12, 28)),
    Expense('Metro pass', 500, 'Travel', DateTime(2026, 12, 27)),
    Expense('Dinner', 420, 'Food', DateTime(2026, 12, 26)),
    Expense('Electricity bill', 1200, 'Bills', DateTime(2026, 12, 24)),
    Expense('Notebook', 180, 'Shopping', DateTime(2026, 12, 22)),
  ];
  String _filter = 'All';
  final _currency = NumberFormat.currency(locale: 'en_IN', symbol: 'Rs. ', decimalDigits: 2);
  final _dateFormat = DateFormat('dd MMM yyyy');

  List<Expense> get _sorted {
    final result = [..._expenses]..sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  List<Expense> get _visible => _filter == 'All'
      ? _sorted
      : _sorted.where((e) => e.category == _filter).toList();

  Future<void> _addExpense() async {
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    String category = categories.first;
    DateTime date = DateTime.now();
    final formKey = GlobalKey<FormState>();
    final result = await showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => Container(
          padding: EdgeInsets.fromLTRB(22, 22, 22, MediaQuery.of(context).viewInsets.bottom + 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                const Text('Add new expense', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navy)),
                const SizedBox(height: 18),
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Expense title', hintText: 'e.g. Lunch', prefixIcon: Icon(Icons.edit_outlined), border: OutlineInputBorder()),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Please enter a title' : null,
                ),
                const SizedBox(height: 13),
                TextFormField(
                  controller: amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount (INR)', prefixText: 'Rs. ', prefixIcon: Icon(Icons.currency_rupee), border: OutlineInputBorder()),
                  validator: (v) {
                    final amount = double.tryParse((v ?? '').trim());
                    if (amount == null || amount <= 0) return 'Enter an amount greater than zero';
                    return null;
                  },
                ),
                const SizedBox(height: 13),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Category', prefixIcon: Icon(Icons.category_outlined), border: OutlineInputBorder()),
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => setSheetState(() => category = v ?? categories.first),
                ),
                const SizedBox(height: 13),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: () async {
                    final picked = await showDatePicker(context: context, initialDate: date, firstDate: DateTime(2000), lastDate: DateTime(2100));
                    if (picked != null) setSheetState(() => date = picked);
                  },
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(_dateFormat.format(date)),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: blue, minimumSize: const Size.fromHeight(52)),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(sheetContext, Expense(titleController.text.trim(), double.parse(amountController.text.trim()), category, date));
                    }
                  },
                  child: const Text('Save expense'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
    titleController.dispose();
    amountController.dispose();
    if (result != null) setState(() => _expenses.add(result));
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Food': return const Color(0xFFF59E0B);
      case 'Travel': return const Color(0xFF0EA5E9);
      case 'Shopping': return const Color(0xFF8B5CF6);
      case 'Bills': return const Color(0xFFEF4444);
      case 'Health': return const Color(0xFF10B981);
      default: return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = totalOf(_expenses);
    final categoryTotals = totalsByCategory(_expenses);
    final maxTotal = categoryTotals.values.isEmpty ? 1.0 : categoryTotals.values.reduce((a, b) => a > b ? a : b);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Row(children: [Icon(Icons.account_balance_wallet_rounded, color: blue), SizedBox(width: 10), Text('Expense Tracker', style: TextStyle(fontWeight: FontWeight.bold, color: navy))]),
        actions: [IconButton(onPressed: _addExpense, tooltip: 'Add expense', icon: const Icon(Icons.add_circle_outline, color: blue, size: 28)), const SizedBox(width: 8)],
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: _addExpense, backgroundColor: blue, foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('Add expense')),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 20, 18, 100), children: [
          const Text('YOUR FINANCES', style: TextStyle(letterSpacing: 1.5, fontWeight: FontWeight.bold, color: Color(0xFF64748B), fontSize: 12)),
          const SizedBox(height: 6),
          const Text('Overview', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: navy)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF1D4ED8), Color(0xFF4338CA)]), borderRadius: BorderRadius.circular(22), boxShadow: [BoxShadow(color: blue.withValues(alpha: .18), blurRadius: 18, offset: const Offset(0, 8))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [Icon(Icons.account_balance_wallet_outlined, color: Colors.white70), SizedBox(width: 8), Text('Total expenses', style: TextStyle(color: Colors.white70, fontSize: 14))]),
              const SizedBox(height: 10),
              Text(_currency.format(total), style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('${_expenses.length} transactions recorded', style: const TextStyle(color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 24),
          const Text('Spending by category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
          const SizedBox(height: 12),
          if (categoryTotals.isEmpty)
            const _EmptyState(message: 'Add an expense to see your chart.')
          else
            ...categoryTotals.entries.map((entry) {
              final barWidth = (entry.value / maxTotal).clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.only(bottom: 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(_currency.format(entry.value), style: const TextStyle(fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 7),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        height: 11,
                        color: const Color(0xFFE7ECF4),
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: barWidth,
                          child: Container(color: _categoryColor(entry.key)),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          const SizedBox(height: 12),
          const Text('Recent expenses', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
          const SizedBox(height: 12),
          SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: ['All', ...categories].map((c) => Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(label: Text(c), selected: _filter == c, selectedColor: const Color(0xFFDBEAFE), onSelected: (_) => setState(() => _filter = c)),
          )).toList())),
          const SizedBox(height: 10),
          if (_visible.isEmpty) const _EmptyState(message: 'No expenses in this category yet.') else ..._visible.map((expense) => Card(
            elevation: 0,
            color: Colors.white,
            margin: const EdgeInsets.only(bottom: 9),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Dismissible(
              key: ObjectKey(expense),
              direction: DismissDirection.endToStart,
              background: Container(alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(16)), child: const Icon(Icons.delete_outline, color: Colors.white)),
              onDismissed: (_) => setState(() => _expenses.remove(expense)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                leading: CircleAvatar(backgroundColor: _categoryColor(expense.category).withValues(alpha: .13), child: Icon(_iconFor(expense.category), color: _categoryColor(expense.category))),
                title: Text(expense.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${expense.category} • ${_dateFormat.format(expense.date)}'),
                trailing: Text(_currency.format(expense.amount), style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
              ),
            ),
          )),
          const SizedBox(height: 12),
          const Center(child: Text('Swipe an expense left to delete it', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12))),
        ]),
      ),
    );
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'Food': return Icons.restaurant;
      case 'Travel': return Icons.directions_bus;
      case 'Shopping': return Icons.shopping_bag_outlined;
      case 'Bills': return Icons.receipt_long;
      case 'Health': return Icons.health_and_safety_outlined;
      default: return Icons.more_horiz;
    }
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Center(child: Text(message, style: const TextStyle(color: Color(0xFF64748B)))));
}
