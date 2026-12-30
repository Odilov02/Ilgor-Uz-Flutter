import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/partner.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import 'partner_detail_screen.dart';
import 'partner_form_screen.dart';

/// Hamkorlar (ulgurji xaridorlar) va ularning qarzi.
class PartnersScreen extends StatefulWidget {
  const PartnersScreen({super.key});

  @override
  State<PartnersScreen> createState() => _PartnersScreenState();
}

class _PartnersScreenState extends State<PartnersScreen> {
  final _view = GlobalKey<AsyncViewState<List<Partner>>>();

  Future<void> _open(Widget screen) async {
    await context.push(screen);
    // hamkor sahifasida to'lov yoki jo'natma kiritilgan bo'lishi mumkin
    await _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Hamkorlar')),
        floatingActionButton: context.user.isBoss
            ? FloatingActionButton(
                onPressed: () => _open(const PartnerFormScreen()),
                child: const Icon(Icons.add),
              )
            : null,
        body: AsyncView<List<Partner>>(
          key: _view,
          load: PartnersApi(context.api).list,
          builder: (context, partners) {
            if (partners.isEmpty) return const EmptyState(icon: Icons.store_outlined, text: "Hamkor yo'q");
            final totalDebt = partners.fold<double>(0, (sum, p) => sum + (p.debt > 0 ? p.debt : 0));
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              children: [
                StatCard(label: 'Jami qarzdorlik', value: formatMoney(totalDebt), icon: Icons.store_outlined),
                const SizedBox(height: 12),
                ListCard(children: [
                  for (final partner in partners)
                    ListTile(
                      title: Text(partner.name),
                      subtitle: partner.phone.isEmpty ? null : Text(formatPhone(partner.phone)),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          MoneyText(partner.debt, positive: partner.debt > 0 ? false : null),
                          if (partner.isOverLimit)
                            Text(
                              'limitdan oshgan',
                              style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.error),
                            ),
                        ],
                      ),
                      onTap: () => _open(PartnerDetailScreen(partnerId: partner.id)),
                    ),
                ]),
              ],
            );
          },
        ),
      );
}
