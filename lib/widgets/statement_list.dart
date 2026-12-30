import 'package:material_ui/material_ui.dart';

import '../core/format.dart';
import '../models/partner.dart';
import 'common.dart';

/// Hisob varaqasi: yakunlar va harakatlar ro'yxati (eng yangisi tepada).
class StatementList extends StatelessWidget {
  const StatementList({
    super.key,
    required this.statement,
    required this.increaseLabel,
    required this.decreaseLabel,
    required this.balanceLabel,
  });

  final Statement statement;
  final String increaseLabel;
  final String decreaseLabel;
  final String balanceLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = statement.rows.reversed.toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StatGrid(
          children: [
            StatCard(label: increaseLabel, value: formatMoney(statement.totalIncrease)),
            StatCard(label: decreaseLabel, value: formatMoney(statement.totalDecrease)),
          ],
        ),
        const SizedBox(height: 12),
        if (rows.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text("Harakat yo'q")),
          )
        else
          ListCard(
            children: [
              for (final row in rows)
                ListTile(
                  dense: true,
                  title: Text(row.title),
                  subtitle: Text('${formatDate(row.date)} · $balanceLabel: ${formatMoney(row.balance)}'),
                  // to'lov — minus bilan; hisoblangan summa manfiy bo'lishi mumkin (jarima) — qizil
                  trailing: row.decrease > 0
                      ? Text('−${formatMoney(row.decrease)}', style: theme.textTheme.bodyMedium)
                      : MoneyText(row.increase, positive: row.increase >= 0, signed: true),
                ),
            ],
          ),
      ],
    );
  }
}
