import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/staff.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import 'employee_detail_screen.dart';

/// Hodimlar va ularga to'lanishi kerak bo'lgan ish haqi.
class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  final _view = GlobalKey<AsyncViewState<List<Employee>>>();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Hodimlar')),
        body: AsyncView<List<Employee>>(
          key: _view,
          load: StaffApi(context.api).employees,
          builder: (context, employees) {
            if (employees.isEmpty) return const EmptyState(icon: Icons.groups_outlined, text: "Hodim yo'q");
            final toPay = employees.fold<double>(0, (sum, e) => sum + (e.balance > 0 ? e.balance : 0));
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                StatCard(label: "To'lanishi kerak", value: formatMoney(toPay), icon: Icons.groups_outlined),
                const SizedBox(height: 12),
                ListCard(children: [
                  for (final employee in employees)
                    ListTile(
                      title: Text(employee.name),
                      subtitle: Text(
                        [if (employee.position.isNotEmpty) employee.position, employee.payType.label].join(' · '),
                      ),
                      trailing: MoneyText(employee.balance, positive: employee.balance < 0 ? false : null),
                      onTap: () async {
                        await context.push(EmployeeDetailScreen(employeeId: employee.id));
                        await _view.currentState?.reload();
                      },
                    ),
                ]),
              ],
            );
          },
        ),
      );
}
