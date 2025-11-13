import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../services/monthly_page_service.dart';
import 'package:intl/intl.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _incomeController = TextEditingController();
  final _categoryController = TextEditingController();
  final _currencyFormat = NumberFormat('#,###');

  @override
  void initState() {
    super.initState();
    final service = Provider.of<MonthlyPageService>(context, listen: false);
    _incomeController.text =
        _currencyFormat.format(service.settings.defaultIncome);
  }

  @override
  void dispose() {
    _incomeController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _saveDefaultIncome(MonthlyPageService service) async {
    final text = _incomeController.text.replaceAll(',', '');
    final income = double.tryParse(text) ?? 0;
    await service.updateDefaultIncome(income);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('기본 수입이 저장되었습니다')),
      );
    }
  }

  Future<void> _addCategory(MonthlyPageService service) async {
    if (_categoryController.text.trim().isEmpty) return;

    final categories =
        List<String>.from(service.settings.defaultExpenseCategories);
    if (!categories.contains(_categoryController.text.trim())) {
      categories.add(_categoryController.text.trim());
      await service.updateDefaultExpenseCategories(categories);
      _categoryController.clear();
    }
  }

  Future<void> _removeCategory(
      MonthlyPageService service, String category) async {
    final categories =
        List<String>.from(service.settings.defaultExpenseCategories);
    categories.remove(category);
    await service.updateDefaultExpenseCategories(categories);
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
                        controller: _incomeController,
                        decoration: InputDecoration(
                          labelText: '금액',
                          suffixText: '원',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade50,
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
                          onPressed: () => _saveDefaultIncome(service),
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
                            '기본 지출 항목',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _categoryController,
                              decoration: InputDecoration(
                                labelText: '항목 이름',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade50,
                              ),
                              onSubmitted: (_) => _addCategory(service),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () => _addCategory(service),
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
                      if (service.settings.defaultExpenseCategories.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade200, width: 1),
                          ),
                          child: const Center(
                            child: Text(
                              '등록된 기본 지출 항목이 없습니다',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: service.settings.defaultExpenseCategories
                              .map((category) {
                            return Chip(
                              label: Text(
                                category,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                              deleteIcon: const Icon(
                                Icons.close,
                                size: 16,
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              onDeleted: () =>
                                  _removeCategory(service, category),
                              backgroundColor: Colors.orange.shade50,
                              deleteIconColor: Colors.orange.shade700,
                              side: BorderSide(
                                color: Colors.orange.shade300,
                                width: 1,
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
