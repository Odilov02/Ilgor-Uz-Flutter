import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/catalog.dart';
import '../../models/partner.dart';
import '../../widgets/async_view.dart';
import 'cart.dart';
import 'checkout_sheet.dart';

/// Yangi savdo: mahsulot tanlash va savatcha.
///
/// [partner] berilmasa — chakana savdo (chakana narxda), berilsa — shu hamkorga jo'natma (ulgurji narxda).
class PosScreen extends StatefulWidget {
  const PosScreen({super.key, this.partner});

  final Partner? partner;

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final _view = GlobalKey<AsyncViewState<List<Product>>>();
  final _cart = Cart();
  String _search = '';

  bool get _isShipment => widget.partner != null;

  double _priceOf(Product product) => _isShipment ? product.wholesalePrice : product.price;

  @override
  void dispose() {
    _cart.dispose();
    super.dispose();
  }

  Future<List<Product>> _load() async =>
      (await CatalogApi(context.api).products()).where((product) => product.isActive).toList();

  Future<void> _checkout() async {
    final sold = await showCheckoutSheet(context, cart: _cart, partner: widget.partner);
    if (!sold || !mounted) return;
    _cart.clear();
    if (_isShipment) {
      Navigator.pop(context, true);
    } else {
      await _view.currentState?.reload(); // qoldiqlar yangilanadi
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: Text(_isShipment ? "Jo'natma: ${widget.partner!.name}" : 'Yangi savdo'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Mahsulot qidirish',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
                onChanged: (text) => setState(() => _search = text.trim().toLowerCase()),
              ),
            ),
          ),
        ),
        body: AsyncView<List<Product>>(
          key: _view,
          load: _load,
          builder: (context, products) {
            final visible = products
                .where((p) => p.name.toLowerCase().contains(_search) || p.sku.toLowerCase().contains(_search))
                .toList();
            if (visible.isEmpty) {
              return const EmptyState(icon: Icons.inventory_2_outlined, text: 'Mahsulot topilmadi');
            }
            return ListenableBuilder(
              listenable: _cart,
              builder: (context, _) => ListView.separated(
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: visible.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final product = visible[index];
                  final inCart = _cart.quantityOf(product);
                  return ListTile(
                    title: Text(product.name),
                    subtitle: Text(
                      '${formatMoney(_priceOf(product))} · omborda ${formatQuantity(product.stock)} ${product.unitName}',
                    ),
                    trailing: inCart > 0
                        ? Badge(
                            label: Text(formatQuantity(inCart)),
                            child: const Icon(Icons.add_shopping_cart),
                          )
                        : const Icon(Icons.add_shopping_cart_outlined),
                    onTap: () => _cart.add(product, _priceOf(product)),
                  );
                },
              ),
            );
          },
        ),
        bottomNavigationBar: ListenableBuilder(
          listenable: _cart,
          builder: (context, _) => _cart.isEmpty
              ? const SizedBox.shrink()
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: FilledButton.icon(
                      onPressed: _checkout,
                      icon: const Icon(Icons.shopping_cart_checkout),
                      label: Text('${formatQuantity(_cart.itemCount)} ta · ${formatMoney(_cart.subtotal)}'),
                    ),
                  ),
                ),
        ),
      );
}
