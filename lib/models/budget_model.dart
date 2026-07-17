class BudgetModel {
  final String id;
  final String userId;
  final int month; // 1-12
  final int year;
  final double amount;
  final DateTime createdAt;

  BudgetModel({
    required this.id,
    required this.userId,
    required this.month,
    required this.year,
    required this.amount,
    required this.createdAt,
  });

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      month: map['month'] as int,
      year: map['year'] as int,
      amount: (map['amount'] as num).toDouble(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toUpsertMap({required String userId}) {
    return {
      'user_id': userId,
      'month': month,
      'year': year,
      'amount': amount,
    };
  }
}
