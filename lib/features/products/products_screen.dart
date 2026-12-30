import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/api.dart';
import '../../models/catalog.dart';
import '../../widgets/async_view.dart';

/// Mahsulotlar: narxlar va ombor qoldig'i.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  String _search = '';
  bool _lowOnly = false;

  bool _matches(Product product) =>
      (!_lowOnly || product.isLowStock) &&
      (product.name.toLowerCase().contains(_search) || product.sku.toLowerCase().contains(_search));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Mahsulotlar'),
          actions: [
            IconButton(
              tooltip: 'Faqat kam qolganlar',
              isSelected: _lowOnly,
              icon: const Icon(Icons.warning_amber_outlined),
              selectedIcon: const Icon(Icons.warning_amber_rounded),
              onPressed: () => setState(() => _lowOnly = !_lowOnly),
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: TextField(
                decoration: const InputDecoration(hintText: 'Qidirish', prefixIcon: Icon(Icons.search), isDense: true),
                onChanged: (text) => setState(() => _search = text.trim().toLowerCase()),
              ),
            ),
          ),
        ),
        body: AsyncView<List<Product>>(
          load: CatalogApi(context.api).products,
          builder: (context, products) {
            final visible = products.where(_matches).toList();
            if (visible.isEmpty) {
              return const EmptyState(icon: Icons.inventory_2_outlined, text: 'Mahsulot topilmadi');
            }
            return ListView.separated(
              itemCount: visible.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) => _ProductTile(visible[index]),
            );
          },
        ),
      );
}

class _ProductTile extends StatelessWidget {
  const _ProductTile(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = context.api.fileUrl(product.imageUrl);
    final placeholder = Icon(Icons.inventory_2_outlined, color: theme.colorScheme.outline);

    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox.square(
          dimension: 44,
          child: ColoredBox(
            color: theme.colorScheme.surfaceContainerHighest,
            child: imageUrl.isEmpty
                ? placeholder
                : Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
          ),
        ),
      ),
      title: Text(product.name, style: product.isActive ? null : TextStyle(color: theme.colorScheme.outline)),
      subtitle: Text(
        [
          if (product.categoryName.isNotEmpty) product.categoryName,
          'chakana ${formatMoney(product.price)}',
          'ulgurji ${formatMoney(product.wholesalePrice)}',
        ].join(' · '),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            formatQuantity(product.stock),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: product.isLowStock ? negativeColor(context) : null,
            ),
          ),
          Text(product.unitName, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
