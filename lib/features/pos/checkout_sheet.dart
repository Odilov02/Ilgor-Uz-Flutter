import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/enums.dart';
import '../../models/partner.dart';
import '../../models/sale.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';
import 'cart.dart';

/// Savatchani ko'rsatadi va savdoni rasmiylashtiradi. Savdo saqlansa `true` qaytaradi.
Future<bool> showCheckoutSheet(BuildContext context, {required Cart cart, Partner? partner}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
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
    if (_total < 0) {
      showMessage(context, 'Chegirma summadan katta', isError: true);
      return;
    }
    if (_isShipment && _extraAmount > _total) {
      showMessage(context, "To'lov jo'natma summasidan katta", isError: true);
      return;
    }

    setState(() => _saving = true);
    final api = SalesApi(context.api);
    final lines = widget.cart.toSaleLines();
    Sale? sale;
    await runAction(context, () async {
      sale = _isShipment
          ? await api.createShipment(
              partnerId: widget.partner!.id,
              lines: lines,
              paidAmount: _extraAmount,
              paidAccount: _account,
            )
          : await api.createRetail(account: _account, lines: lines, discount: _extraAmount);
    });
    if (!mounted) return;
    setState(() => _saving = false);

    if (sale != null) {
      await _showDone(sale!);
      if (mounted) Navigator.pop(context, true);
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
    return Padding(
      // klaviatura ochilganda tarkib uning ustida qoladi
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: ListenableBuilder(
          listenable: widget.cart,
          builder: (context, _) => ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text('Savatcha', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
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
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving || widget.cart.isEmpty ? null : _submit,
                child: Text(_saving ? 'Saqlanmoqda…' : (_isShipment ? "Jo'natmani saqlash" : 'Sotish')),
              ),
            ],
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
