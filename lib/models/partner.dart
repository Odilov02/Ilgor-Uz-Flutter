import '../core/json.dart';
import 'enums.dart';

class Partner {
  const Partner({
    required this.id,
    required this.name,
    required this.contactPerson,
    required this.phone,
    required this.address,
    required this.note,
    required this.debtLimit,
    required this.debt,
    required this.isOverLimit,
  });

  factory Partner.fromJson(Map<String, dynamic> json) => Partner(
        id: json['id'] as String,
        name: asString(json['name']),
        contactPerson: asString(json['contactPerson']),
        phone: asString(json['phone']),
        address: asString(json['address']),
        note: asString(json['note']),
        debtLimit: asDouble(json['debtLimit']),
        debt: asDouble(json['debt']),
        isOverLimit: json['isOverLimit'] as bool? ?? false,
      );

  final String id;
  final String name;
  final String contactPerson;
  final String phone;
  final String address;
  final String note;
  final double debtLimit;

  /// Hamkorning bizga qarzi (manfiy bo'lsa — oldindan to'lagan).
  final double debt;
  final bool isOverLimit;
}

class PartnerPayment {
  const PartnerPayment({
    required this.id,
    required this.date,
    required this.partnerId,
    required this.partnerName,
    required this.amount,
    required this.account,
    required this.note,
    required this.saleId,
  });

  factory PartnerPayment.fromJson(Map<String, dynamic> json) => PartnerPayment(
        id: json['id'] as String,
        date: asDate(json['date']),
        partnerId: json['partnerId'] as String,
        partnerName: asString(json['partnerName']),
        amount: asDouble(json['amount']),
        account: AccountType.parse(json['account']),
        note: asString(json['note']),
        saleId: json['saleId'] as String?,
      );

  final String id;
  final DateTime date;
  final String partnerId;
  final String partnerName;
  final double amount;
  final AccountType account;
  final String note;

  /// Jo'natma bilan birga kiritilgan to'lov bo'lsa — o'sha jo'natma.
  final String? saleId;
}

/// Hisob varaqasi qatori (hamkor va hodim uchun umumiy ko'rinish).
class StatementRow {
  const StatementRow({
    required this.date,
    required this.title,
    required this.increase,
    required this.decrease,
    required this.balance,
  });

  final DateTime date;
  final String title;

  /// Qarzni / hisoblangan haqni oshiradigan summa.
  final double increase;

  /// To'langan summa.
  final double decrease;
  final double balance;
}

class Statement {
  const Statement({
    required this.opening,
    required this.rows,
    required this.totalIncrease,
    required this.totalDecrease,
    required this.closing,
  });

  /// `GET partners/{id}/statement`
  factory Statement.partner(Map<String, dynamic> json) => Statement(
        opening: asDouble(json['openingDebt']),
        rows: [
          for (final row in (json['rows'] as List).cast<Map<String, dynamic>>())
            StatementRow(
              date: asDate(row['date']),
              title: asString(row['title']),
              increase: asDouble(row['debit']),
              decrease: asDouble(row['credit']),
              balance: asDouble(row['balance']),
            ),
        ],
        totalIncrease: asDouble(json['totalShipped']),
        totalDecrease: asDouble(json['totalPaid']),
        closing: asDouble(json['closingDebt']),
      );

  /// `GET employees/{id}/statement` va `GET employees/me/statement`
  factory Statement.employee(Map<String, dynamic> json) => Statement(
        opening: asDouble(json['openingBalance']),
        rows: [
          for (final row in (json['rows'] as List).cast<Map<String, dynamic>>())
            StatementRow(
              date: asDate(row['date']),
              title: asString(row['title']),
              increase: asDouble(row['accrued']),
              decrease: asDouble(row['paid']),
              balance: asDouble(row['balance']),
            ),
        ],
        totalIncrease: asDouble(json['totalAccrued']),
        totalDecrease: asDouble(json['totalPaid']),
        closing: asDouble(json['closingBalance']),
      );

  final double opening;
  final List<StatementRow> rows;
  final double totalIncrease;
  final double totalDecrease;
  final double closing;
}
