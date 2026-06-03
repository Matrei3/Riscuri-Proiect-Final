import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/apartment_controller.dart';
import 'controllers/supplier_controller.dart';
import 'controllers/billing_controller.dart';
import 'controllers/settings_controller.dart';
import 'views/login_view.dart';
import 'views/dashboard_view.dart';
import 'views/apartments/apartments_view.dart';
import 'views/suppliers/suppliers_view.dart';
import 'views/billing/billing_view.dart';
import 'views/reports/reports_view.dart';
import 'views/settings/settings_view.dart';
import 'widgets/app_theme.dart';

void main() {
  runApp(const GestiuneBlocApp());
}

class GestiuneBlocApp extends StatelessWidget {
  const GestiuneBlocApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => ApartmentController()),
        ChangeNotifierProvider(create: (_) => SupplierController()),
        ChangeNotifierProvider(create: (_) => BillingController()),
        ChangeNotifierProvider(create: (_) => SettingsController()),
      ],
      child: MaterialApp(
        title: 'Gestiune Bloc',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        initialRoute: '/',
        onGenerateRoute: (settings) {
          return MaterialPageRoute(
            settings: settings,
            builder: (context) => _AuthGuard(
              route: settings.name ?? '/',
              child: _routeWidget(settings.name ?? '/'),
            ),
          );
        },
      ),
    );
  }

  Widget _routeWidget(String route) {
    switch (route) {
      case '/':
        return const LoginView();
      case '/dashboard':
        return const DashboardView();
      case '/apartments':
        return const ApartmentsView();
      case '/suppliers':
        return const SuppliersView();
      case '/billing':
        return const BillingView();
      case '/reports':
        return const ReportsView();
      case '/settings':
        return const SettingsView();
      default:
        return const LoginView();
    }
  }
}

class _AuthGuard extends StatefulWidget {
  final String route;
  final Widget child;
  const _AuthGuard({required this.route, required this.child});

  @override
  State<_AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<_AuthGuard> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    if (widget.route == '/') {
      setState(() => _checked = true);
      return;
    }
    final auth = context.read<AuthController>();
    await auth.checkAuth();
    if (!auth.isLoggedIn && mounted) {
      Navigator.pushReplacementNamed(context, '/');
    } else {
      setState(() => _checked = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return widget.child;
  }
}
