import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/cash.dart';
import '../../models/catalog.dart';
import '../../models/enums.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Xarajat qo'shish yoki tahrirlash.
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key, this.expense});

  final Expense? expense;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  late final _amount = TextEditingController(text: widget.expense?.amount.round().toString());
  late final _note = TextEditingController(text: widget.expense?.note);
  late DateTime _date = widget.expense?.date ?? today;
  late AccountType _account = widget.expense?.account ?? AccountType.cash;
  late String? _categoryId = widget.expense?.categoryId;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<bool> _save() => runAction(
        context,
        () => CashApi(context.api).saveExpense(
          id: widget.expense?.id,
          date: _date,
          categoryId: _categoryId!,
          amount: parseNumber(_amount.text)!,
          account: _account,
          note: _note.text.trim(),
        ),
        success: 'Saqlandi',
      );

  Future<void> _delete() async {
    if (!await confirm(context, "Xarajat o'chirilsinmi?") || !mounted) return;
    final deleted = await runAction(
      context,
      () => CashApi(context.api).deleteExpense(widget.expense!.id),
      success: "O'chirildi",
    );
    if (deleted && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => AsyncView<List<ReferenceItem>>(
        load: CatalogApi(context.api).expenseCategories,
        builder: (context, categories) => FormScaffold(
          title: widget.expense == null ? 'Yangi xarajat' : 'Xarajatni tahrirlash',
          onSave: _save,
          children: [
            DateField(value: _date, onChanged: (date) => setState(() => _date = date)),
            PickerField<ReferenceItem>(
              label: 'Xarajat turi',
              items: categories,
              value: categories.where((category) => category.id == _categoryId).firstOrNull,
              labelOf: (category) => category.name,
              onChanged: (category) => _categoryId = category?.id,
            ),
            NumberField(controller: _amount, label: 'Summa', suffix: "so'm"),
            AccountSelector(value: _account, onChanged: (account) => setState(() => _account = account)),
            TextFormField(controller: _note, decoration: const InputDecoration(labelText: 'Izoh')),
            if (widget.expense != null && context.user.canDelete)
              TextButton.icon(
                onPressed: _delete,
                icon: const Icon(Icons.delete_outline),
                label: const Text("O'chirish"),
                style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      );
}
