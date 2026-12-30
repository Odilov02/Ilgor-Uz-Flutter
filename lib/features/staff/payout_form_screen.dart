import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/enums.dart';
import '../../models/staff.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Hodimga ish haqi yoki avans berish.
class PayoutFormScreen extends StatefulWidget {
  const PayoutFormScreen({super.key, required this.employee});

  final Employee employee;

  @override
  State<PayoutFormScreen> createState() => _PayoutFormScreenState();
}

class _PayoutFormScreenState extends State<PayoutFormScreen> {
  late final _amount = TextEditingController(
    text: widget.employee.balance > 0 ? widget.employee.balance.round().toString() : '',
  );
  final _note = TextEditingController();
  DateTime _date = today;
  AccountType _account = AccountType.cash;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<bool> _save() => runAction(
        context,
        () => StaffApi(context.api).addPayout(
          date: _date,
          employeeId: widget.employee.id,
          amount: parseNumber(_amount.text)!,
          account: _account,
          note: _note.text.trim(),
        ),
        success: "To'lov saqlandi",
      );

  @override
  Widget build(BuildContext context) => FormScaffold(
        title: 'Pul berish: ${widget.employee.name}',
        onSave: _save,
        children: [
          Text("To'lanishi kerak: ${formatMoney(widget.employee.balance)}"),
          DateField(value: _date, onChanged: (date) => setState(() => _date = date)),
          NumberField(controller: _amount, label: 'Summa', suffix: "so'm"),
          AccountSelector(value: _account, onChanged: (account) => setState(() => _account = account)),
          TextFormField(controller: _note, decoration: const InputDecoration(labelText: 'Izoh (masalan: avans)')),
        ],
      );
}
