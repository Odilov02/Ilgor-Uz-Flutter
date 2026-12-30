import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/enums.dart';
import '../../models/lead.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';

/// Ochiq saytdan kelgan murojaatlar.
class LeadsScreen extends StatefulWidget {
  const LeadsScreen({super.key});

  @override
  State<LeadsScreen> createState() => _LeadsScreenState();
}

class _LeadsScreenState extends State<LeadsScreen> {
  final _view = GlobalKey<AsyncViewState<List<Lead>>>();

  LeadsApi get _api => LeadsApi(context.api);

  Future<void> _run(Future<void> Function() action, String success) async {
    if (await runAction(context, action, success: success)) await _view.currentState?.reload();
  }

  Future<void> _editNote(Lead lead) async {
    final controller = TextEditingController(text: lead.note);
    final note = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Izoh'),
        content: TextField(controller: controller, autofocus: true, maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Bekor qilish')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text.trim()), child: const Text('Saqlash')),
        ],
      ),
    );
    if (note != null) await _run(() => _api.setNote(lead.id, note), 'Saqlandi');
  }

  Future<void> _delete(Lead lead) async {
    if (await confirm(context, "${lead.name} murojaati o'chirilsinmi?")) {
      await _run(() => _api.delete(lead.id), "O'chirildi");
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Murojaatlar')),
        body: AsyncView<List<Lead>>(
          key: _view,
          load: () => _api.list(),
          builder: (context, leads) {
            if (leads.isEmpty) return const EmptyState(icon: Icons.mail_outline, text: "Murojaat yo'q");
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: leads.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final lead = leads[index];
                return _LeadCard(
                  lead: lead,
                  onToggle: () => lead.isOpen
                      ? _run(() => _api.setStatus(lead.id, LeadStatus.done), 'Bajarildi deb belgilandi')
                      : _run(() => _api.setStatus(lead.id, LeadStatus.open), 'Yangi holatiga qaytarildi'),
                  onNote: () => _editNote(lead),
                  onDelete: context.user.canDelete ? () => _delete(lead) : null,
                );
              },
            );
          },
        ),
      );
}

class _LeadCard extends StatelessWidget {
  const _LeadCard({required this.lead, required this.onToggle, required this.onNote, required this.onDelete});

  final Lead lead;
  final VoidCallback onToggle;
  final VoidCallback onNote;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(lead.name, style: theme.textTheme.titleMedium)),
                Chip(
                  label: Text(lead.status.label),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: lead.isOpen ? theme.colorScheme.primaryContainer : null,
                ),
                const SizedBox(width: 8),
              ],
            ),
            SelectableText('${formatPhone(lead.phone)} · ${formatDateTime(lead.createdAt)}'),
            if (lead.product.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text('Mahsulot: ${lead.product}')),
            if (lead.message.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 6, right: 8), child: Text(lead.message)),
            if (lead.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6, right: 8),
                child: Text('Izoh: ${lead.note}', style: TextStyle(color: theme.colorScheme.outline)),
              ),
            // tor ekranda tugmalar keyingi qatorga o'tadi
            Wrap(
              children: [
                TextButton.icon(
                  onPressed: onToggle,
                  icon: Icon(lead.isOpen ? Icons.check : Icons.refresh),
                  label: Text(lead.isOpen ? 'Bajarildi' : 'Qayta ochish'),
                ),
                TextButton.icon(onPressed: onNote, icon: const Icon(Icons.edit_outlined), label: const Text('Izoh')),
                if (onDelete != null)
                  IconButton(onPressed: onDelete, icon: const Icon(Icons.delete_outline), tooltip: "O'chirish"),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
