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
            padding: const EdgeInsets.all(16),
            children: [
              _buildIncomeCard(context, service, page),
              const SizedBox(height: 16),
              _buildStatisticsCard(page),
              const SizedBox(height: 16),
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue.shade200, width: 1),
                      ),
                      child: const Icon(
                        Icons.account_balance_wallet,
                        color: Colors.blue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      '월 수입',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showEditIncomeDialog(context, service, page),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${currencyFormat.format(page.income)}원',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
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
        padding: const EdgeInsets.all(20),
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
            fontSize: isBold ? 16 : 15,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: Colors.grey[700],
          ),
        ),
        Text(
          '${format.format(amount)}원',
          style: TextStyle(
            fontSize: isBold ? 18 : 16,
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
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${page.expenses.length}건',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (page.expenses.isEmpty)
          Card(
            elevation: 1,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Colors.grey.shade200, width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '등록된 지출이 없습니다',
                      style: TextStyle(
                        fontSize: 16,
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

  Future<void> _showEditIncomeDialog(
      BuildContext context, MonthlyPageService service, MonthlyPage page) async {
    final controller = TextEditingController(
      text: NumberFormat('#,###').format(page.income),
    );

    final result = await showDialog<double>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('월 수입 수정'),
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
      await service.updateMonthlyIncome(page.id, result);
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: expense.paidBy == '남편'
              ? Colors.blue.shade50
              : Colors.pink.shade50,
          child: Icon(
            Icons.receipt,
            color: expense.paidBy == '남편' ? Colors.blue : Colors.pink,
          ),
        ),
        title: Text(
          expense.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              expense.paidBy,
              style: TextStyle(
                color: expense.paidBy == '남편' ? Colors.blue : Colors.pink,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (expense.memo != null && expense.memo!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                expense.memo!,
                style: TextStyle(
                  fontSize: 12,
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
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 8),
            PopupMenuButton(
              icon: const Icon(Icons.more_vert),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('수정'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Text('삭제', style: TextStyle(color: Colors.red)),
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
