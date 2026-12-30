import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/enums.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Hisoblar orasida pul o'tkazish (masalan, naqddan hisob raqamga).
class TransferFormScreen extends StatefulWidget {
  const TransferFormScreen({super.key});

  @override
  State<TransferFormScreen> createState() => _TransferFormScreenState();
}

class _TransferFormScreenState extends State<TransferFormScreen> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = today;
  AccountType _from = AccountType.cash;
  AccountType _to = AccountType.bank;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<bool> _save() async {
    if (_from == _to) {
      showMessage(context, 'Ikki xil hisobni tanlang', isError: true);
      return false;
    }
    return runAction(
      context,
      () => CashApi(context.api).transfer(
        date: _date,
        from: _from,
        to: _to,
        amount: parseNumber(_amount.text)!,
        note: _note.text.trim(),
      ),
      success: "O'tkazma saqlandi",
    );
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
        title: "O'tkazma",
        onSave: _save,
        children: [
          DateField(value: _date, onChanged: (date) => setState(() => _date = date)),
          const Text('Qayerdan'),
          AccountSelector(value: _from, onChanged: (account) => setState(() => _from = account)),
          const Text('Qayerga'),
          AccountSelector(value: _to, onChanged: (account) => setState(() => _to = account)),
          NumberField(controller: _amount, label: 'Summa', suffix: "so'm"),
          TextFormField(controller: _note, decoration: const InputDecoration(labelText: 'Izoh')),
        ],
      );
}
