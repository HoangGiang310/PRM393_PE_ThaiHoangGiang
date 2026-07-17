class ExpenseModel {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final DateTime date;
  final String categoryId;
  final String? categoryName; // populated via join for display
  final String? note;
  final String? receiptUrl;
  final DateTime createdAt;

  ExpenseModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.date,
    required this.categoryId,
    this.categoryName,
    this.note,
    this.receiptUrl,
    required this.createdAt,
  });

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    // When the query joins categories(name), Supabase nests it as a map.
    String? joinedCategoryName;
    final joined = map['categories'];
    if (joined is Map<String, dynamic>) {
      joinedCategoryName = joined['name'] as String?;
    }

    return ExpenseModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      categoryId: map['category_id'] as String,
      categoryName: joinedCategoryName,
      note: map['note'] as String?,
      receiptUrl: map['receipt_url'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toInsertMap({required String userId}) {
    return {
      'user_id': userId,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String().split('T').first,
      'category_id': categoryId,
      'note': note,
      'receipt_url': receiptUrl,
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'title': title,
      'amount': amount,
      'date': date.toIso8601String().split('T').first,
      'category_id': categoryId,
      'note': note,
      'receipt_url': receiptUrl,
    };
  }
}
