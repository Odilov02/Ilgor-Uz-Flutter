import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../data/api.dart';
import '../../widgets/async_view.dart';
import 'employee_view.dart';

/// Foydalanuvchining o'z ish haqi hisobi (hodim kartochkasi bog'langan bo'lsa).
class MyAccountScreen extends StatelessWidget {
  const MyAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = StaffApi(context.api);
    return Scaffold(
      appBar: AppBar(title: const Text('Mening hisobim')),
      body: AsyncView<EmployeeData>(
        load: () async {
          final (employee, statement) = await (api.me(), api.myStatement()).wait;
          return (employee: employee, statement: statement);
        },
        builder: (context, data) => EmployeeView(data: data),
      ),
    );
  }
}
