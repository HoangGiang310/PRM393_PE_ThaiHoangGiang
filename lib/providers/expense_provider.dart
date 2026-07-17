import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/expense_model.dart';
import '../services/expense_service.dart';
import '../services/storage_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseService _service = ExpenseService();
  final StorageService _storageService = StorageService();

  List<ExpenseModel> expenses = [];
  bool isLoading = false;
  String? errorMessage;

  // Currently viewed month/year filter (defaults to current month).
  int filterMonth = DateTime.now().month;
  int filterYear = DateTime.now().year;

  double get totalForFilter =>
      expenses.fold<double>(0, (sum, e) => sum + e.amount);

  Future<void> loadExpenses(String userId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      expenses = await _service.fetchExpenses(
        userId,
        month: filterMonth,
        year: filterYear,
      );
    } catch (e) {
      errorMessage = 'Failed to load expenses: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setFilterMonthYear(int month, int year, String userId) {
    filterMonth = month;
    filterYear = year;
    loadExpenses(userId);
  }

  /// Creates an expense. If [receiptFile] is provided it is uploaded to
  /// Supabase Storage first and the resulting public URL is stored on
  /// the expense row.
  Future<bool> addExpense({
    required ExpenseModel expense,
    File? receiptFile,
  }) async {
    try {
      String? receiptUrl = expense.receiptUrl;
      if (receiptFile != null) {
        receiptUrl = await _storageService.uploadReceipt(
          userId: expense.userId,
          file: receiptFile,
        );
      }

      final toCreate = ExpenseModel(
        id: expense.id,
        userId: expense.userId,
        title: expense.title,
        amount: expense.amount,
        date: expense.date,
        categoryId: expense.categoryId,
        note: expense.note,
        receiptUrl: receiptUrl,
        createdAt: expense.createdAt,
      );

      final created = await _service.createExpense(toCreate);

      if (created.date.month == filterMonth && created.date.year == filterYear) {
        expenses = [created, ...expenses];
        notifyListeners();
      }
      return true;
    } catch (e) {
      errorMessage = 'Failed to add expense: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> editExpense({
    required ExpenseModel expense,
    File? receiptFile,
  }) async {
    try {
      String? receiptUrl = expense.receiptUrl;
      if (receiptFile != null) {
        receiptUrl = await _storageService.uploadReceipt(
          userId: expense.userId,
          file: receiptFile,
        );
      }

      final toUpdate = ExpenseModel(
        id: expense.id,
        userId: expense.userId,
        title: expense.title,
        amount: expense.amount,
        date: expense.date,
        categoryId: expense.categoryId,
        note: expense.note,
        receiptUrl: receiptUrl,
        createdAt: expense.createdAt,
      );

      final updated = await _service.updateExpense(toUpdate);
      expenses = expenses.map((e) => e.id == updated.id ? updated : e).toList();
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = 'Failed to update expense: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeExpense({
    required String expenseId,
    required String userId,
  }) async {
    try {
      await _service.deleteExpense(expenseId: expenseId, userId: userId);
      expenses = expenses.where((e) => e.id != expenseId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = 'Failed to delete expense: $e';
      notifyListeners();
      return false;
    }
  }
}
