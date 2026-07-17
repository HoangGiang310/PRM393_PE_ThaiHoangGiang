/// Centralized constants for table names, storage bucket names,
/// and shared UI values used across the app.
class AppConstants {
  AppConstants._();

  // Supabase table names
  static const String categoriesTable = 'categories';
  static const String expensesTable = 'expenses';
  static const String budgetsTable = 'budgets';

  // Supabase storage bucket
  static const String receiptsBucket = 'receipts';

  // Default category icons/colors the user can pick from
  static const List<String> defaultCategoryIcons = [
    'restaurant',
    'shopping_bag',
    'directions_car',
    'home',
    'local_hospital',
    'school',
    'flight',
    'movie',
    'sports_soccer',
    'category',
  ];
}
