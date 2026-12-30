import '../core/json.dart';
import 'enums.dart';

class AccountBalance {
  const AccountBalance({required this.account, required this.balance});

  factory AccountBalance.fromJson(Map<String, dynamic> json) =>
      AccountBalance(account: AccountType.parse(json['account']), balance: asDouble(json['balance']));

  final AccountType account;
  final double balance;
}

class CashBalances {
  const CashBalances({required this.accounts, required this.total});

  factory CashBalances.fromJson(Map<String, dynamic> json) => CashBalances(
        accounts: asList(json['accounts'], AccountBalance.fromJson),
        total: asDouble(json['total']),
      );

  final List<AccountBalance> accounts;
  final double total;
}

/// Pul harakati jurnalining qatori.
class LedgerEntry {
  const LedgerEntry({
    required this.documentId,
    required this.date,
    required this.type,
    required this.title,
    required this.account,
    required this.moneyIn,
    required this.moneyOut,
    required this.note,
  });

  factory LedgerEntry.fromJson(Map<String, dynamic> json) => LedgerEntry(
        documentId: json['documentId'] as String,
        date: asDate(json['date']),
        type: asString(json['type']),
        title: asString(json['title']),
        account: AccountType.parse(json['account']),
        moneyIn: asDouble(json['in']),
        moneyOut: asDouble(json['out']),
        note: asString(json['note']),
      );

  final String documentId;
  final DateTime date;
  final String type;
  final String title;
  final AccountType account;
  final double moneyIn;
  final double moneyOut;
  final String note;

  bool get isIncome => moneyIn > 0;
  double get amount => isIncome ? moneyIn : moneyOut;
  bool get isTransfer => type == 'transferIn' || type == 'transferOut';
}

class LedgerPage {
  const LedgerPage({required this.items, required this.total, required this.totalIn, required this.totalOut});

  factory LedgerPage.fromJson(Map<String, dynamic> json) => LedgerPage(
        items: asList(json['items'], LedgerEntry.fromJson),
        total: asInt(json['total']),
        totalIn: asDouble(json['totalIn']),
        totalOut: asDouble(json['totalOut']),
      );

  final List<LedgerEntry> items;
  final int total;
  final double totalIn;
  final double totalOut;
}

class Expense {
  const Expense({
    required this.id,
    required this.date,
    required this.categoryId,
    required this.categoryName,
    required this.amount,
    required this.account,
    required this.note,
    required this.createdByName,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as String,
        date: asDate(json['date']),
        categoryId: json['categoryId'] as String,
        categoryName: asString(json['categoryName']),
        amount: asDouble(json['amount']),
        account: AccountType.parse(json['account']),
        note: asString(json['note']),
        createdByName: asString(json['createdByName']),
      );

  final String id;
  final DateTime date;
  final String categoryId;
  final String categoryName;
  final double amount;
  final AccountType account;
  final String note;
  final String createdByName;
}
