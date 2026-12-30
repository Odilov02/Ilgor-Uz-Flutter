import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/sale.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';

/// Bitta savdo: mahsulot qatorlari va yakuniy summa.
class SaleDetailScreen extends StatelessWidget {
  const SaleDetailScreen({super.key, required this.saleId});

  final String saleId;

  Future<void> _delete(BuildContext context, Sale sale) async {
    final sure = await confirm(
      context,
      "№${sale.number} savdo o'chirilsinmi? Mahsulotlar omborga qaytadi"
      "${sale.paidWithSale > 0 ? ", birga kiritilgan to'lov ham o'chadi" : ''}.",
    );
    if (!sure || !context.mounted) return;
    final deleted = await runAction(context, () => SalesApi(context.api).delete(sale.id), success: "O'chirildi");
    if (deleted && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => AsyncView<Sale>(
        load: () => SalesApi(context.api).get(saleId),
        builder: (context, sale) => Scaffold(
          appBar: AppBar(
            title: Text('Savdo №${sale.number}'),
            actions: [
              if (context.user.canDelete)
                IconButton(
                  tooltip: "O'chirish",
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(context, sale),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ListCard(children: [
                _Row('Turi', sale.type.label),
                if (sale.isShipment) _Row('Hamkor', sale.partnerName),
                _Row('Sana', formatDateTime(sale.createdAt)),
                if (sale.account != null) _Row("To'lov", sale.account!.label),
                if (sale.sellerName.isNotEmpty) _Row('Sotuvchi', sale.sellerName),
                if (sale.note.isNotEmpty) _Row('Izoh', sale.note),
              ]),
              const SectionTitle('Mahsulotlar'),
              ListCard(children: [
                for (final item in sale.items)
                  ListTile(
                    dense: true,
                    title: Text(item.productName),
                    subtitle: Text('${formatQuantity(item.quantity)} ${item.unitName} × ${formatMoney(item.price)}'),
                    trailing: MoneyText(item.amount),
                  ),
              ]),
              const SizedBox(height: 16),
              ListCard(children: [
                if (sale.discount > 0) ...[
                  _Row('Summa', formatMoney(sale.subtotal)),
                  _Row('Chegirma', '−${formatMoney(sale.discount)}'),
                ],
                _Row('Jami', formatMoney(sale.total), bold: true),
                if (sale.isShipment) ...[
                  _Row("Birga to'landi", formatMoney(sale.paidWithSale)),
                  _Row('Qarzga', formatMoney(sale.total - sale.paidWithSale)),
                ],
              ]),
            ],
          ),
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, fontSize: bold ? 17 : null),
              ),
            ),
          ],
        ),
      );
}
