class FixedExpense {
  final String name;
  final double amount;

  FixedExpense({
    required this.name,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'amount': amount,
    };
  }

  factory FixedExpense.fromJson(Map<String, dynamic> json) {
    return FixedExpense(
      name: json['name'],
      amount: json['amount'],
    );
  }

  FixedExpense copyWith({
    String? name,
    double? amount,
  }) {
    return FixedExpense(
      name: name ?? this.name,
      amount: amount ?? this.amount,
    );
  }
}
