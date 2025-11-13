import 'shared_expense.dart';

class MonthlyPage {
  final String id;
  final int year;
  final int month;
  double income;
  final List<SharedExpense> expenses;

  MonthlyPage({
    required this.id,
    required this.year,
    required this.month,
    required this.income,
    List<SharedExpense>? expenses,
  }) : expenses = expenses ?? [];

  double get totalExpenses =>
      expenses.fold(0, (sum, expense) => sum + expense.amount);

  double get husbandExpenses => expenses
      .where((e) => e.paidBy == '남편')
      .fold(0, (sum, expense) => sum + expense.amount);

  double get wifeExpenses => expenses
      .where((e) => e.paidBy == '아내')
      .fold(0, (sum, expense) => sum + expense.amount);

  double get remaining => income - totalExpenses;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'year': year,
      'month': month,
      'income': income,
      'expenses': expenses.map((e) => e.toJson()).toList(),
    };
  }

  factory MonthlyPage.fromJson(Map<String, dynamic> json) {
    return MonthlyPage(
      id: json['id'],
      year: json['year'],
      month: json['month'],
      income: json['income'],
      expenses: (json['expenses'] as List?)
          ?.map((e) => SharedExpense.fromJson(e))
          .toList(),
    );
  }

  MonthlyPage copyWith({
    String? id,
    int? year,
    int? month,
    double? income,
    List<SharedExpense>? expenses,
  }) {
    return MonthlyPage(
      id: id ?? this.id,
      year: year ?? this.year,
      month: month ?? this.month,
      income: income ?? this.income,
      expenses: expenses ?? this.expenses,
    );
  }
}
