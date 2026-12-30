import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/cash.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import 'expense_form_screen.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final _view = GlobalKey<AsyncViewState<List<Expense>>>();

  Future<void> _open([Expense? expense]) async {
    if (await context.push(ExpenseFormScreen(expense: expense))) await _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Xarajatlar')),
    floatingActionButton: FloatingActionButton(onPressed: _open, child: const Icon(Icons.add)),
    body: AsyncView<List<Expense>>(
      key: _view,
      load: CashApi(context.api).expenses,
      builder: (context, expenses) {
        if (expenses.isEmpty) return const EmptyState(icon: Icons.payments_outlined, text: "Xarajat yo'q");
        final user = context.user;
        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: expenses.length + 1,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            if (index == expenses.length) return PageLimitNote(shown: expenses.length);
            final expense = expenses[index];
            // xarajatni faqat boshliq yoki uni kiritgan odam o'zgartira oladi (server qoidasi)
            final editable = user.isBoss || expense.createdById == user.id;
            return ListTile(
              title: Text(expense.categoryName),
              subtitle: Text(
                [
                  formatDate(expense.date),
                  expense.account.label,
                  if (expense.note.isNotEmpty) expense.note,
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: MoneyText(expense.amount),
              onTap: editable ? () => _open(expense) : null,
            );
          },
        );
      },
    ),
  );
}
