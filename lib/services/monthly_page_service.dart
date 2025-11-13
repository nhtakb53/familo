import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/monthly_page.dart';
import '../models/shared_expense.dart';
import '../models/default_settings.dart';

class MonthlyPageService extends ChangeNotifier {
  List<MonthlyPage> _monthlyPages = [];
  DefaultSettings _settings = DefaultSettings();
  final _uuid = const Uuid();

  List<MonthlyPage> get monthlyPages => List.unmodifiable(_monthlyPages);
  DefaultSettings get settings => _settings;

  MonthlyPageService() {
    _initialize();
  }

  Future<void> _initialize() async {
    await loadSettings();
    await loadMonthlyPages();
    await _ensureCurrentMonthExists();
  }

  // Settings Management
  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = prefs.getString('default_settings');
    if (settingsJson != null) {
      _settings = DefaultSettings.fromJson(json.decode(settingsJson));
      notifyListeners();
    }
  }

  Future<void> saveSettings(DefaultSettings settings) async {
    _settings = settings;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('default_settings', json.encode(settings.toJson()));
    notifyListeners();
  }

  Future<void> updateDefaultIncome(double income) async {
    _settings.defaultIncome = income;
    await saveSettings(_settings);
  }

  Future<void> updateDefaultExpenseCategories(List<String> categories) async {
    _settings.defaultExpenseCategories.clear();
    _settings.defaultExpenseCategories.addAll(categories);
    await saveSettings(_settings);
  }

  // Monthly Pages Management
  Future<void> loadMonthlyPages() async {
    final prefs = await SharedPreferences.getInstance();
    final pagesJson = prefs.getString('monthly_pages');
    if (pagesJson != null) {
      final List<dynamic> decoded = json.decode(pagesJson);
      _monthlyPages = decoded.map((e) => MonthlyPage.fromJson(e)).toList();
      _sortMonthlyPages();
      notifyListeners();
    }
  }

  Future<void> _saveMonthlyPages() async {
    final prefs = await SharedPreferences.getInstance();
    final pagesJson =
        json.encode(_monthlyPages.map((e) => e.toJson()).toList());
    await prefs.setString('monthly_pages', pagesJson);
  }

  void _sortMonthlyPages() {
    _monthlyPages.sort((a, b) {
      if (a.year != b.year) return b.year.compareTo(a.year);
      return b.month.compareTo(a.month);
    });
  }

  Future<void> _ensureCurrentMonthExists() async {
    final now = DateTime.now();
    final exists = _monthlyPages.any(
      (page) => page.year == now.year && page.month == now.month,
    );

    if (!exists) {
      await createMonthlyPage(now.year, now.month);
    }
  }

  Future<MonthlyPage> createMonthlyPage(int year, int month) async {
    final existing = _monthlyPages.firstWhere(
      (page) => page.year == year && page.month == month,
      orElse: () => MonthlyPage(
        id: '',
        year: 0,
        month: 0,
        income: 0,
      ),
    );

    if (existing.id.isNotEmpty) {
      return existing;
    }

    final newPage = MonthlyPage(
      id: _uuid.v4(),
      year: year,
      month: month,
      income: _settings.defaultIncome,
    );

    _monthlyPages.add(newPage);
    _sortMonthlyPages();
    await _saveMonthlyPages();
    notifyListeners();

    return newPage;
  }

  Future<void> updateMonthlyIncome(String pageId, double income) async {
    final index = _monthlyPages.indexWhere((page) => page.id == pageId);
    if (index != -1) {
      _monthlyPages[index].income = income;
      await _saveMonthlyPages();
      notifyListeners();
    }
  }

  Future<void> deleteMonthlyPage(String pageId) async {
    _monthlyPages.removeWhere((page) => page.id == pageId);
    await _saveMonthlyPages();
    notifyListeners();
  }

  // Expense Management
  Future<void> addExpense(String pageId, SharedExpense expense) async {
    final index = _monthlyPages.indexWhere((page) => page.id == pageId);
    if (index != -1) {
      _monthlyPages[index].expenses.add(expense);
      await _saveMonthlyPages();
      notifyListeners();
    }
  }

  Future<void> updateExpense(
      String pageId, String expenseId, SharedExpense updatedExpense) async {
    final pageIndex = _monthlyPages.indexWhere((page) => page.id == pageId);
    if (pageIndex != -1) {
      final expenseIndex = _monthlyPages[pageIndex]
          .expenses
          .indexWhere((e) => e.id == expenseId);
      if (expenseIndex != -1) {
        _monthlyPages[pageIndex].expenses[expenseIndex] = updatedExpense;
        await _saveMonthlyPages();
        notifyListeners();
      }
    }
  }

  Future<void> deleteExpense(String pageId, String expenseId) async {
    final pageIndex = _monthlyPages.indexWhere((page) => page.id == pageId);
    if (pageIndex != -1) {
      _monthlyPages[pageIndex].expenses.removeWhere((e) => e.id == expenseId);
      await _saveMonthlyPages();
      notifyListeners();
    }
  }

  MonthlyPage? getMonthlyPage(String pageId) {
    try {
      return _monthlyPages.firstWhere((page) => page.id == pageId);
    } catch (e) {
      return null;
    }
  }

  MonthlyPage? getCurrentMonthPage() {
    final now = DateTime.now();
    try {
      return _monthlyPages.firstWhere(
        (page) => page.year == now.year && page.month == now.month,
      );
    } catch (e) {
      return null;
    }
  }
}
