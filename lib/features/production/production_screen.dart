import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/enums.dart';
import '../../models/staff.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import 'work_form_screen.dart';

/// Ishlab chiqarish: kim, qachon, nima ish qilgani.
class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

class _ProductionScreenState extends State<ProductionScreen> {
  final _view = GlobalKey<AsyncViewState<List<WorkRecord>>>();

  Future<void> _delete(WorkRecord record) async {
    final sure = await confirm(context, "«${record.description}» yozuvi o'chirilsinmi?");
    if (!sure || !mounted) return;
    final deleted = await runAction(context, () => StaffApi(context.api).deleteWork(record.id), success: "O'chirildi");
    if (deleted) await _view.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ishlab chiqarish')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () async {
        if (await context.push(const WorkFormScreen())) await _view.currentState?.reload();
      },
      icon: const Icon(Icons.add),
      label: const Text('Ish yozish'),
    ),
    body: AsyncView<List<WorkRecord>>(
      key: _view,
      load: StaffApi(context.api).work,
      builder: (context, records) {
        if (records.isEmpty) return const EmptyState(icon: Icons.handyman_outlined, text: "Ish yozuvi yo'q");
        return ListView.separated(
          padding: const EdgeInsets.only(bottom: 88),
          itemCount: records.length + 1,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            if (index == records.length) return PageLimitNote(shown: records.length);
            final record = records[index];
            // mukofot va jarimani faqat boshliq o'chira oladi (server qoidasi)
            final adjustment = record.kind == WorkKind.bonus || record.kind == WorkKind.penalty;
            final user = context.user;
            final deletable = adjustment ? user.isBoss : user.canDelete;
            return ListTile(
              title: Text(record.description, maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                '${record.employeeName} · ${formatDate(record.date)}'
                '${record.kind == WorkKind.piece ? ' · ${formatQuantity(record.quantity)} ta' : ''}',
              ),
              trailing: MoneyText(record.amount, positive: record.amount < 0 ? false : null),
              onLongPress: deletable ? () => _delete(record) : null,
            );
          },
        );
      },
    ),
  );
}
