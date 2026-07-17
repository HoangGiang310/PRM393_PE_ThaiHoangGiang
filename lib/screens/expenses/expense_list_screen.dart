import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/expense_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/expense_provider.dart';
import '../../utils/formatters.dart';
import '../../widgets/expense_tile.dart';
import '../../widgets/loading_indicator.dart';
import 'expense_form_screen.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    final userId = context.read<AuthProvider>().userId;
    if (userId != null) {
      context.read<ExpenseProvider>().loadExpenses(userId);
    }
  }

  Future<void> _pickMonth() async {
    final provider = context.read<ExpenseProvider>();
    final userId = context.read<AuthProvider>().userId;
    if (userId == null) return;

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(provider.filterYear, provider.filterMonth),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Select any date in the month to view',
    );
    if (picked != null) {
      provider.setFilterMonthYear(picked.month, picked.year, userId);
    }
  }

  Future<void> _openForm({ExpenseModel? expense}) async {
    final userId = context.read<AuthProvider>().userId;
    if (userId == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExpenseFormScreen(userId: userId, expense: expense),
      ),
    );
  }

  Future<void> _confirmDelete(ExpenseModel expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: Text('Delete "${expense.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Delete')),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final userId = context.read<AuthProvider>().userId;
    if (userId == null) return;

    final ok = await context
        .read<ExpenseProvider>()
        .removeExpense(expenseId: expense.id, userId: userId);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Expense deleted' : 'Failed to delete expense')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _pickMonth,
                    child: Row(
                      children: [
                        const Icon(Icons.calendar_month_outlined),
                        const SizedBox(width: 8),
                        Text(
                          Formatters.monthYear(provider.filterMonth, provider.filterYear),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                Text(
                  'Total: ${Formatters.currency(provider.totalForFilter)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: provider.isLoading
                ? const LoadingIndicator()
                : RefreshIndicator(
                    onRefresh: () async => _load(),
                    child: provider.expenses.isEmpty
                        ? ListView(
                            children: const [
                              SizedBox(height: 120),
                              Center(child: Text('No expenses for this month. Tap + to add one.')),
                            ],
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.only(top: 8, bottom: 80),
                            itemCount: provider.expenses.length,
                            itemBuilder: (context, index) {
                              final expense = provider.expenses[index];
                              return ExpenseTile(
                                expense: expense,
                                onTap: () => _openForm(expense: expense),
                                onDelete: () => _confirmDelete(expense),
                              );
                            },
                          ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
