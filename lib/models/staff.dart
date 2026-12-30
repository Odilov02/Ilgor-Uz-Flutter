import '../core/json.dart';
import 'enums.dart';

class Employee {
  const Employee({
    required this.id,
    required this.name,
    required this.phone,
    required this.position,
    required this.payType,
    required this.payRate,
    required this.isActive,
    required this.balance,
  });

  factory Employee.fromJson(Map<String, dynamic> json) => Employee(
        id: json['id'] as String,
        name: asString(json['name']),
        phone: asString(json['phone']),
        position: asString(json['position']),
        payType: PayType.parse(json['payType']),
        payRate: asDouble(json['payRate']),
        isActive: json['isActive'] as bool? ?? true,
        balance: asDouble(json['balance']),
      );

  final String id;
  final String name;
  final String phone;
  final String position;
  final PayType payType;

  /// Kunlik yoki oylik stavka (ishbayda mahsulotning o'z stavkasi ishlatiladi).
  final double payRate;
  final bool isActive;

  /// Hodimga to'lanishi kerak bo'lgan summa (manfiy bo'lsa — hodim qarzdor).
  final double balance;
}

/// Ish yozuvi: tayyorlangan mahsulot, kunbay / oylik ish, mukofot yoki jarima.
class WorkRecord {
  const WorkRecord({
    required this.id,
    required this.date,
    required this.employeeId,
    required this.employeeName,
    required this.kind,
    required this.productName,
    required this.title,
    required this.quantity,
    required this.rate,
    required this.amount,
  });

  factory WorkRecord.fromJson(Map<String, dynamic> json) => WorkRecord(
        id: json['id'] as String,
        date: asDate(json['date']),
        employeeId: json['employeeId'] as String,
        employeeName: asString(json['employeeName']),
        kind: WorkKind.parse(json['kind']),
        productName: asString(json['productName']),
        title: asString(json['title']),
        quantity: asDouble(json['quantity']),
        rate: asDouble(json['rate']),
        amount: asDouble(json['amount']),
      );

  final String id;
  final DateTime date;
  final String employeeId;
  final String employeeName;
  final WorkKind kind;
  final String productName;
  final String title;
  final double quantity;
  final double rate;

  /// Hisoblangan haq (jarimada manfiy).
  final double amount;

  /// Ekranda ko'rsatiladigan nom: mahsulot, izoh yoki ish turi.
  String get description => productName.isNotEmpty ? productName : (title.isNotEmpty ? title : kind.label);
}

class Payout {
  const Payout({
    required this.id,
    required this.date,
    required this.employeeId,
    required this.employeeName,
    required this.amount,
    required this.account,
    required this.note,
  });

  factory Payout.fromJson(Map<String, dynamic> json) => Payout(
        id: json['id'] as String,
        date: asDate(json['date']),
        employeeId: json['employeeId'] as String,
        employeeName: asString(json['employeeName']),
        amount: asDouble(json['amount']),
        account: AccountType.parse(json['account']),
        note: asString(json['note']),
      );

  final String id;
  final DateTime date;
  final String employeeId;
  final String employeeName;
  final double amount;
  final AccountType account;
  final String note;
}

/// Ish hujjatining yangi qatori.
class WorkLine {
  const WorkLine({
    required this.employeeId,
    required this.productId,
    required this.title,
    required this.quantity,
    required this.rate,
  });

  final String employeeId;

  /// Tayyorlangan mahsulot; kunbay / oylik ishda `null`.
  final String? productId;
  final String title;
  final double quantity;
  final double rate;

  Map<String, dynamic> toJson() => {
        'employeeId': employeeId,
        'productId': productId,
        'title': title,
        'quantity': quantity,
        'rate': rate,
      };
}
