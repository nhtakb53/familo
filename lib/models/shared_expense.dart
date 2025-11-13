class SharedExpense {
  final String id;
  final String name;
  final double amount;
  final DateTime? date;
  final String? memo;
  final String paidBy; // '남편' or '아내'

  SharedExpense({
    required this.id,
    required this.name,
    required this.amount,
    this.date,
    this.memo,
    required this.paidBy,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'date': date?.toIso8601String(),
      'memo': memo,
      'paidBy': paidBy,
    };
  }

  factory SharedExpense.fromJson(Map<String, dynamic> json) {
    return SharedExpense(
      id: json['id'],
      name: json['name'],
      amount: json['amount'],
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      memo: json['memo'],
      paidBy: json['paidBy'],
    );
  }

  SharedExpense copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? date,
    String? memo,
    String? paidBy,
  }) {
    return SharedExpense(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      memo: memo ?? this.memo,
      paidBy: paidBy ?? this.paidBy,
    );
  }
}
