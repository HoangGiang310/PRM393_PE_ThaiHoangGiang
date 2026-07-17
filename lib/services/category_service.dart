import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/constants.dart';
import '../core/supabase_client.dart';
import '../models/category_model.dart';

/// CRUD operations for expense categories. Row Level Security on the
/// `categories` table guarantees a user can only ever read/write rows
/// where user_id = auth.uid(), but we also filter explicitly here so
/// the app behaves predictably even before RLS is applied.
class CategoryService {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<CategoryModel>> fetchCategories(String userId) async {
    final data = await _client
        .from(AppConstants.categoriesTable)
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: true);

    return (data as List)
        .map((row) => CategoryModel.fromMap(row as Map<String, dynamic>))
        .toList();
  }

  Future<CategoryModel> createCategory({
    required String userId,
    required String name,
    required String icon,
  }) async {
    final inserted = await _client
        .from(AppConstants.categoriesTable)
        .insert({
          'user_id': userId,
          'name': name,
          'icon': icon,
        })
        .select()
        .single();

    return CategoryModel.fromMap(inserted);
  }

  Future<CategoryModel> updateCategory(CategoryModel category) async {
    final updated = await _client
        .from(AppConstants.categoriesTable)
        .update(category.toUpdateMap())
        .eq('id', category.id)
        .eq('user_id', category.userId)
        .select()
        .single();

    return CategoryModel.fromMap(updated);
  }

  Future<void> deleteCategory({
    required String categoryId,
    required String userId,
  }) async {
    await _client
        .from(AppConstants.categoriesTable)
        .delete()
        .eq('id', categoryId)
        .eq('user_id', userId);
  }
}
