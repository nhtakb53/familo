import 'shared_expense.dart';

class MonthlyPage {
  final String id;
  final int year;
  final int month;
  double husbandIncome;
  double wifeIncome;
  final List<SharedExpense> expenses;

  MonthlyPage({
    required this.id,
    required this.year,
    required this.month,
    required this.husbandIncome,
    required this.wifeIncome,
    List<SharedExpense>? expenses,
  }) : expenses = expenses ?? [];

  double get totalIncome => husbandIncome + wifeIncome;

  double get totalExpenses =>
      expenses.fold(0, (sum, expense) => sum + expense.amount);

  double get husbandExpenses => expenses
      .where((e) => e.paidBy == '남편')
      .fold(0, (sum, expense) => sum + expense.amount);

  double get wifeExpenses => expenses
      .where((e) => e.paidBy == '아내')
      .fold(0, (sum, expense) => sum + expense.amount);

  double get remaining => totalIncome - totalExpenses;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'year': year,
      'month': month,
      'husbandIncome': husbandIncome,
      'wifeIncome': wifeIncome,
      'expenses': expenses.map((e) => e.toJson()).toList(),
    };
  }

  factory MonthlyPage.fromJson(Map<String, dynamic> json) {
    return MonthlyPage(
      id: json['id'],
      year: json['year'],
      month: json['month'],
      husbandIncome: json['husbandIncome'] ?? json['income'] ?? 0.0, // 하위 호환성
      wifeIncome: json['wifeIncome'] ?? 0.0,
      expenses: (json['expenses'] as List?)
          ?.map((e) => SharedExpense.fromJson(e))
          .toList(),
    );
  }

  MonthlyPage copyWith({
    String? id,
    int? year,
    int? month,
    double? husbandIncome,
    double? wifeIncome,
    List<SharedExpense>? expenses,
  }) {
    return MonthlyPage(
      id: id ?? this.id,
      year: year ?? this.year,
      month: month ?? this.month,
      husbandIncome: husbandIncome ?? this.husbandIncome,
      wifeIncome: wifeIncome ?? this.wifeIncome,
      expenses: expenses ?? this.expenses,
    );
  }
}
