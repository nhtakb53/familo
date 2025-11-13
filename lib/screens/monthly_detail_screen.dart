import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../services/monthly_page_service.dart';
import '../models/monthly_page.dart';
import '../models/shared_expense.dart';

class MonthlyDetailScreen extends StatefulWidget {
  final MonthlyPage page;

  const MonthlyDetailScreen({super.key, required this.page});

  @override
  State<MonthlyDetailScreen> createState() => _MonthlyDetailScreenState();
}

class _MonthlyDetailScreenState extends State<MonthlyDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('${widget.page.year}년 ${widget.page.month}월'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Consumer<MonthlyPageService>(
        builder: (context, service, child) {
          final page = service.getMonthlyPage(widget.page.id);
          if (page == null) {
            return const Center(child: Text('페이지를 찾을 수 없습니다'));
          }

          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _buildIncomeCard(context, service, page),
              const SizedBox(height: 10),
              _buildStatisticsCard(page),
              const SizedBox(height: 10),
              _buildExpensesSection(context, service, page),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddExpenseDialog(context, widget.page.id),
        icon: const Icon(Icons.add),
        label: const Text('지출 추가'),
      ),
    );
  }

  Widget _buildIncomeCard(
      BuildContext context, MonthlyPageService service, MonthlyPage page) {
    final currencyFormat = NumberFormat('#,###');

    return Card(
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.blue.shade200, width: 1),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet,
                        color: Colors.blue,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      '월 수입',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '남편',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 16),
                              onPressed: () => _showEditHusbandIncomeDialog(context, service, page),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${currencyFormat.format(page.husbandIncome)}원',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.pink.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.pink.shade200, width: 1),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              '아내',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.pink,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, size: 16),
                              onPressed: () => _showEditWifeIncomeDialog(context, service, page),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${currencyFormat.format(page.wifeIncome)}원',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.pink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCard(MonthlyPage page) {
    final currencyFormat = NumberFormat('#,###');

    return Card(
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Colors.deepPurple.withOpacity(0.06),
              Colors.deepPurple.withOpacity(0.02),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            _buildStatRow('총 지출', page.totalExpenses, Colors.orange,
                currencyFormat),
            const Divider(height: 20),
            _buildStatRow(
                '남편 지출', page.husbandExpenses, Colors.blue, currencyFormat),
            const SizedBox(height: 8),
            _buildStatRow(
                '아내 지출', page.wifeExpenses, Colors.pink, currencyFormat),
            const Divider(height: 20),
            _buildStatRow(
              '잔액',
              page.remaining,
              page.remaining >= 0 ? Colors.green : Colors.red,
              currencyFormat,
              isBold: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(
    String label,
    double amount,
    Color color,
    NumberFormat format, {
    bool isBold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 13 : 12,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: Colors.grey[700],
          ),
        ),
        Text(
          '${format.format(amount)}원',
          style: TextStyle(
            fontSize: isBold ? 15 : 13,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildExpensesSection(
      BuildContext context, MonthlyPageService service, MonthlyPage page) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '지출 내역',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${page.expenses.length}건',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (page.expenses.isEmpty)
          Card(
            elevation: 1,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade200, width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 36,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '등록된 지출이 없습니다',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...page.expenses.map((expense) {
            return _ExpenseCard(
              expense: expense,
              onDelete: () => _deleteExpense(context, service, page.id, expense),
              onEdit: () =>
                  _showEditExpenseDialog(context, page.id, expense),
            );
          }).toList(),
      ],
    );
  }

  Future<void> _showEditHusbandIncomeDialog(
      BuildContext context, MonthlyPageService service, MonthlyPage page) async {
    final controller = TextEditingController(
      text: NumberFormat('#,###').format(page.husbandIncome),
    );

    final result = await showDialog<double>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('남편 수입 수정'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: '금액',
              suffixText: '원',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              TextInputFormatter.withFunction((oldValue, newValue) {
                if (newValue.text.isEmpty) return newValue;
                final number = int.tryParse(newValue.text);
                if (number == null) return oldValue;
                final formatted = NumberFormat('#,###').format(number);
                return TextEditingValue(
                  text: formatted,
                  selection: TextSelection.collapsed(offset: formatted.length),
                );
              }),
            ],
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                final text = controller.text.replaceAll(',', '');
                final income = double.tryParse(text) ?? 0;
                Navigator.pop(context, income);
              },
              child: const Text('저장'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      await service.updateMonthlyHusbandIncome(page.id, result);
    }
  }

  Future<void> _showEditWifeIncomeDialog(
      BuildContext context, MonthlyPageService service, MonthlyPage page) async {
    final controller = TextEditingController(
      text: NumberFormat('#,###').format(page.wifeIncome),
    );

    final result = await showDialog<double>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('아내 수입 수정'),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: '금액',
              suffixText: '원',
            ),
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              TextInputFormatter.withFunction((oldValue, newValue) {
                if (newValue.text.isEmpty) return newValue;
                final number = int.tryParse(newValue.text);
                if (number == null) return oldValue;
                final formatted = NumberFormat('#,###').format(number);
                return TextEditingValue(
                  text: formatted,
                  selection: TextSelection.collapsed(offset: formatted.length),
                );
              }),
            ],
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                final text = controller.text.replaceAll(',', '');
                final income = double.tryParse(text) ?? 0;
                Navigator.pop(context, income);
              },
              child: const Text('저장'),
            ),
          ],
        );
      },
    );

    if (result != null) {
      await service.updateMonthlyWifeIncome(page.id, result);
    }
  }

  Future<void> _showAddExpenseDialog(BuildContext context, String pageId) async {
    final service = Provider.of<MonthlyPageService>(context, listen: false);
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final memoController = TextEditingController();
    String selectedPaidBy = '남편';
    final currencyFormat = NumberFormat('#,###');

    final result = await showDialog<SharedExpense>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('지출 추가'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: '항목명',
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
                          final formatted = currencyFormat.format(number);
                          return TextEditingValue(
                            text: formatted,
                            selection: TextSelection.collapsed(
                                offset: formatted.length),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedPaidBy,
                      decoration: const InputDecoration(
                        labelText: '지불자',
                        border: OutlineInputBorder(),
                      ),
                      items: ['남편', '아내'].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            selectedPaidBy = newValue;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: memoController,
                      decoration: const InputDecoration(
                        labelText: '메모 (선택)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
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

                    final expense = SharedExpense(
                      id: const Uuid().v4(),
                      name: nameController.text.trim(),
                      amount: amount,
                      paidBy: selectedPaidBy,
                      date: DateTime.now(),
                      memo: memoController.text.trim().isEmpty
                          ? null
                          : memoController.text.trim(),
                    );
                    Navigator.pop(context, expense);
                  },
                  child: const Text('추가'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null && context.mounted) {
      await service.addExpense(pageId, result);
    }
  }

  Future<void> _showEditExpenseDialog(
      BuildContext context, String pageId, SharedExpense expense) async {
    final service = Provider.of<MonthlyPageService>(context, listen: false);
    final nameController = TextEditingController(text: expense.name);
    final amountController = TextEditingController(
      text: NumberFormat('#,###').format(expense.amount),
    );
    final memoController = TextEditingController(text: expense.memo ?? '');
    String selectedPaidBy = expense.paidBy;
    final currencyFormat = NumberFormat('#,###');

    final result = await showDialog<SharedExpense>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('지출 수정'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: '항목명',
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
                          final formatted = currencyFormat.format(number);
                          return TextEditingValue(
                            text: formatted,
                            selection: TextSelection.collapsed(
                                offset: formatted.length),
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedPaidBy,
                      decoration: const InputDecoration(
                        labelText: '지불자',
                        border: OutlineInputBorder(),
                      ),
                      items: ['남편', '아내'].map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setState(() {
                            selectedPaidBy = newValue;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: memoController,
                      decoration: const InputDecoration(
                        labelText: '메모 (선택)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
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

                    final updatedExpense = expense.copyWith(
                      name: nameController.text.trim(),
                      amount: amount,
                      paidBy: selectedPaidBy,
                      memo: memoController.text.trim().isEmpty
                          ? null
                          : memoController.text.trim(),
                    );
                    Navigator.pop(context, updatedExpense);
                  },
                  child: const Text('저장'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null && context.mounted) {
      await service.updateExpense(pageId, expense.id, result);
    }
  }

  Future<void> _deleteExpense(BuildContext context, MonthlyPageService service,
      String pageId, SharedExpense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('지출 삭제'),
          content: Text('${expense.name}을(를) 삭제하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('삭제'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await service.deleteExpense(pageId, expense.id);
    }
  }
}

class _ExpenseCard extends StatelessWidget {
  final SharedExpense expense;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const _ExpenseCard({
    required this.expense,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat('#,###');

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: CircleAvatar(
          backgroundColor: expense.paidBy == '남편'
              ? Colors.blue.shade50
              : Colors.pink.shade50,
          radius: 18,
          child: Icon(
            Icons.receipt,
            color: expense.paidBy == '남편' ? Colors.blue : Colors.pink,
            size: 18,
          ),
        ),
        title: Text(
          expense.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 3),
            Text(
              expense.paidBy,
              style: TextStyle(
                fontSize: 12,
                color: expense.paidBy == '남편' ? Colors.blue : Colors.pink,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (expense.memo != null && expense.memo!.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                expense.memo!,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${currencyFormat.format(expense.amount)}원',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 4),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert, size: 20),
              padding: EdgeInsets.zero,
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 18),
                      SizedBox(width: 8),
                      Text('수정', style: TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 18, color: Colors.red),
                      SizedBox(width: 8),
                      Text('삭제', style: TextStyle(color: Colors.red, fontSize: 13)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  onEdit();
                } else if (value == 'delete') {
                  onDelete();
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
