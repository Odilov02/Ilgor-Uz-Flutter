import '../core/api_client.dart';
import '../core/format.dart';
import '../core/json.dart';
import '../models/bot.dart';
import '../models/cash.dart';
import '../models/catalog.dart';
import '../models/dashboard.dart';
import '../models/enums.dart';
import '../models/lead.dart';
import '../models/partner.dart';
import '../models/sale.dart';
import '../models/staff.dart';

/// Ro'yxatlarda ko'rsatiladigan eng so'nggi yozuvlar soni (server chegarasi — 500).
const listPageSize = 200;
const _pageSize = listPageSize;

List<T> _items<T>(dynamic page, T Function(Json) fromJson) => asList((page as Json)['items'], fromJson);

List<T> _list<T>(dynamic response, T Function(Json) fromJson) => asList(response, fromJson);

Map<String, Object?> _period(DateTime? from, DateTime? to) => {
  'from': from == null ? null : toWireDate(from),
  'to': to == null ? null : toWireDate(to),
  'pageSize': _pageSize,
};

/// Mahsulotlar, ma'lumotnomalar va kompaniya.
class CatalogApi {
  const CatalogApi(this._api);
  final ApiClient _api;

  Future<List<Product>> products() async => _list(await _api.get('products'), Product.fromJson);

  Future<List<ReferenceItem>> expenseCategories() async =>
      _list(await _api.get('expense-categories'), ReferenceItem.fromJson);

  Future<Company> company() async => Company.fromJson(await _api.get('company') as Json);
}

class SalesApi {
  const SalesApi(this._api);
  final ApiClient _api;

  Future<List<Sale>> list({DateTime? from, DateTime? to, SaleType? type, String? partnerId, String? search}) async =>
      _items(
        await _api.get(
          'sales',
          query: {..._period(from, to), 'type': type?.wire, 'partnerId': partnerId, 'search': search},
        ),
        Sale.fromJson,
      );

  Future<Sale> get(String id) async => Sale.fromJson(await _api.get('sales/$id') as Json);

  Future<Sale> createRetail({
    required AccountType account,
    required List<SaleLine> lines,
    double discount = 0,
    String note = '',
  }) async => Sale.fromJson(
    await _api.post('sales/retail', {
      'account': account.wire,
      'items': [for (final line in lines) line.toJson()],
      'discount': discount,
      'note': note,
    }) as Json,
  );

  /// Hamkorga jo'natma. [paidAmount] berilsa, shu summa to'lov sifatida birga kiritiladi.
  Future<Sale> createShipment({
    required String partnerId,
    required List<SaleLine> lines,
    double paidAmount = 0,
    AccountType paidAccount = AccountType.cash,
    String note = '',
  }) async => Sale.fromJson(
    await _api.post('sales/shipments', {
      'partnerId': partnerId,
      'items': [for (final line in lines) line.toJson()],
      'note': note,
      'paidAmount': paidAmount > 0 ? paidAmount : null,
      'paidAccount': paidAmount > 0 ? paidAccount.wire : null,
    }) as Json,
  );

  Future<void> delete(String id) => _api.delete('sales/$id');
}

class PartnersApi {
  const PartnersApi(this._api);
  final ApiClient _api;

  Future<List<Partner>> list() async => _list(await _api.get('partners'), Partner.fromJson);

  Future<Partner> get(String id) async => Partner.fromJson(await _api.get('partners/$id') as Json);

  Future<Statement> statement(String id) async => Statement.partner(await _api.get('partners/$id/statement') as Json);

  Future<void> save({
    String? id,
    required String name,
    required String contactPerson,
    required String phone,
    required String address,
    required String note,
    required double debtLimit,
  }) {
    final body = {
      'name': name,
      'contactPerson': contactPerson,
      'phone': phone,
      'address': address,
      'note': note,
      'debtLimit': debtLimit,
    };
    return id == null ? _api.post('partners', body) : _api.put('partners/$id', body);
  }

  Future<void> addPayment({
    required String partnerId,
    required DateTime date,
    required double amount,
    required AccountType account,
    String note = '',
  }) => _api.post('partner-payments', {
    'date': toWireDate(date),
    'partnerId': partnerId,
    'amount': amount,
    'account': account.wire,
    'note': note,
  });
}

/// Kassa, o'tkazmalar va xarajatlar.
class CashApi {
  const CashApi(this._api);
  final ApiClient _api;

  Future<CashBalances> balances() async => CashBalances.fromJson(await _api.get('cashbox/balances') as Json);

  Future<LedgerPage> ledger({DateTime? from, DateTime? to, AccountType? account}) async => LedgerPage.fromJson(
    await _api.get('cashbox/ledger', query: {..._period(from, to), 'account': account?.wire}) as Json,
  );

  Future<void> transfer({
    required DateTime date,
    required AccountType from,
    required AccountType to,
    required double amount,
    String note = '',
  }) => _api.post('transfers', {
    'date': toWireDate(date),
    'fromAccount': from.wire,
    'toAccount': to.wire,
    'amount': amount,
    'note': note,
  });

  Future<List<Expense>> expenses({DateTime? from, DateTime? to}) async =>
      _items(await _api.get('expenses', query: _period(from, to)), Expense.fromJson);

  Future<void> saveExpense({
    String? id,
    required DateTime date,
    required String categoryId,
    required double amount,
    required AccountType account,
    String note = '',
  }) {
    final body = {
      'date': toWireDate(date),
      'categoryId': categoryId,
      'amount': amount,
      'account': account.wire,
      'note': note,
    };
    return id == null ? _api.post('expenses', body) : _api.put('expenses/$id', body);
  }

  Future<void> deleteExpense(String id) => _api.delete('expenses/$id');
}

/// Hodimlar, ish yozuvlari va ish haqi to'lovlari.
class StaffApi {
  const StaffApi(this._api);
  final ApiClient _api;

  Future<List<Employee>> employees() async => _list(await _api.get('employees'), Employee.fromJson);

  Future<Employee> employee(String id) async => Employee.fromJson(await _api.get('employees/$id') as Json);

  Future<Statement> statement(String id) async => Statement.employee(await _api.get('employees/$id/statement') as Json);

  /// Tizimga kirgan foydalanuvchiga bog'langan hodim kartochkasi.
  Future<Employee> me() async => Employee.fromJson(await _api.get('employees/me') as Json);

  Future<Statement> myStatement() async => Statement.employee(await _api.get('employees/me/statement') as Json);

  Future<List<WorkRecord>> work({DateTime? from, DateTime? to}) async =>
      _items(await _api.get('work', query: _period(from, to)), WorkRecord.fromJson);

  /// Kunlik ish hujjati. Ish turini (ishbay / kunbay / oylik) server aniqlaydi.
  Future<void> createWork(DateTime date, List<WorkLine> lines) => _api.post('work', {
    'date': toWireDate(date),
    'lines': [for (final line in lines) line.toJson()],
  });

  Future<void> deleteWork(String id) => _api.delete('work/$id');

  Future<void> addPayout({
    required DateTime date,
    required String employeeId,
    required double amount,
    required AccountType account,
    String note = '',
  }) => _api.post('payouts', {
    'date': toWireDate(date),
    'employeeId': employeeId,
    'amount': amount,
    'account': account.wire,
    'note': note,
  });
}

class LeadsApi {
  const LeadsApi(this._api);
  final ApiClient _api;

  Future<List<Lead>> list() async => _items(await _api.get('leads', query: {'pageSize': _pageSize}), Lead.fromJson);

  Future<void> setStatus(String id, LeadStatus status) => _api.put('leads/$id/status', {'status': status.wire});

  Future<void> setNote(String id, String note) => _api.put('leads/$id/note', {'note': note});

  Future<void> delete(String id) => _api.delete('leads/$id');
}

class DashboardApi {
  const DashboardApi(this._api);
  final ApiClient _api;

  /// Joriy oy ko'rsatkichlari (boshliq yoki «boshqaruv paneli» ruxsati bor foydalanuvchi uchun).
  Future<Dashboard> overview() async {
    final now = today;
    return Dashboard.fromJson(
      await _api.get('dashboard', query: {'from': toWireDate(DateTime(now.year, now.month)), 'to': toWireDate(now)})
          as Json,
    );
  }

  Future<SellerDashboard> mine() async => SellerDashboard.fromJson(await _api.get('dashboard/my') as Json);
}

/// Telegram boti sozlamalari: har kim o'zinikini boshqaradi.
class BotApi {
  BotApi(this._api);
  final ApiClient _api;

  Future<BotSettings> settings() async => BotSettings.fromJson(await _api.get('bot') as Json);

  Future<BotSettings> saveOptions(Set<BotOption> options) async =>
      BotSettings.fromJson(await _api.put('bot/options', {'options': options.map((o) => o.wire).toList()}) as Json);

  Future<BotSettings> unlink() async => BotSettings.fromJson(await _api.delete('bot/link') as Json);
}
