import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/apartment_controller.dart';
import '../../models/apartment.dart';
import '../../widgets/app_theme.dart';
import '../dashboard_view.dart';

class ApartmentsView extends StatefulWidget {
  const ApartmentsView({super.key});

  @override
  State<ApartmentsView> createState() => _ApartmentsViewState();
}

class _ApartmentsViewState extends State<ApartmentsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ApartmentController>().load();
    });
  }

  void _openForm({Apartment? apt}) {
    showDialog(context: context, builder: (_) => _ApartmentDialog(apartment: apt));
  }

  void _confirmDelete(Apartment apt) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmare stergere'),
        content: Text('Stergeti apartamentul ${apt.number} (${apt.ownerName})?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anul')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ApartmentController>().delete(apt.id);
            },
            child: const Text('Sterge'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Apartamente')),
      drawer: const _AppDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Adauga apartament'),
        backgroundColor: AppTheme.primary,
      ),
      body: Consumer<ApartmentController>(
        builder: (_, ctrl, __) {
          if (ctrl.isLoading) return const Center(child: CircularProgressIndicator());
          if (ctrl.apartments.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.apartment, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Niciun apartament inregistrat', style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${ctrl.apartments.length} apartamente', style: const TextStyle(color: Colors.grey)),
                const SizedBox(height: 16),
                Expanded(
                  child: Card(
                    child: SingleChildScrollView(
                      child: DataTable(
                        headingRowColor: WidgetStateProperty.all(AppTheme.primary.withOpacity(0.08)),
                        columns: const [
                          DataColumn(label: Text('Nr. Apt.', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Proprietar', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Telefon', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Persoane', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Actiuni', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: ctrl.apartments.map((apt) => DataRow(cells: [
                          DataCell(Text(apt.number, style: const TextStyle(fontWeight: FontWeight.bold))),
                          DataCell(Text(apt.ownerName)),
                          DataCell(Text(apt.phone ?? '-')),
                          DataCell(Text(apt.email ?? '-')),
                          DataCell(Text('${apt.personsCount}')),
                          DataCell(Row(children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: AppTheme.accent),
                              tooltip: 'Editeaza',
                              onPressed: () => _openForm(apt: apt),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                              tooltip: 'Sterge',
                              onPressed: () => _confirmDelete(apt),
                            ),
                          ])),
                        ])).toList(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ApartmentDialog extends StatefulWidget {
  final Apartment? apartment;
  const _ApartmentDialog({this.apartment});

  @override
  State<_ApartmentDialog> createState() => _ApartmentDialogState();
}

class _ApartmentDialogState extends State<_ApartmentDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _number = TextEditingController(text: widget.apartment?.number ?? '');
  late final TextEditingController _owner = TextEditingController(text: widget.apartment?.ownerName ?? '');
  late final TextEditingController _phone = TextEditingController(text: widget.apartment?.phone ?? '');
  late final TextEditingController _email = TextEditingController(text: widget.apartment?.email ?? '');
  late final TextEditingController _persons = TextEditingController(text: '${widget.apartment?.personsCount ?? 1}');

  bool get isEdit => widget.apartment != null;

  @override
  void dispose() {
    _number.dispose(); _owner.dispose(); _phone.dispose();
    _email.dispose(); _persons.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final body = {
      'number': _number.text.trim(),
      'owner_name': _owner.text.trim(),
      'phone': _phone.text.trim().isEmpty ? null : _phone.text.trim(),
      'email': _email.text.trim().isEmpty ? null : _email.text.trim(),
      'persons_count': int.tryParse(_persons.text) ?? 1,
    };
    final ctrl = context.read<ApartmentController>();
    final ok = isEdit
        ? await ctrl.update(widget.apartment!.id, body)
        : await ctrl.create(body);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(isEdit ? 'Editeaza apartament' : 'Apartament nou'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _number,
                decoration: const InputDecoration(labelText: 'Numar apartament *'),
                validator: (v) => v == null || v.isEmpty ? 'Obligatoriu' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _owner,
                decoration: const InputDecoration(labelText: 'Proprietar *'),
                validator: (v) => v == null || v.isEmpty ? 'Obligatoriu' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'Telefon'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _persons,
                decoration: const InputDecoration(labelText: 'Nr. persoane *'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return (n == null || n < 1) ? 'Numar valid' : null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anuleaza')),
        Consumer<ApartmentController>(
          builder: (_, ctrl, __) => ElevatedButton(
            onPressed: ctrl.isLoading ? null : _submit,
            child: Text(isEdit ? 'Salveaza' : 'Adauga'),
          ),
        ),
      ],
    );
  }
}

// Reuse drawer from dashboard
class _AppDrawer extends StatelessWidget {
  const _AppDrawer();

  @override
  Widget build(BuildContext context) => const _AppDrawer2();
}

class _AppDrawer2 extends _AppDrawer {
  const _AppDrawer2();

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(children: [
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
        _tile(context, Icons.dashboard, 'Dashboard', '/dashboard'),
        _tile(context, Icons.apartment, 'Apartamente', '/apartments'),
        _tile(context, Icons.business, 'Furnizori', '/suppliers'),
        _tile(context, Icons.receipt_long, 'Facturare lunara', '/billing'),
        _tile(context, Icons.table_chart, 'Rapoarte / Export', '/reports'),
        const Divider(),
        _tile(context, Icons.settings, 'Setari', '/settings'),
      ]),
    );
  }

  Widget _tile(BuildContext ctx, IconData icon, String label, String route) {
    final current = ModalRoute.of(ctx)?.settings.name ?? '';
    final selected = current == route;
    return ListTile(
      leading: Icon(icon, color: selected ? AppTheme.primary : null),
      title: Text(label, style: TextStyle(fontWeight: selected ? FontWeight.bold : null, color: selected ? AppTheme.primary : null)),
      selected: selected,
      selectedTileColor: AppTheme.primary.withOpacity(0.08),
      onTap: () {
        Navigator.pop(ctx);
        if (!selected) Navigator.pushReplacementNamed(ctx, route);
      },
    );
  }
}
