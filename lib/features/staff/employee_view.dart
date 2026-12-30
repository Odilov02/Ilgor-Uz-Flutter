import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import '../../models/partner.dart';
import '../../models/staff.dart';
import '../../widgets/common.dart';
import '../../widgets/statement_list.dart';

typedef EmployeeData = ({Employee employee, Statement statement});

/// Hodim hisobi: balans va hisob varaqasi. Hodimlar bo'limi va «Mening hisobim»da umumiy.
class EmployeeView extends StatelessWidget {
  const EmployeeView({super.key, required this.data, this.actions = const []});

  final EmployeeData data;

  /// Balans ostida ko'rsatiladigan tugmalar.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final employee = data.employee;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StatCard(
          label: employee.balance >= 0 ? "To'lanishi kerak" : 'Hodimning qarzi',
          value: formatMoney(employee.balance.abs()),
          icon: Icons.account_balance_wallet_outlined,
          color: employee.balance >= 0 ? positiveColor : negativeColor(context),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text(
            [
              if (employee.position.isNotEmpty) employee.position,
              employee.payType.label,
              if (employee.payRate > 0) formatMoney(employee.payRate),
            ].join(' · '),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        if (actions.isNotEmpty) ...[const SizedBox(height: 12), ...actions],
        const SectionTitle('Hisob varaqasi'),
        StatementList(
          statement: data.statement,
          increaseLabel: 'Hisoblandi',
          decreaseLabel: "To'landi",
          balanceLabel: 'Qoldiq',
        ),
      ],
    );
  }
}
