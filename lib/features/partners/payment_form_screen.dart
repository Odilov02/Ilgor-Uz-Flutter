import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/enums.dart';
import '../../models/partner.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Hamkordan to'lov qabul qilish.
class PaymentFormScreen extends StatefulWidget {
  const PaymentFormScreen({super.key, required this.partner});

  final Partner partner;

  @override
  State<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

class _PaymentFormScreenState extends State<PaymentFormScreen> {
  late final _amount = TextEditingController(
    text: widget.partner.debt > 0 ? widget.partner.debt.round().toString() : '',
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
        () => PartnersApi(context.api).addPayment(
          partnerId: widget.partner.id,
          date: _date,
          amount: parseNumber(_amount.text)!,
          account: _account,
          note: _note.text.trim(),
        ),
        success: "To'lov saqlandi",
      );

  @override
  Widget build(BuildContext context) => FormScaffold(
        title: "To'lov: ${widget.partner.name}",
        onSave: _save,
        children: [
          Text('Hozirgi qarzi: ${formatMoney(widget.partner.debt)}'),
          DateField(value: _date, onChanged: (date) => setState(() => _date = date)),
          NumberField(controller: _amount, label: 'Summa', suffix: "so'm"),
          AccountSelector(value: _account, onChanged: (account) => setState(() => _account = account)),
          TextFormField(controller: _note, decoration: const InputDecoration(labelText: 'Izoh')),
        ],
      );
}
