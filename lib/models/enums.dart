/// Server bilan kelishilgan sanab o'tilgan qiymatlar. `wire` — JSON dagi nomi, `label` — ekrandagi nomi.
library;

enum AccountType {
  cash('cash', 'Naqd'),
  card('card', 'Karta'),
  bank('bank', 'Hisob raqam');

  const AccountType(this.wire, this.label);
  final String wire;
  final String label;

  static AccountType parse(Object? value) => values.firstWhere((e) => e.wire == value, orElse: () => cash);
  static AccountType? tryParse(Object? value) => value == null ? null : parse(value);
}

enum SaleType {
  retail('retail', 'Chakana'),
  partner('partner', "Jo'natma");

  const SaleType(this.wire, this.label);
  final String wire;
  final String label;

  static SaleType parse(Object? value) => values.firstWhere((e) => e.wire == value, orElse: () => retail);
}

enum PayType {
  piece('piece', 'Ishbay'),
  daily('daily', 'Kunbay'),
  monthly('monthly', 'Oylik');

  const PayType(this.wire, this.label);
  final String wire;
  final String label;

  static PayType parse(Object? value) => values.firstWhere((e) => e.wire == value, orElse: () => piece);
}

enum WorkKind {
  piece('piece', 'Mahsulot tayyorlash'),
  daily('daily', 'Kunbay ish'),
  monthly('monthly', 'Oylik'),
  bonus('bonus', 'Mukofot'),
  penalty('penalty', 'Jarima');

  const WorkKind(this.wire, this.label);
  final String wire;
  final String label;

  static WorkKind parse(Object? value) => values.firstWhere((e) => e.wire == value, orElse: () => daily);
}

enum LeadStatus {
  open('new', 'Yangi'),
  done('done', 'Bajarilgan');

  const LeadStatus(this.wire, this.label);
  final String wire;
  final String label;

  static LeadStatus parse(Object? value) => values.firstWhere((e) => e.wire == value, orElse: () => open);
}

/// Foydalanuvchi ruxsatlari (server `Permission` bayroqlari).
enum Permission {
  dashboard,
  pos,
  sales,
  partners,
  production,
  stock,
  materials,
  staff,
  cashbox,
  expenses,
  draws,
  reports,
  site,
  leads,
  ownRecordsOnly,
  deleteRecords;

  static Set<Permission> parseAll(Object? value) => {
        for (final name in (value as List? ?? const []))
          for (final permission in values)
            if (permission.name == name) permission,
      };
}
