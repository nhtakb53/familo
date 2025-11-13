import 'fixed_expense.dart';

class DefaultSettings {
  double defaultHusbandIncome;
  double defaultWifeIncome;
  final List<FixedExpense> defaultFixedExpenses;

  DefaultSettings({
    this.defaultHusbandIncome = 0.0,
    this.defaultWifeIncome = 0.0,
    List<FixedExpense>? defaultFixedExpenses,
  }) : defaultFixedExpenses = defaultFixedExpenses ?? [];

  Map<String, dynamic> toJson() {
    return {
      'defaultHusbandIncome': defaultHusbandIncome,
      'defaultWifeIncome': defaultWifeIncome,
      'defaultFixedExpenses': defaultFixedExpenses.map((e) => e.toJson()).toList(),
    };
  }

  factory DefaultSettings.fromJson(Map<String, dynamic> json) {
    return DefaultSettings(
      defaultHusbandIncome: json['defaultHusbandIncome'] ?? json['defaultIncome'] ?? 0.0, // 하위 호환성
      defaultWifeIncome: json['defaultWifeIncome'] ?? 0.0,
      defaultFixedExpenses: (json['defaultFixedExpenses'] as List?)
          ?.map((e) => FixedExpense.fromJson(e))
          .toList(),
    );
  }
}
