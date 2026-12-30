import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/partner.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

/// Yangi hamkor qo'shish yoki mavjudini tahrirlash.
class PartnerFormScreen extends StatefulWidget {
  const PartnerFormScreen({super.key, this.partner});

  final Partner? partner;

  @override
  State<PartnerFormScreen> createState() => _PartnerFormScreenState();
}

class _PartnerFormScreenState extends State<PartnerFormScreen> {
  late final _name = TextEditingController(text: widget.partner?.name);
  late final _contact = TextEditingController(text: widget.partner?.contactPerson);
  late final _phone = TextEditingController(text: widget.partner?.phone);
  late final _address = TextEditingController(text: widget.partner?.address);
  late final _note = TextEditingController(text: widget.partner?.note);
  late final _limit = TextEditingController(
    text: (widget.partner?.debtLimit ?? 0) > 0 ? widget.partner!.debtLimit.round().toString() : '',
  );

  @override
  void dispose() {
    for (final controller in [_name, _contact, _phone, _address, _note, _limit]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<bool> _save() => runAction(
        context,
        () => PartnersApi(context.api).save(
          id: widget.partner?.id,
          name: _name.text.trim(),
          contactPerson: _contact.text.trim(),
          phone: _phone.text,
          address: _address.text.trim(),
          note: _note.text.trim(),
          debtLimit: parseNumber(_limit.text) ?? 0,
        ),
        success: 'Saqlandi',
      );

  @override
  Widget build(BuildContext context) => FormScaffold(
        title: widget.partner == null ? 'Yangi hamkor' : 'Hamkorni tahrirlash',
        onSave: _save,
        children: [
          TextFormField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nomi'),
            validator: (value) => (value ?? '').trim().isEmpty ? 'Nomini kiriting' : null,
          ),
          TextFormField(
            controller: _contact,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: "Mas'ul shaxs"),
          ),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(9)],
            decoration: const InputDecoration(labelText: 'Telefon', prefixText: '+998 '),
            validator: (value) => (value ?? '').isEmpty || value!.length == 9 ? null : '9 ta raqam kiriting',
          ),
          TextFormField(controller: _address, decoration: const InputDecoration(labelText: 'Manzil')),
          NumberField(
            controller: _limit,
            label: "Qarz limiti (bo'sh — cheklanmagan)",
            required: false,
            allowZero: true,
            suffix: "so'm",
          ),
          TextFormField(controller: _note, maxLines: 2, decoration: const InputDecoration(labelText: 'Izoh')),
        ],
      );
}
