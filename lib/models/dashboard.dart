import '../core/json.dart';
import 'cash.dart';
import 'enums.dart';

class NamedAmount {
  const NamedAmount(this.name, this.amount, {this.detail = ''});

  final String name;
  final double amount;
  final String detail;
}

class RecentSale {
  const RecentSale({
    required this.id,
    required this.number,
    required this.createdAt,
    required this.type,
    required this.partnerName,
    required this.total,
  });

  factory RecentSale.fromJson(Map<String, dynamic> json) => RecentSale(
        id: json['id'] as String,
        number: asInt(json['number']),
        createdAt: asDate(json['createdAt']),
        type: SaleType.parse(json['type']),
        partnerName: asString(json['partnerName']),
        total: asDouble(json['total']),
      );

  final String id;
  final int number;
  final DateTime createdAt;
  final SaleType type;
  final String partnerName;
  final double total;

  String get title => type == SaleType.partner ? partnerName : 'Chakana savdo';
}

/// Boshliq uchun umumiy ko'rsatkichlar (`GET dashboard`).
class Dashboard {
  const Dashboard({
    required this.sales,
    required this.costs,
    required this.profit,
    required this.margin,
    required this.accounts,
    required this.cashTotal,
    required this.receivable,
    required this.supplierDebt,
    required this.staffDebt,
    required this.topProducts,
    required this.topDebtors,
    required this.lowStock,
    required this.recentSales,
  });

  factory Dashboard.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    List<Map<String, dynamic>> rows(String key) => (json[key] as List? ?? const []).cast<Map<String, dynamic>>();

    return Dashboard(
      sales: asDouble(current['sales']),
      costs: asDouble(current['costs']),
      profit: asDouble(current['profit']),
      margin: asDouble(current['margin']),
      accounts: asList(json['accounts'], AccountBalance.fromJson),
      cashTotal: asDouble(json['cashTotal']),
      receivable: asDouble(json['receivable']),
      supplierDebt: asDouble(json['supplierDebt']),
      staffDebt: asDouble(json['staffDebt']),
      topProducts: [
        for (final row in rows('topProducts'))
          NamedAmount(asString(row['name']), asDouble(row['amount']), detail: '${asDouble(row['quantity']).round()} ta'),
      ],
      topDebtors: [for (final row in rows('topDebtors')) NamedAmount(asString(row['name']), asDouble(row['debt']))],
      lowStock: [
        for (final row in rows('lowStock'))
          NamedAmount(asString(row['name']), asDouble(row['stock']), detail: asString(row['unit'])),
      ],
      recentSales: asList(json['recentSales'], RecentSale.fromJson),
    );
  }

  final double sales;
  final double costs;
  final double profit;

  /// Rentabellik, foizda.
  final double margin;
  final List<AccountBalance> accounts;
  final double cashTotal;

  /// Hamkorlarning bizga qarzi.
  final double receivable;
  final double supplierDebt;
  final double staffDebt;
  final List<NamedAmount> topProducts;
  final List<NamedAmount> topDebtors;
  final List<NamedAmount> lowStock;
  final List<RecentSale> recentSales;
}

/// Sotuvchi uchun qisqa ko'rsatkichlar (`GET dashboard/my`).
class SellerDashboard {
  const SellerDashboard({
    required this.salesToday,
    required this.amountToday,
    required this.salesThisMonth,
    required this.amountThisMonth,
    required this.employeeBalance,
    required this.recentSales,
  });

  factory SellerDashboard.fromJson(Map<String, dynamic> json) => SellerDashboard(
        salesToday: asInt(json['salesToday']),
        amountToday: asDouble(json['amountToday']),
        salesThisMonth: asInt(json['salesThisMonth']),
        amountThisMonth: asDouble(json['amountThisMonth']),
        employeeBalance: (json['employeeBalance'] as num?)?.toDouble(),
        recentSales: asList(json['recentSales'], RecentSale.fromJson),
      );

  final int salesToday;
  final double amountToday;
  final int salesThisMonth;
  final double amountThisMonth;

  /// Hodim kartochkasi bog'langan bo'lsa — ish haqi qoldig'i.
  final double? employeeBalance;
  final List<RecentSale> recentSales;
}
