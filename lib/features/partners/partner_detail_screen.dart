import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../data/api.dart';
import '../../models/partner.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import '../../widgets/statement_list.dart';
import '../pos/pos_screen.dart';
import 'partner_form_screen.dart';
import 'payment_form_screen.dart';

typedef _PartnerData = ({Partner partner, Statement statement});

/// Hamkor sahifasi: qarzi, hisob varaqasi, to'lov va jo'natma kiritish.
class PartnerDetailScreen extends StatefulWidget {
  const PartnerDetailScreen({super.key, required this.partnerId});

  final String partnerId;

  @override
  State<PartnerDetailScreen> createState() => _PartnerDetailScreenState();
}

class _PartnerDetailScreenState extends State<PartnerDetailScreen> {
  final _view = GlobalKey<AsyncViewState<_PartnerData>>();

  Future<_PartnerData> _load() async {
    final api = PartnersApi(context.api);
    final (partner, statement) = await (api.get(widget.partnerId), api.statement(widget.partnerId)).wait;
    return (partner: partner, statement: statement);
  }

  Future<void> _open(Widget screen) async {
    if (await context.push(screen)) await _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => AsyncView<_PartnerData>(
        key: _view,
        load: _load,
        builder: (context, data) {
          final partner = data.partner;
          return Scaffold(
            appBar: AppBar(
              title: Text(partner.name),
              actions: [
                if (context.user.isBoss)
                  IconButton(
                    tooltip: 'Tahrirlash',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _open(PartnerFormScreen(partner: partner)),
                  ),
              ],
            ),
            body: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StatCard(
                  label: partner.debt >= 0 ? 'Bizga qarzi' : "Oldindan to'lagan",
                  value: formatMoney(partner.debt.abs()),
                  icon: Icons.account_balance_outlined,
                  color: partner.debt > 0 ? negativeColor(context) : positiveColor,
                ),
                if (partner.debtLimit > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      'Qarz limiti: ${formatMoney(partner.debtLimit)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => _open(PaymentFormScreen(partner: partner)),
                        icon: const Icon(Icons.payments_outlined),
                        label: const Text("To'lov"),
                      ),
                    ),
                    if (context.user.canShip) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.tonalIcon(
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                          onPressed: () => _open(PosScreen(partner: partner)),
                          icon: const Icon(Icons.local_shipping_outlined),
                          label: const Text("Jo'natma"),
                        ),
                      ),
                    ],
                  ],
                ),
                if (partner.phone.isNotEmpty || partner.address.isNotEmpty || partner.contactPerson.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ListCard(children: [
                    if (partner.contactPerson.isNotEmpty)
                      ListTile(dense: true, leading: const Icon(Icons.person_outline), title: Text(partner.contactPerson)),
                    if (partner.phone.isNotEmpty)
                      ListTile(dense: true, leading: const Icon(Icons.phone_outlined), title: Text(formatPhone(partner.phone))),
                    if (partner.address.isNotEmpty)
                      ListTile(dense: true, leading: const Icon(Icons.place_outlined), title: Text(partner.address)),
                  ]),
                ],
                const SectionTitle('Hisob varaqasi'),
                StatementList(
                  statement: data.statement,
                  increaseLabel: "Jo'natildi",
                  decreaseLabel: "To'landi",
                  balanceLabel: 'Qarz',
                ),
              ],
            ),
          );
        },
      );
}
