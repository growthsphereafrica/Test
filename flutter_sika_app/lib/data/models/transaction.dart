class TransactionModel {
  final String id;
  final double amount;
  final String type; // 'income' or 'expense'
  final String? category;
  final String? description;
  final String? rawText;
  final String? source; // 'voice', 'keypad', 'typed', 'manual'
  final String userId;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    this.category,
    this.description,
    this.rawText,
    this.source,
    required this.userId,
    required this.createdAt,
  });

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: json['type'] as String? ?? 'expense',
      category: json['category'] as String?,
      description: json['description'] as String?,
      rawText: json['raw_text'] as String?,
      source: json['source'] as String?,
      userId: json['user_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'type': type,
      'category': category,
      'description': description,
      'raw_text': rawText,
      'source': source,
      'user_id': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
