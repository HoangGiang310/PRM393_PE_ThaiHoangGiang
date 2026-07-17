import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/constants.dart';
import '../core/supabase_client.dart';
import '../models/expense_model.dart';

/// CRUD operations for expenses, plus helper queries used by the
/// Reports and Budget screens (totals for a given month/year).
class ExpenseService {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<ExpenseModel>> fetchExpenses(
    String userId, {
    int? month,
    int? year,
    String? categoryId,
  }) async {
    var query = _client
        .from(AppConstants.expensesTable)
        .select('*, categories(name)')
        .eq('user_id', userId);

    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }

    if (month != null && year != null) {
      final start = DateTime(year, month, 1);
      final end = DateTime(year, month + 1, 1);
      query = query
          .gte('date', start.toIso8601String().split('T').first)
          .lt('date', end.toIso8601String().split('T').first);
    }

    final data = await query.order('date', ascending: false);

    return (data as List)
        .map((row) => ExpenseModel.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<ExpenseModel> createExpense(ExpenseModel expense) async {
    final inserted = await _client
        .from(AppConstants.expensesTable)
        .insert(expense.toInsertMap(userId: expense.userId))
        .select('*, categories(name)')
        .single();

    return ExpenseModel.fromMap(inserted);
  }

  Future<ExpenseModel> updateExpense(ExpenseModel expense) async {
    final updated = await _client
        .from(AppConstants.expensesTable)
        .update(expense.toUpdateMap())
        .eq('id', expense.id)
        .eq('user_id', expense.userId)
        .select('*, categories(name)')
        .single();

    return ExpenseModel.fromMap(updated);
  }

  Future<void> deleteExpense({
    required String expenseId,
    required String userId,
  }) async {
    await _client
        .from(AppConstants.expensesTable)
        .delete()
        .eq('id', expenseId)
        .eq('user_id', userId);
  }

  /// Total spending for a given user within an optional month/year window.
  /// Pass both [month] and [year] to scope to that month, or omit both
  /// for an all-time total.
  Future<double> totalSpending(
    String userId, {
    int? month,
    int? year,
  }) async {
    final expenses = await fetchExpenses(userId, month: month, year: year);
    return expenses.fold<double>(0, (sum, e) => sum + e.amount);
  }

  /// Spending grouped by category name for the given month/year.
  Future<Map<String, double>> spendingByCategory(
    String userId, {
    required int month,
    required int year,
  }) async {
    final expenses = await fetchExpenses(userId, month: month, year: year);
    final Map<String, double> result = {};
    for (final e in expenses) {
      final key = e.categoryName ?? 'Uncategorized';
      result[key] = (result[key] ?? 0) + e.amount;
    }
    return result;
  }
}
