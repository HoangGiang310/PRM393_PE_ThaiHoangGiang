import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/constants.dart';
import '../core/supabase_client.dart';
import '../models/budget_model.dart';

/// Handles create/update ("upsert") of the single monthly budget row
/// per user/month/year, plus fetching it back.
class BudgetService {
  final SupabaseClient _client = SupabaseService.client;

  Future<BudgetModel?> fetchBudget(
    String userId, {
    required int month,
    required int year,
  }) async {
    final data = await _client
        .from(AppConstants.budgetsTable)
        .select()
        .eq('user_id', userId)
        .eq('month', month)
        .eq('year', year)
        .maybeSingle();

    if (data == null) return null;
    return BudgetModel.fromMap(data);
  }

  /// Creates the budget if none exists for that month/year, otherwise
  /// updates the existing amount. Relies on a unique constraint on
  /// (user_id, month, year) in the database.
  Future<BudgetModel> upsertBudget({
    required String userId,
    required int month,
    required int year,
    required double amount,
  }) async {
    final upserted = await _client
        .from(AppConstants.budgetsTable)
        .upsert(
          {
            'user_id': userId,
            'month': month,
            'year': year,
            'amount': amount,
          },
          onConflict: 'user_id,month,year',
        )
        .select()
        .single();

    return BudgetModel.fromMap(upserted);
  }
}
