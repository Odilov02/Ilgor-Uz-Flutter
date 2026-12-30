import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import '../../core/context_ext.dart';
import '../../core/data_version.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/api.dart';
import '../../models/dashboard.dart';
import '../../models/enums.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import '../sales/sale_detail_screen.dart';

/// Bosh sahifa: boshliqqa — korxona ko'rsatkichlari, sotuvchiga — o'z savdolari.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = DashboardApi(context.api);
    final company = context.user.can(Permission.dashboard);

    return Scaffold(
      appBar: AppBar(title: Text('Salom, ${context.user.name.split(' ').first}')),
      body: company
          ? AsyncView<Dashboard>(
              refreshOn: context.read<DataVersion>(),
              load: api.overview,
              builder: (_, data) => _CompanyOverview(data),
            )
          : AsyncView<SellerDashboard>(
              refreshOn: context.read<DataVersion>(),
              load: api.mine,
              builder: (_, data) => _SellerOverview(data),
            ),
    );
  }
}

class _CompanyOverview extends StatelessWidget {
  const _CompanyOverview(this.data);

  final Dashboard data;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
    children: [
      const SectionTitle('Shu oy'),
      StatGrid(
        children: [
          StatCard(label: 'Savdo', value: formatMoney(data.sales), icon: Icons.trending_up),
          StatCard(label: 'Xarajatlar', value: formatMoney(data.costs), icon: Icons.trending_down),
          StatCard(
            label: 'Foyda',
            value: formatMoney(data.profit),
            icon: Icons.savings_outlined,
            color: data.profit >= 0 ? positiveColor : negativeColor(context),
          ),
          StatCard(label: 'Rentabellik', value: '${data.margin.toStringAsFixed(1)} %', icon: Icons.percent),
        ],
      ),
      const SectionTitle('Hozirgi holat'),
      StatGrid(
        children: [
          StatCard(
            label: 'Kassada jami',
            value: formatMoney(data.cashTotal),
            icon: Icons.account_balance_wallet_outlined,
          ),
          StatCard(label: 'Hamkorlar qarzi', value: formatMoney(data.receivable), icon: Icons.store_outlined),
          StatCard(
            label: "Ta'minotchilarga qarz",
            value: formatMoney(data.supplierDebt),
            icon: Icons.local_shipping_outlined,
          ),
          StatCard(label: 'Hodimlarga qarz', value: formatMoney(data.staffDebt), icon: Icons.groups_outlined),
        ],
      ),
      if (data.lowStock.isNotEmpty) ...[
        const SectionTitle('Kam qolgan mahsulotlar'),
        ListCard(
          children: [
            for (final product in data.lowStock)
              ListTile(
                dense: true,
                leading: Icon(Icons.warning_amber_rounded, color: negativeColor(context)),
                title: Text(product.name),
                trailing: Text('${formatQuantity(product.amount)} ${product.detail}'),
              ),
          ],
        ),
      ],
      if (data.topProducts.isNotEmpty) ...[const SectionTitle("Eng ko'p sotilgan"), _AmountList(data.topProducts)],
      if (data.topDebtors.isNotEmpty) ...[const SectionTitle('Eng katta qarzdorlar'), _AmountList(data.topDebtors)],
      if (data.recentSales.isNotEmpty) ...[const SectionTitle('Oxirgi savdolar'), _RecentSales(data.recentSales)],
    ],
  );
}

class _SellerOverview extends StatelessWidget {
  const _SellerOverview(this.data);

  final SellerDashboard data;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
    children: [
      const SectionTitle('Mening savdolarim'),
      StatGrid(
        children: [
          StatCard(label: 'Bugun', value: formatMoney(data.amountToday), icon: Icons.today_outlined),
          StatCard(label: 'Bugungi cheklar', value: '${data.salesToday} ta', icon: Icons.receipt_long_outlined),
          StatCard(label: 'Shu oy', value: formatMoney(data.amountThisMonth), icon: Icons.calendar_month_outlined),
          StatCard(label: 'Oylik cheklar', value: '${data.salesThisMonth} ta', icon: Icons.receipt_outlined),
        ],
      ),
      if (data.employeeBalance != null) ...[
        const SectionTitle('Ish haqi'),
        StatCard(
          label: data.employeeBalance! >= 0 ? "Menga to'lanishi kerak" : 'Mening qarzim',
          value: formatMoney(data.employeeBalance!.abs()),
          icon: Icons.badge_outlined,
          color: data.employeeBalance! >= 0 ? positiveColor : negativeColor(context),
        ),
      ],
      const SectionTitle('Oxirgi savdolar'),
      if (data.recentSales.isEmpty)
        const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text("Hali savdo yo'q")),
        )
      else
        _RecentSales(data.recentSales),
    ],
  );
}

class _AmountList extends StatelessWidget {
  const _AmountList(this.rows);

  final List<NamedAmount> rows;

  @override
  Widget build(BuildContext context) => ListCard(
    children: [
      for (final row in rows)
        ListTile(
          dense: true,
          title: Text(row.name),
          subtitle: row.detail.isEmpty ? null : Text(row.detail),
          trailing: MoneyText(row.amount),
        ),
    ],
  );
}

class _RecentSales extends StatelessWidget {
  const _RecentSales(this.sales);

  final List<RecentSale> sales;

  @override
  Widget build(BuildContext context) {
    // savdo tafsilotini server faqat savdo bo'limlaridan biriga ruxsati bor foydalanuvchiga beradi
    final canOpen = context.user.canAny([Permission.sales, Permission.pos, Permission.partners]);
    return ListCard(
      children: [
        for (final sale in sales)
          ListTile(
            dense: true,
            title: Text(sale.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text('№${sale.number} · ${formatDateTime(sale.createdAt)}'),
            trailing: MoneyText(sale.total),
            onTap: canOpen ? () => context.push(SaleDetailScreen(saleId: sale.id)) : null,
          ),
      ],
    );
  }
}
