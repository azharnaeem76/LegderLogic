class Budget {
  final int? id;
  final String category;
  final double limit;
  final int month; // 1-12
  final int year;

  Budget({
    this.id,
    required this.category,
    required this.limit,
    required this.month,
    required this.year,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'budgetLimit': limit,
      'month': month,
      'year': year,
    };
  }

  factory Budget.fromMap(Map<String, dynamic> map) {
    return Budget(
      id: map['id'] as int?,
      category: map['category'] as String,
      limit: (map['budgetLimit'] as num).toDouble(),
      month: map['month'] as int,
      year: map['year'] as int,
    );
  }
}
