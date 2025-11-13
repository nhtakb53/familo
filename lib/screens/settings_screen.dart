import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/monthly_page_service.dart';
import '../models/fixed_expense.dart';
import 'package:intl/intl.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _husbandIncomeController = TextEditingController();
  final _wifeIncomeController = TextEditingController();
  final _expenseNameController = TextEditingController();
  final _expenseAmountController = TextEditingController();
  final _currencyFormat = NumberFormat('#,###');

  @override
  void initState() {
    super.initState();
    final service = Provider.of<MonthlyPageService>(context, listen: false);
    _husbandIncomeController.text =
        _currencyFormat.format(service.settings.defaultHusbandIncome);
    _wifeIncomeController.text =
        _currencyFormat.format(service.settings.defaultWifeIncome);
  }

  @override
  void dispose() {
    _husbandIncomeController.dispose();
    _wifeIncomeController.dispose();
    _expenseNameController.dispose();
    _expenseAmountController.dispose();
    super.dispose();
  }

  Future<void> _saveDefaultIncomes(MonthlyPageService service) async {
    final husbandText = _husbandIncomeController.text.replaceAll(',', '');
    final husbandIncome = double.tryParse(husbandText) ?? 0;

    final wifeText = _wifeIncomeController.text.replaceAll(',', '');
    final wifeIncome = double.tryParse(wifeText) ?? 0;

    await service.updateDefaultHusbandIncome(husbandIncome);
    await service.updateDefaultWifeIncome(wifeIncome);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('기본 수입이 저장되었습니다')),
      );
    }
  }

  Future<void> _addFixedExpense(MonthlyPageService service) async {
    if (_expenseNameController.text.trim().isEmpty) return;
    final amountText = _expenseAmountController.text.replaceAll(',', '');
    final amount = double.tryParse(amountText) ?? 0;
    if (amount <= 0) return;

    final expenses = List<FixedExpense>.from(service.settings.defaultFixedExpenses);
    final newExpense = FixedExpense(
      name: _expenseNameController.text.trim(),
      amount: amount,
    );

    expenses.add(newExpense);
    await service.updateDefaultFixedExpenses(expenses);
    _expenseNameController.clear();
    _expenseAmountController.clear();
  }

  Future<void> _removeFixedExpense(
      MonthlyPageService service, FixedExpense expense) async {
    final expenses = List<FixedExpense>.from(service.settings.defaultFixedExpenses);
    expenses.removeWhere((e) => e.name == expense.name && e.amount == expense.amount);
    await service.updateDefaultFixedExpenses(expenses);
  }

  Future<void> _editFixedExpense(
      MonthlyPageService service, FixedExpense oldExpense) async {
    final nameController = TextEditingController(text: oldExpense.name);
    final amountController = TextEditingController(
      text: _currencyFormat.format(oldExpense.amount),
    );

    final result = await showDialog<FixedExpense>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('고정 지출 수정'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: '항목 이름',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: amountController,
                decoration: const InputDecoration(
                  labelText: '금액',
                  suffixText: '원',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    if (newValue.text.isEmpty) return newValue;
                    final number = int.tryParse(newValue.text);
                    if (number == null) return oldValue;
                    final formatted = _currencyFormat.format(number);
                    return TextEditingValue(
                      text: formatted,
                      selection: TextSelection.collapsed(offset: formatted.length),
                    );
                  }),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) return;
                final amountText = amountController.text.replaceAll(',', '');
                final amount = double.tryParse(amountText) ?? 0;
                if (amount <= 0) return;

                Navigator.pop(
                  context,
                  FixedExpense(
                    name: nameController.text.trim(),
                    amount: amount,
                  ),
                );
              },
              child: const Text('저장'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      final expenses = List<FixedExpense>.from(service.settings.defaultFixedExpenses);
      final index = expenses.indexWhere(
        (e) => e.name == oldExpense.name && e.amount == oldExpense.amount,
      );
      if (index != -1) {
        expenses[index] = result;
        await service.updateDefaultFixedExpenses(expenses);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('기본값 설정'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<MonthlyPageService>(
        builder: (context, service, child) {
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              // Default Income Section
              Card(
                elevation: 1,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.shade50,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.deepPurple.shade200, width: 1),
                            ),
                            child: const Icon(
                              Icons.attach_money,
                              color: Colors.deepPurple,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            '기본 월 수입',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _husbandIncomeController,
                        decoration: InputDecoration(
                          labelText: '남편 수입',
                          suffixText: '원',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.blue.shade50,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            if (newValue.text.isEmpty) {
                              return newValue;
                            }
                            final number = int.tryParse(newValue.text);
                            if (number == null) {
                              return oldValue;
                            }
                            final formatted = _currencyFormat.format(number);
                            return TextEditingValue(
                              text: formatted,
                              selection: TextSelection.collapsed(
                                  offset: formatted.length),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _wifeIncomeController,
                        decoration: InputDecoration(
                          labelText: '아내 수입',
                          suffixText: '원',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.pink.shade50,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          TextInputFormatter.withFunction((oldValue, newValue) {
                            if (newValue.text.isEmpty) {
                              return newValue;
                            }
                            final number = int.tryParse(newValue.text);
                            if (number == null) {
                              return oldValue;
                            }
                            final formatted = _currencyFormat.format(number);
                            return TextEditingValue(
                              text: formatted,
                              selection: TextSelection.collapsed(
                                  offset: formatted.length),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _saveDefaultIncomes(service),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            '저장',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Default Expense Categories Section
              Card(
                elevation: 1,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.orange.shade200, width: 1),
                            ),
                            child: const Icon(
                              Icons.category,
                              color: Colors.orange,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            '고정 지출 항목',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _expenseNameController,
                        decoration: InputDecoration(
                          labelText: '항목 이름',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _expenseAmountController,
                              decoration: InputDecoration(
                                labelText: '금액',
                                suffixText: '원',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                TextInputFormatter.withFunction((oldValue, newValue) {
                                  if (newValue.text.isEmpty) return newValue;
                                  final number = int.tryParse(newValue.text);
                                  if (number == null) return oldValue;
                                  final formatted = _currencyFormat.format(number);
                                  return TextEditingValue(
                                    text: formatted,
                                    selection: TextSelection.collapsed(
                                        offset: formatted.length),
                                  );
                                }),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _addFixedExpense(service),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              backgroundColor: Colors.orange,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Text(
                              '추가',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (service.settings.defaultFixedExpenses.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200, width: 1),
                          ),
                          child: const Center(
                            child: Text(
                              '등록된 고정 지출 항목이 없습니다',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        )
                      else
                        Column(
                          children: service.settings.defaultFixedExpenses
                              .map((expense) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 6),
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.orange.shade300,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          expense.name,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${_currencyFormat.format(expense.amount)}원',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.orange.shade700,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit, size: 18),
                                    onPressed: () => _editFixedExpense(service, expense),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: Icon(
                                      Icons.close,
                                      size: 18,
                                      color: Colors.orange.shade700,
                                    ),
                                    onPressed: () => _removeFixedExpense(service, expense),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
