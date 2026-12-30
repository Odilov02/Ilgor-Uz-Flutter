import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../models/enums.dart';
import '../dashboard/dashboard_screen.dart';
import '../pos/pos_screen.dart';
import '../sales/sales_screen.dart';
import 'menu_screen.dart';

/// Asosiy qobiq: pastki menyu. Bo'limlar foydalanuvchi ruxsatlariga qarab ko'rsatiladi.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.user;
    final tabs = [
      (icon: Icons.home_outlined, label: 'Asosiy', screen: const DashboardScreen()),
      if (user.can(Permission.pos))
        (icon: Icons.point_of_sale_outlined, label: 'Savdo', screen: const PosScreen()),
      if (user.canAny([Permission.sales, Permission.pos, Permission.partners]))
        (icon: Icons.receipt_long_outlined, label: 'Savdolar', screen: const SalesScreen()),
      (icon: Icons.apps_outlined, label: 'Menyu', screen: const MenuScreen()),
    ];

    return Scaffold(
      // har bir bo'lim o'z holatini (aylantirish joyi, savatcha) saqlab qoladi
      body: IndexedStack(index: _index, children: [for (final tab in tabs) tab.screen]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: [
          for (final tab in tabs) NavigationDestination(icon: Icon(tab.icon), label: tab.label),
        ],
      ),
    );
  }
}
