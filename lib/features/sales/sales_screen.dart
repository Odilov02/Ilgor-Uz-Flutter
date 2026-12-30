import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/enums.dart';
import '../../models/sale.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import 'sale_detail_screen.dart';

/// Savdolar tarixi: chakana cheklar va jo'natmalar.
class SalesScreen extends StatefulWidget {
  const SalesScreen({super.key});

  @override
  State<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends State<SalesScreen> {
  final _view = GlobalKey<AsyncViewState<List<Sale>>>();
  SaleType? _type;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Savdolar'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<SaleType?>(
                  showSelectedIcon: false,
                  segments: [
                    const ButtonSegment(value: null, label: Text('Hammasi')),
                    for (final type in SaleType.values) ButtonSegment(value: type, label: Text(type.label)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (selection) => setState(() => _type = selection.first),
                ),
              ),
            ),
          ),
        ),
        // filtr o'zgarsa, ro'yxat yangidan yuklanadi
        body: KeyedSubtree(
          key: ValueKey(_type),
          child: AsyncView<List<Sale>>(
            key: _view,
            load: () => SalesApi(context.api).list(type: _type),
            builder: (context, sales) {
              if (sales.isEmpty) return const EmptyState(icon: Icons.receipt_long_outlined, text: "Savdo yo'q");
              return ListView.separated(
                itemCount: sales.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) =>
                    SaleTile(sales[index], onChanged: () => _view.currentState?.reload()),
              );
            },
          ),
        ),
      );
}

class SaleTile extends StatelessWidget {
  const SaleTile(this.sale, {super.key, required this.onChanged});

  final Sale sale;

  /// Savdo o'chirilgandan keyin chaqiriladi.
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: CircleAvatar(
          child: Icon(sale.isShipment ? Icons.local_shipping_outlined : Icons.shopping_bag_outlined, size: 20),
        ),
        title: Text(sale.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('№${sale.number} · ${formatDate(sale.date)}'),
        trailing: MoneyText(sale.total),
        onTap: () async {
          final changed = await context.push(SaleDetailScreen(saleId: sale.id));
          if (changed) onChanged();
        },
      );
}
