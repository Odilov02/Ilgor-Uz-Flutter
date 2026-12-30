import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/auth_controller.dart';
import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../models/enums.dart';
import '../../widgets/common.dart';
import '../cashbox/cashbox_screen.dart';
import '../expenses/expenses_screen.dart';
import '../leads/leads_screen.dart';
import '../partners/partners_screen.dart';
import '../production/production_screen.dart';
import '../products/products_screen.dart';
import '../profile/profile_screen.dart';
import '../staff/my_account_screen.dart';
import '../staff/staff_screen.dart';

/// Qolgan bo'limlar ro'yxati.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    if (user == null) return const SizedBox.shrink();

    Widget item(IconData icon, String title, String subtitle, Widget screen) => ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push(screen),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Menyu')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: CircleAvatar(child: Text(user.name.isEmpty ? '?' : user.name[0].toUpperCase())),
              title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${user.roleLabel} · ${formatPhone(user.phone)}'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(const ProfileScreen()),
            ),
          ),
          const SizedBox(height: 16),
          ListCard(
            children: [
              item(Icons.inventory_2_outlined, 'Mahsulotlar', 'Narxlar va ombor qoldig\'i', const ProductsScreen()),
              if (user.can(Permission.partners))
                item(Icons.store_outlined, 'Hamkorlar', "Qarzlar, to'lovlar, jo'natmalar", const PartnersScreen()),
              if (user.can(Permission.cashbox))
                item(
                  Icons.account_balance_wallet_outlined,
                  'Kassa',
                  'Qoldiqlar va pul harakati',
                  const CashboxScreen(),
                ),
              if (user.can(Permission.expenses))
                item(Icons.payments_outlined, 'Xarajatlar', 'Korxona xarajatlari', const ExpensesScreen()),
              if (user.can(Permission.production))
                item(Icons.handyman_outlined, 'Ishlab chiqarish', 'Kunlik ishlar', const ProductionScreen()),
              if (user.can(Permission.staff))
                item(Icons.groups_outlined, 'Hodimlar', 'Ish haqi va hisob-kitob', const StaffScreen()),
              if (user.hasOwnAccount)
                item(Icons.badge_outlined, 'Mening hisobim', 'Ish haqim va to\'lovlar', const MyAccountScreen()),
              if (user.can(Permission.leads))
                item(Icons.mail_outline, 'Murojaatlar', 'Saytdan kelgan so\'rovlar', const LeadsScreen()),
            ],
          ),
        ],
      ),
    );
  }
}
