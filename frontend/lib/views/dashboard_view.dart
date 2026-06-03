import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import '../controllers/apartment_controller.dart';
import '../controllers/supplier_controller.dart';
import '../controllers/billing_controller.dart';
import '../widgets/app_theme.dart';
import '../widgets/stat_card.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApartmentController>().load();
      context.read<SupplierController>().load();
      context.read<BillingController>().loadBills();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestiune Bloc — Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Delogare',
            onPressed: () async {
              await context.read<AuthController>().logout();
              if (mounted) Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      drawer: const _AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bun venit, Administrator',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primary,
                  ),
            ),
            const SizedBox(height: 8),
            Consumer<BillingController>(
              builder: (_, billing, __) => Text(
                'Luna curenta: ${_monthName(billing.selectedMonth)} ${billing.selectedYear}',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            _StatsGrid(),
          ],
        ),
      ),
    );
  }

  String _monthName(int m) {
    const months = ['', 'Ianuarie', 'Februarie', 'Martie', 'Aprilie', 'Mai', 'Iunie',
      'Iulie', 'August', 'Septembrie', 'Octombrie', 'Noiembrie', 'Decembrie'];
    return months[m];
  }
}

class _StatsGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer3<ApartmentController, SupplierController, BillingController>(
      builder: (_, apts, suppliers, billing, __) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth > 800 ? 4 : 2;
            return GridView.count(
              crossAxisCount: cols,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 2.2,
              children: [
                StatCard(
                  title: 'Apartamente',
                  value: '${apts.apartments.length}',
                  icon: Icons.apartment,
                  color: AppTheme.primary,
                ),
                StatCard(
                  title: 'Furnizori activi',
                  value: '${suppliers.suppliers.where((s) => s.active).length}',
                  icon: Icons.business,
                  color: AppTheme.accent,
                ),
                StatCard(
                  title: 'Platite',
                  value: '${billing.paidCount}',
                  icon: Icons.check_circle_outline,
                  color: AppTheme.success,
                ),
                StatCard(
                  title: 'Neplatite',
                  value: '${billing.unpaidCount}',
                  icon: Icons.warning_amber_outlined,
                  color: AppTheme.danger,
                ),
                StatCard(
                  title: 'Total de incasat',
                  value: '${billing.totalAmount.toStringAsFixed(2)} RON',
                  icon: Icons.account_balance_wallet,
                  color: AppTheme.primary,
                ),
                StatCard(
                  title: 'Incasat',
                  value: '${billing.collectedAmount.toStringAsFixed(2)} RON',
                  icon: Icons.payments_outlined,
                  color: AppTheme.success,
                ),
                StatCard(
                  title: 'Restant',
                  value: '${(billing.totalAmount - billing.collectedAmount).toStringAsFixed(2)} RON',
                  icon: Icons.money_off,
                  color: AppTheme.danger,
                ),
                StatCard(
                  title: 'Furnizori total/luna',
                  value: '${suppliers.totalMonthly.toStringAsFixed(2)} RON',
                  icon: Icons.receipt_long,
                  color: AppTheme.warning,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context)?.settings.name ?? '';
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppTheme.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: const [
                Icon(Icons.apartment, color: Colors.white, size: 36),
                SizedBox(height: 8),
                Text('Gestiune Bloc', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text('Administrator', style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          _DrawerItem(icon: Icons.dashboard, label: 'Dashboard', route: '/dashboard'),
          _DrawerItem(icon: Icons.apartment, label: 'Apartamente', route: '/apartments'),
          _DrawerItem(icon: Icons.business, label: 'Furnizori', route: '/suppliers'),
          _DrawerItem(icon: Icons.receipt_long, label: 'Facturare lunara', route: '/billing'),
          _DrawerItem(icon: Icons.table_chart, label: 'Rapoarte / Export', route: '/reports'),
          const Divider(),
          _DrawerItem(icon: Icons.settings, label: 'Setari', route: '/settings'),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Delogare'),
            onTap: () async {
              await context.read<AuthController>().logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;

  const _DrawerItem({required this.icon, required this.label, required this.route});

  @override
  Widget build(BuildContext context) {
    final current = ModalRoute.of(context)?.settings.name ?? '';
    final selected = current == route;
    return ListTile(
      leading: Icon(icon, color: selected ? AppTheme.primary : null),
      title: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.bold : null, color: selected ? AppTheme.primary : null)),
      selected: selected,
      selectedTileColor: AppTheme.primary.withOpacity(0.08),
      onTap: () {
        Navigator.pop(context);
        if (!selected) Navigator.pushReplacementNamed(context, route);
      },
    );
  }
}
