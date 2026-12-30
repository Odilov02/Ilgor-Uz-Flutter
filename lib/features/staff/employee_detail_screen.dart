import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../data/api.dart';
import '../../widgets/async_view.dart';
import 'employee_view.dart';
import 'payout_form_screen.dart';

class EmployeeDetailScreen extends StatefulWidget {
  const EmployeeDetailScreen({super.key, required this.employeeId});

  final String employeeId;

  @override
  State<EmployeeDetailScreen> createState() => _EmployeeDetailScreenState();
}

class _EmployeeDetailScreenState extends State<EmployeeDetailScreen> {
  final _view = GlobalKey<AsyncViewState<EmployeeData>>();

  Future<EmployeeData> _load() async {
    final api = StaffApi(context.api);
    final (employee, statement) = await (api.employee(widget.employeeId), api.statement(widget.employeeId)).wait;
    return (employee: employee, statement: statement);
  }

  @override
  Widget build(BuildContext context) => AsyncView<EmployeeData>(
        key: _view,
        load: _load,
        builder: (context, data) => Scaffold(
          appBar: AppBar(title: Text(data.employee.name)),
          body: EmployeeView(
            data: data,
            actions: [
              FilledButton.icon(
                onPressed: () async {
                  if (await context.push(PayoutFormScreen(employee: data.employee))) {
                    await _view.currentState?.reload();
                  }
                },
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Pul berish'),
              ),
            ],
          ),
        ),
      );
}
