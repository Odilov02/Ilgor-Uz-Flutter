import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/cash.dart';
import '../../models/enums.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import 'transfer_form_screen.dart';

typedef _CashData = ({CashBalances balances, LedgerPage ledger});

/// Kassa: hisoblar qoldig'i va pul harakati jurnali.
class CashboxScreen extends StatefulWidget {
  const CashboxScreen({super.key});

  @override
  State<CashboxScreen> createState() => _CashboxScreenState();
}

class _CashboxScreenState extends State<CashboxScreen> {
  final _view = GlobalKey<AsyncViewState<_CashData>>();

  Future<_CashData> _load() async {
    final api = CashApi(context.api);
    final (balances, ledger) = await (api.balances(), api.ledger()).wait;
    return (balances: balances, ledger: ledger);
  }

  static IconData _iconOf(AccountType account) => switch (account) {
        AccountType.cash => Icons.payments_outlined,
        AccountType.card => Icons.credit_card,
        AccountType.bank => Icons.account_balance_outlined,
      };

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Kassa')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            if (await context.push(const TransferFormScreen())) await _view.currentState?.reload();
          },
          icon: const Icon(Icons.swap_horiz),
          label: const Text("O'tkazma"),
        ),
        body: AsyncView<_CashData>(
          key: _view,
          load: _load,
          builder: (context, data) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            children: [
              StatCard(
                label: 'Jami pul',
                value: formatMoney(data.balances.total),
                icon: Icons.account_balance_wallet_outlined,
              ),
              const SizedBox(height: 10),
              ListCard(children: [
                for (final balance in data.balances.accounts)
                  ListTile(
                    dense: true,
                    leading: Icon(_iconOf(balance.account)),
                    title: Text(balance.account.label),
                    trailing: MoneyText(balance.balance),
                  ),
              ]),
              const SectionTitle('Pul harakati'),
              if (data.ledger.items.isEmpty)
                const Padding(padding: EdgeInsets.all(24), child: Center(child: Text("Harakat yo'q")))
              else
                ListCard(children: [
                  for (final entry in data.ledger.items)
                    ListTile(
                      dense: true,
                      title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text('${formatDate(entry.date)} · ${entry.account.label}'),
                      trailing: MoneyText(entry.amount, positive: entry.isIncome, signed: true),
                    ),
                ]),
            ],
          ),
        ),
      );
}
