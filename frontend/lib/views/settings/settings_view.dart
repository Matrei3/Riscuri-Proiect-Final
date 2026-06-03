import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/settings_controller.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/app_drawer.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final _formKey = GlobalKey<FormState>();
  final _waterPriceCtrl = TextEditingController();
  final _reminderDaysCtrl = TextEditingController();
  final _dueDayCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<SettingsController>().load();
      _loadValues();
    });
  }

  void _loadValues() {
    final s = context.read<SettingsController>().settings;
    if (s != null && !_initialized) {
      _waterPriceCtrl.text = s.waterPricePerM3.toString();
      _reminderDaysCtrl.text = s.reminderDays.toString();
      _dueDayCtrl.text = s.dueDayOfMonth.toString();
      setState(() => _initialized = true);
    }
  }

  @override
  void dispose() {
    _waterPriceCtrl.dispose();
    _reminderDaysCtrl.dispose();
    _dueDayCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final ctrl = context.read<SettingsController>();
    final ok = await ctrl.update({
      'water_price_per_m3': double.tryParse(_waterPriceCtrl.text),
      'reminder_days': int.tryParse(_reminderDaysCtrl.text),
      'due_day_of_month': int.tryParse(_dueDayCtrl.text),
    });
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Setarile au fost salvate'), backgroundColor: AppTheme.success),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setari')),
      drawer: const AppDrawer(),
      body: Consumer<SettingsController>(
        builder: (_, ctrl, __) {
          if (ctrl.isLoading) return const Center(child: CircularProgressIndicator());
          if (!_initialized && ctrl.settings != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) => _loadValues());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Configurare sistem',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _waterPriceCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Pret apa (RON/m³)',
                              prefixIcon: Icon(Icons.water_drop),
                              suffixText: 'RON/m³',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (v) {
                              final n = double.tryParse(v ?? '');
                              return (n == null || n <= 0) ? 'Valoare valida > 0' : null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _reminderDaysCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Zile pana la reminder email',
                              prefixIcon: Icon(Icons.notifications_active),
                              suffixText: 'zile',
                              helperText: 'Reminder dupa X zile de la scadenta',
                            ),
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              final n = int.tryParse(v ?? '');
                              return (n == null || n < 1) ? 'Minim 1 zi' : null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _dueDayCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Ziua scadentei (din luna)',
                              prefixIcon: Icon(Icons.calendar_today),
                              helperText: 'Ex: 25 = scadenta in ziua 25 a lunii',
                            ),
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              final n = int.tryParse(v ?? '');
                              return (n == null || n < 1 || n > 28) ? 'Intre 1 si 28' : null;
                            },
                          ),
                          const SizedBox(height: 32),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.save),
                              label: const Text('Salveaza setarile'),
                              onPressed: _save,
                            ),
                          ),
                          if (ctrl.error != null) ...[
                            const SizedBox(height: 16),
                            Text(ctrl.error!, style: const TextStyle(color: AppTheme.danger)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
