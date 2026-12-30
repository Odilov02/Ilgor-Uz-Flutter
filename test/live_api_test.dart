// Haqiqiy backendga qarshi tekshiruv. Faqat ILGORUZ_API berilganda ishlaydi:
//   ILGORUZ_API=http://localhost:5080 flutter test test/live_api_test.dart
// Server namuna ma'lumotlar bilan (Seed:DemoData=true) ishga tushgan bo'lishi kerak. Test bazaga yozadi.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ilgor_uz/core/api_client.dart';
import 'package:ilgor_uz/core/api_exception.dart';
import 'package:ilgor_uz/core/auth_controller.dart';
import 'package:ilgor_uz/core/format.dart';
import 'package:ilgor_uz/core/token_store.dart';
import 'package:ilgor_uz/data/api.dart';
import 'package:ilgor_uz/models/enums.dart';
import 'package:ilgor_uz/models/sale.dart';
import 'package:ilgor_uz/models/staff.dart';

void main() {
  final server = Platform.environment['ILGORUZ_API'];

  late ApiClient api;
  late AuthController auth;

  /// Savdo va jo'natmani sotuvchi kiritadi (boshliqqa ruxsat yo'q) — buning uchun alohida seans.
  late ApiClient seller;

  setUpAll(() async {
    HttpOverrides.global = null; // flutter test tarmoqni to'sib qo'yadi — haqiqiy so'rovlarga ruxsat
    api = ApiClient(baseUrl: () => server!, tokens: MemoryTokenStore());
    auth = AuthController(api);
    seller = ApiClient(baseUrl: () => server!, tokens: MemoryTokenStore());
    if (server != null) await AuthController(seller).login('900000002', '2222');
  });

  group('boshliq', skip: server == null ? 'ILGORUZ_API berilmagan' : null, () {
    setUpAll(() => auth.login('900000001', '1111'));

    test('kirish va seansni tiklash', () async {
      expect(auth.user!.isBoss, isTrue);
      expect(auth.user!.can(Permission.cashbox), isTrue);
      expect((await api.restoreSession())!['user']['phone'], '900000001');
    });

    test('bosh sahifa', () async {
      final dashboard = await DashboardApi(api).overview();
      expect(dashboard.accounts, hasLength(3));
      expect(dashboard.cashTotal, greaterThan(0));
      expect(dashboard.recentSales, isNotEmpty);
      await DashboardApi(api).mine();
    });

    test('mahsulotlar va chakana savdo', () async {
      final catalog = CatalogApi(api);
      final product = (await catalog.products()).firstWhere((p) => p.stock >= 2);
      expect((await catalog.company()).name, isNotEmpty);

      expect(auth.user!.can(Permission.pos), isFalse);
      await expectLater(
        SalesApi(api).createRetail(
          account: AccountType.cash,
          lines: [SaleLine(productId: product.id, quantity: 1, price: 1)],
        ),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'kod', 403)),
      );

      final sales = SalesApi(seller);
      final sale = await sales.createRetail(
        account: AccountType.card,
        lines: [SaleLine(productId: product.id, quantity: 2, price: product.price)],
        discount: 1000,
      );
      expect(sale.total, product.price * 2 - 1000);
      expect(sale.items.single.productName, product.name);
      expect((await catalog.products()).firstWhere((p) => p.id == product.id).stock, product.stock - 2);

      expect((await sales.get(sale.id)).account, AccountType.card);
      expect((await sales.list(type: SaleType.retail)).any((s) => s.id == sale.id), isTrue);
      expect((await sales.list(type: SaleType.partner)).any((s) => s.id == sale.id), isFalse);

      await SalesApi(api).delete(sale.id); // boshliq o'chira oladi
      expect((await catalog.products()).firstWhere((p) => p.id == product.id).stock, product.stock);

      await expectLater(
        sales.createRetail(
          account: AccountType.cash,
          lines: [SaleLine(productId: product.id, quantity: 99999, price: 1)],
        ),
        throwsA(isA<ApiException>().having((e) => e.message, 'xabar', contains('omborda'))),
      );
    });

    test('hamkor: yaratish, jo\'natma, to\'lov, hisob varaqasi', () async {
      final partners = PartnersApi(api);
      final name = 'Mobil hamkor ${DateTime.now().millisecondsSinceEpoch}';
      await partners.save(name: name, contactPerson: 'Ali', phone: '901112233', address: '', note: '', debtLimit: 0);
      var partner = (await partners.list()).firstWhere((p) => p.name == name);

      final product = (await CatalogApi(api).products()).firstWhere((p) => p.stock >= 1);
      expect(auth.user!.canShip, isFalse);
      final shipment = await SalesApi(seller).createShipment(
        partnerId: partner.id,
        lines: [SaleLine(productId: product.id, quantity: 1, price: 500000)],
        paidAmount: 200000,
        paidAccount: AccountType.cash,
      );
      expect(shipment.isShipment, isTrue);
      expect(shipment.paidWithSale, 200000);
      expect((await partners.get(partner.id)).debt, 300000);

      await partners.addPayment(partnerId: partner.id, date: today, amount: 100000, account: AccountType.bank);
      partner = await partners.get(partner.id);
      expect(partner.debt, 200000);

      final statement = await partners.statement(partner.id);
      expect(statement.totalIncrease, 500000);
      expect(statement.totalDecrease, 300000);
      expect(statement.closing, 200000);
      expect(statement.rows, hasLength(3));

      await partners.save(
        id: partner.id,
        name: '$name 2',
        contactPerson: '',
        phone: '',
        address: 'Toshkent',
        note: '',
        debtLimit: 100000,
      );
      partner = await partners.get(partner.id);
      expect(partner.address, 'Toshkent');
      expect(partner.isOverLimit, isTrue);
    });

    test('kassa, o\'tkazma va xarajat', () async {
      final cash = CashApi(api);
      final before = await cash.balances();
      final categories = await CatalogApi(api).expenseCategories();

      await cash.saveExpense(
        date: today,
        categoryId: categories.first.id,
        amount: 7000,
        account: AccountType.cash,
        note: 'mobil',
      );
      await cash.transfer(date: today, from: AccountType.cash, to: AccountType.bank, amount: 3000);

      final after = await cash.balances();
      expect(after.total, before.total - 7000);
      double of(AccountType type, b) => b.accounts.firstWhere((a) => a.account == type).balance as double;
      expect(of(AccountType.cash, after), of(AccountType.cash, before) - 10000);
      expect(of(AccountType.bank, after), of(AccountType.bank, before) + 3000);

      final expense = (await cash.expenses()).firstWhere((e) => e.note == 'mobil');
      await cash.saveExpense(
        id: expense.id,
        date: today,
        categoryId: expense.categoryId,
        amount: 8000,
        account: AccountType.cash,
      );
      expect((await cash.expenses()).firstWhere((e) => e.id == expense.id).amount, 8000);

      final ledger = await cash.ledger();
      expect(ledger.items.any((e) => e.documentId == expense.id && !e.isIncome && e.amount == 8000), isTrue);
      expect(ledger.items.any((e) => e.isTransfer), isTrue);
      expect((await cash.ledger(account: AccountType.bank)).items.every((e) => e.account == AccountType.bank), isTrue);

      await cash.deleteExpense(expense.id);
      expect((await cash.balances()).total, before.total);
    });

    test('ishlab chiqarish va hodimlar', () async {
      final staff = StaffApi(api);
      final employee = (await staff.employees()).first;
      final product = (await CatalogApi(api).products()).first;

      await staff.createWork(today, [
        WorkLine(employeeId: employee.id, productId: product.id, title: '', quantity: 3, rate: 10000),
      ]);
      expect((await staff.employee(employee.id)).balance, employee.balance + 30000);
      expect((await CatalogApi(api).products()).firstWhere((p) => p.id == product.id).stock, product.stock + 3);

      await staff.addPayout(
        date: today,
        employeeId: employee.id,
        amount: 5000,
        account: AccountType.cash,
        note: 'avans',
      );
      final statement = await staff.statement(employee.id);
      expect(statement.closing, employee.balance + 25000);
      expect(statement.rows, isNotEmpty);

      final record = (await staff.work()).firstWhere((w) => w.employeeId == employee.id && w.quantity == 3);
      expect(record.kind, WorkKind.piece);
      expect(record.description, product.name);
      await staff.deleteWork(record.id);
      expect((await staff.employee(employee.id)).balance, employee.balance - 5000);
    });

    test('murojaatlar', () async {
      final leads = LeadsApi(api);
      final lead = (await leads.list()).firstWhere((l) => l.isOpen);
      await leads.setStatus(lead.id, LeadStatus.done);
      await leads.setNote(lead.id, 'mobil izoh');
      final updated = (await leads.list()).firstWhere((l) => l.id == lead.id);
      expect(updated.isOpen, isFalse);
      expect(updated.note, 'mobil izoh');
      await leads.setStatus(lead.id, LeadStatus.open);
    });

    test('profil va parol', () async {
      await auth.updateProfile('Rahbar Mobil', '900000001');
      expect(auth.user!.name, 'Rahbar Mobil');
      await auth.changePassword('1111', '1111x');
      await CatalogApi(api).products(); // yangi tokenlar ishlaydi
      await auth.changePassword('1111x', '1111');
      await expectLater(auth.changePassword('xato', '2222'), throwsA(isA<ApiException>()));
    });
  });

  group('sotuvchi', skip: server == null ? 'ILGORUZ_API berilmagan' : null, () {
    setUpAll(() => auth.login('900000002', '2222'));

    test('ruxsatlar va o\'z hisobi', () async {
      final user = auth.user!;
      expect(user.isBoss, isFalse);
      expect(user.can(Permission.pos), isTrue);
      expect(user.canShip, isTrue);

      final mine = await DashboardApi(api).mine();
      expect(mine.salesThisMonth, greaterThanOrEqualTo(0));

      if (user.employeeId != null) {
        final me = await StaffApi(api).me();
        expect(me.id, user.employeeId);
        expect((await StaffApi(api).myStatement()).closing, me.balance);
      }
      if (!user.can(Permission.staff)) {
        await expectLater(StaffApi(api).statement(user.employeeId ?? 'x'), throwsA(isA<ApiException>()));
      }
    });

    test('chiqish', () async {
      await auth.logout();
      expect(auth.status, AuthStatus.signedOut);
      expect(await api.hasSavedSession, isFalse);
    });
  });
}
