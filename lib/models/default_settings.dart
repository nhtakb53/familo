class DefaultSettings {
  double defaultIncome;
  final List<String> defaultExpenseCategories;

  DefaultSettings({
    this.defaultIncome = 0.0,
    List<String>? defaultExpenseCategories,
  }) : defaultExpenseCategories = defaultExpenseCategories ?? [];

  Map<String, dynamic> toJson() {
    return {
      'defaultIncome': defaultIncome,
      'defaultExpenseCategories': defaultExpenseCategories,
    };
  }

  factory DefaultSettings.fromJson(Map<String, dynamic> json) {
    return DefaultSettings(
      defaultIncome: json['defaultIncome'] ?? 0.0,
      defaultExpenseCategories: (json['defaultExpenseCategories'] as List?)
          ?.map((e) => e.toString())
          .toList(),
    );
  }
}
