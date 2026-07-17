import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../services/expense_service.dart';
import '../../utils/formatters.dart';
import '../../widgets/loading_indicator.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ExpenseService _expenseService = ExpenseService();

  bool _isLoading = true;
  double _total = 0;
  Map<String, double> _byCategory = {};
  int _month = DateTime.now().month;
  int _year = DateTime.now().year;

  static const _palette = [
    Colors.teal,
    Colors.orange,
    Colors.indigo,
    Colors.pink,
    Colors.green,
    Colors.purple,
    Colors.brown,
    Colors.cyan,
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final userId = context.read<AuthProvider>().userId;
    if (userId == null) return;

    setState(() => _isLoading = true);
    try {
      final total = await _expenseService.totalSpending(userId, month: _month, year: _year);
      final byCategory = await _expenseService.spendingByCategory(userId, month: _month, year: _year);
      await context.read<BudgetProvider>().load(userId, month: _month, year: _year);

      if (!mounted) return;
      setState(() {
        _total = total;
        _byCategory = byCategory;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load report: $e')),
      );
    }
  }

  Future<void> _changeMonth(int delta) async {
    var newMonth = _month + delta;
    var newYear = _year;
    if (newMonth > 12) {
      newMonth = 1;
      newYear++;
    } else if (newMonth < 1) {
      newMonth = 12;
      newYear--;
    }
    setState(() {
      _month = newMonth;
      _year = newYear;
    });
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final budgetProvider = context.watch<BudgetProvider>();

    return SafeArea(
      child: _isLoading
          ? const LoadingIndicator()
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => _changeMonth(-1)),
                      Text(Formatters.monthYear(_month, _year), style: Theme.of(context).textTheme.titleLarge),
                      IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => _changeMonth(1)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _statCard('Total Spending', Formatters.currency(_total), Colors.teal)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _statCard(
                          'Remaining Budget',
                          Formatters.currency(budgetProvider.remaining),
                          budgetProvider.remaining < 0 ? Colors.redAccent : Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Spending by Category', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  _byCategory.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Center(child: Text('No expenses recorded for this month.')),
                        )
                      : _buildChart(),
                  const SizedBox(height: 16),
                  ..._buildLegend(),
                ],
              ),
            ),
    );
  }

  Widget _statCard(String label, String value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildChart() {
    final entries = _byCategory.entries.toList();
    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sections: List.generate(entries.length, (i) {
            final entry = entries[i];
            final pct = _total == 0 ? 0 : (entry.value / _total) * 100;
            return PieChartSectionData(
              value: entry.value,
              title: '${pct.toStringAsFixed(0)}%',
              color: _palette[i % _palette.length],
              radius: 80,
              titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            );
          }),
          sectionsSpace: 2,
          centerSpaceRadius: 36,
        ),
      ),
    );
  }

  List<Widget> _buildLegend() {
    final entries = _byCategory.entries.toList();
    return List.generate(entries.length, (i) {
      final entry = entries[i];
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(width: 12, height: 12, color: _palette[i % _palette.length]),
            const SizedBox(width: 8),
            Expanded(child: Text(entry.key)),
            Text(Formatters.currency(entry.value), style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
    });
  }
}
