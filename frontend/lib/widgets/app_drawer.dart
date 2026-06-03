import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';
import 'app_theme.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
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
                Text('Gestiune Bloc',
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text('Administrator', style: TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          _DrawerTile(icon: Icons.dashboard, label: 'Dashboard', route: '/dashboard'),
          _DrawerTile(icon: Icons.apartment, label: 'Apartamente', route: '/apartments'),
          _DrawerTile(icon: Icons.business, label: 'Furnizori', route: '/suppliers'),
          _DrawerTile(icon: Icons.receipt_long, label: 'Facturare lunara', route: '/billing'),
          _DrawerTile(icon: Icons.table_chart, label: 'Rapoarte / Export', route: '/reports'),
          const Divider(),
          _DrawerTile(icon: Icons.settings, label: 'Setari', route: '/settings'),
          const Spacer(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.danger),
            title: const Text('Delogare', style: TextStyle(color: AppTheme.danger)),
            onTap: () async {
              await context.read<AuthController>().logout();
              if (context.mounted) Navigator.pushReplacementNamed(context, '/');
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  const _DrawerTile({required this.icon, required this.label, required this.route});

  @override
  Widget build(BuildContext context) {
    final current = ModalRoute.of(context)?.settings.name ?? '';
    final selected = current == route;
    return ListTile(
      leading: Icon(icon, color: selected ? AppTheme.primary : Colors.grey[700]),
      title: Text(label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected ? AppTheme.primary : null,
          )),
      selected: selected,
      selectedTileColor: AppTheme.primary.withOpacity(0.08),
      onTap: () {
        Navigator.pop(context);
        if (!selected) Navigator.pushReplacementNamed(context, route);
      },
    );
  }
}
