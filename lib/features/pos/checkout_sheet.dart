import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/context_ext.dart';
import '../../core/data_version.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/enums.dart';
import '../../models/partner.dart';
import '../../models/sale.dart';
import '../../widgets/form_fields.dart';
import 'cart.dart';

/// Savatchani ko'rsatadi va savdoni rasmiylashtiradi. Savdo saqlansa `true` qaytaradi.
Future<bool> showCheckoutSheet(BuildContext context, {required Cart cart, Partner? partner}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // pastga tortib yopilmaydi: saqlash ketayotganda oyna tasodifan yopilib qolmasligi kerak
      enableDrag: false,
      builder: (_) => _CheckoutSheet(cart: cart, partner: partner),
    ) ??
    false;

class _CheckoutSheet extends StatefulWidget {
  const _CheckoutSheet({required this.cart, this.partner});

  final Cart cart;
  final Partner? partner;

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  final _formKey = GlobalKey<FormState>();

  /// Chakana savdoda — chegirma, jo'natmada — hozir to'langan summa.
  final _extra = TextEditingController();
  AccountType _account = AccountType.cash;
  bool _saving = false;

  /// Oyna ichida ko'rsatiladigan xatolik (pastdagi xabar oyna ortida qolib ketadi).
  String? _error;

  bool get _isShipment => widget.partner != null;
  double get _extraAmount => parseNumber(_extra.text) ?? 0;
  double get _total => _isShipment ? widget.cart.subtotal : widget.cart.subtotal - _extraAmount;

  @override
  void dispose() {
    _extra.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    final problem = _total < 0
        ? 'Chegirma summadan katta'
        : _isShipment && _extraAmount > _total
        ? "To'lov jo'natma summasidan katta"
        : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    final api = SalesApi(context.api);
    final dataVersion = context.read<DataVersion>();
    final lines = widget.cart.toSaleLines();
    try {
      final sale = _isShipment
          ? await api.createShipment(
              partnerId: widget.partner!.id,
              lines: lines,
              paidAmount: _extraAmount,
              paidAccount: _account,
            )
          : await api.createRetail(account: _account, lines: lines, discount: _extraAmount);
      // savdo serverda saqlandi: savatcha darhol bo'shatiladi, aks holda u ikkinchi marta sotilishi mumkin
      widget.cart.clear();
      dataVersion.bump();
      if (!mounted) return;
      await _showDone(sale);
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = errorText(error);
        });
      }
    }
  }

  Future<void> _showDone(Sale sale) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.check_circle, color: Colors.green, size: 48),
      title: Text(_isShipment ? "Jo'natma saqlandi" : 'Savdo saqlandi'),
      content: Text('№${sale.number}\n${formatMoney(sale.total)}', textAlign: TextAlign.center),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Yopish'))],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // saqlash tugamaguncha oyna yopilmaydi (orqaga tugmasi va tashqarisini bosish ham)
    return PopScope(
      canPop: !_saving,
      child: Padding(
        // klaviatura ochilganda tarkib uning ustida qoladi
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Form(
          key: _formKey,
          child: ListenableBuilder(
            listenable: widget.cart,
            builder: (context, _) => ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Savatcha', style: theme.textTheme.titleLarge)),
                    IconButton(
                      tooltip: 'Yopish',
                      icon: const Icon(Icons.close),
                      onPressed: _saving ? null : () => Navigator.pop(context),
                    ),
                  ],
                ),
                for (final line in widget.cart.lines) _CartLineTile(cart: widget.cart, line: line),
                const Divider(height: 24),
                NumberField(
                  controller: _extra,
                  label: _isShipment ? "Hozir to'landi (ixtiyoriy)" : 'Chegirma (ixtiyoriy)',
                  required: false,
                  allowZero: true,
                  suffix: "so'm",
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 14),
                AccountSelector(value: _account, onChanged: (account) => setState(() => _account = account)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text('Jami', style: theme.textTheme.titleMedium),
                    const SizedBox(width: 16),
                    // katta summa tor ekranga sig'masa, kichrayadi
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          formatMoney(_total),
                          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
                if (_isShipment)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Qarzga yoziladi: ${formatMoney((_total - _extraAmount).clamp(0, double.infinity))}',
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
                  ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _saving || widget.cart.isEmpty ? null : _submit,
                  child: Text(_saving ? 'Saqlanmoqda…' : (_isShipment ? "Jo'natmani saqlash" : 'Sotish')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.cart, required this.line});

  final Cart cart;
  final CartLine line;

  Future<void> _editPrice(BuildContext context) async {
    final controller = TextEditingController(text: line.price.round().toString());
    final price = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(line.product.name),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Narxi', suffixText: "so'm"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor qilish')),
          TextButton(
            onPressed: () => Navigator.pop(context, parseNumber(controller.text)),
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
    if (price != null && price >= 0) cart.setPrice(line, price);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => _editPrice(context),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line.product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  '${formatMoney(line.price)} × ${formatQuantity(line.quantity)} = ${formatMoney(line.amount)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
        IconButton(
          icon: Icon(line.quantity > 1 ? Icons.remove_circle_outline : Icons.delete_outline),
          onPressed: () => cart.setQuantity(line, line.quantity - 1),
        ),
        Text(formatQuantity(line.quantity), style: const TextStyle(fontWeight: FontWeight.w600)),
        IconButton(
          icon: const Icon(Icons.add_circle_outline),
          onPressed: () => cart.setQuantity(line, line.quantity + 1),
        ),
      ],
    ),
  );
}
