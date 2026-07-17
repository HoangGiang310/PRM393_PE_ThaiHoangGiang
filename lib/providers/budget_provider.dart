import 'package:flutter/foundation.dart';
import '../models/budget_model.dart';
import '../services/budget_service.dart';
import '../services/expense_service.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetService _budgetService = BudgetService();
  final ExpenseService _expenseService = ExpenseService();

  BudgetModel? budget;
  double spentThisMonth = 0;
  bool isLoading = false;
  String? errorMessage;

  int month = DateTime.now().month;
  int year = DateTime.now().year;

  double get remaining => (budget?.amount ?? 0) - spentThisMonth;
  bool get isOverBudget => budget != null && spentThisMonth > budget!.amount;
  double get percentUsed {
    if (budget == null || budget!.amount == 0) return 0;
    final pct = spentThisMonth / budget!.amount;
    return pct.clamp(0, 1).toDouble();
  }

  Future<void> load(String userId, {int? month, int? year}) async {
    this.month = month ?? this.month;
    this.year = year ?? this.year;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      budget = await _budgetService.fetchBudget(
        userId,
        month: this.month,
        year: this.year,
      );
      spentThisMonth = await _expenseService.totalSpending(
        userId,
        month: this.month,
        year: this.year,
      );
    } catch (e) {
      errorMessage = 'Failed to load budget: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveBudget({
    required String userId,
    required double amount,
  }) async {
    try {
      budget = await _budgetService.upsertBudget(
        userId: userId,
        month: month,
        year: year,
        amount: amount,
      );
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = 'Failed to save budget: $e';
      notifyListeners();
      return false;
    }
  }
}
