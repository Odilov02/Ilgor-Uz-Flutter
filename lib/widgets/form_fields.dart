import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../models/enums.dart';

/// Son kiritiladigan maydon (summa yoki miqdor).
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.required = true,
    this.allowZero = false,
    this.suffix,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final bool allowZero;
  final String? suffix;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9., ]'))],
        decoration: InputDecoration(labelText: label, suffixText: suffix),
        onChanged: onChanged,
        validator: (text) {
          final value = text?.trim() ?? '';
          if (value.isEmpty) return required ? 'Kiriting' : null;
          final number = parseNumber(value);
          if (number == null) return "Son noto'g'ri";
          if (number < 0 || (number == 0 && !allowZero)) return "Noldan katta bo'lsin";
          return null;
        },
      );
}

/// Sana tanlash maydoni (kelajak sanani tanlab bo'lmaydi).
class DateField extends StatelessWidget {
  const DateField({super.key, required this.value, required this.onChanged, this.label = 'Sana'});

  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String label;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: DateTime(2020),
            lastDate: today,
          );
          if (picked != null) onChanged(picked);
        },
        child: InputDecorator(
          decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today_outlined)),
          child: Text(formatDate(value)),
        ),
      );
}

/// Hisob tanlash: naqd, karta yoki hisob raqam.
class AccountSelector extends StatelessWidget {
  const AccountSelector({super.key, required this.value, required this.onChanged});

  final AccountType value;
  final ValueChanged<AccountType> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: SegmentedButton<AccountType>(
          showSelectedIcon: false,
          segments: [
            for (final account in AccountType.values) ButtonSegment(value: account, label: Text(account.label)),
          ],
          selected: {value},
          onSelectionChanged: (selection) => onChanged(selection.first),
        ),
      );
}

/// Ro'yxatdan bitta yozuv tanlash.
class PickerField<T> extends StatelessWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.items,
    required this.value,
    required this.labelOf,
    required this.onChanged,
    this.required = true,
  });

  final String label;
  final List<T> items;
  final T? value;
  final String Function(T item) labelOf;
  final ValueChanged<T?> onChanged;
  final bool required;

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items: [
          for (final item in items)
            DropdownMenuItem(value: item, child: Text(labelOf(item), overflow: TextOverflow.ellipsis)),
        ],
        onChanged: onChanged,
        validator: (selected) => required && selected == null ? 'Tanlang' : null,
      );
}

/// Kiritish oynasining umumiy qolipi: maydonlar va pastda «Saqlash» tugmasi.
class FormScaffold extends StatefulWidget {
  const FormScaffold({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
    this.saveLabel = 'Saqlash',
  });

  final String title;
  final List<Widget> children;

  /// Maydonlar tekshirilgandan keyin chaqiriladi. `true` qaytarsa, oyna yopiladi.
  final Future<bool> Function() onSave;
  final String saveLabel;

  @override
  State<FormScaffold> createState() => _FormScaffoldState();
}

class _FormScaffoldState extends State<FormScaffold> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final saved = await widget.onSave();
    if (!mounted) return;
    setState(() => _saving = false);
    if (saved) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Form(
          key: _formKey,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: widget.children.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (_, index) => widget.children[index],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton(
              onPressed: _saving ? null : _submit,
              child: Text(_saving ? 'Saqlanmoqda…' : widget.saveLabel),
            ),
          ),
        ),
      );
}
