import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../controllers/supplier_controller.dart';
import '../../models/supplier.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/app_drawer.dart';

class SuppliersView extends StatefulWidget {
  const SuppliersView({super.key});

  @override
  State<SuppliersView> createState() => _SuppliersViewState();
}

class _SuppliersViewState extends State<SuppliersView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<SupplierController>().load());
  }

  void _openForm({Supplier? supplier}) {
    showDialog(context: context, builder: (_) => _SupplierDialog(supplier: supplier));
  }

  void _confirmDelete(Supplier s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirmare stergere'),
        content: Text('Stergeti furnizorul "${s.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anuleaza')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () async {
              Navigator.pop(context);
              await context.read<SupplierController>().delete(s.id);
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
      appBar: AppBar(title: const Text('Furnizori')),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Adauga furnizor'),
        backgroundColor: AppTheme.primary,
      ),
      body: Consumer<SupplierController>(
        builder: (_, ctrl, __) {
          if (ctrl.isLoading) return const Center(child: CircularProgressIndicator());
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.info_outline, color: AppTheme.accent, size: 18),
                  const SizedBox(width: 8),
                  Text('Total cheltuieli comune/luna: ${ctrl.totalMonthly.toStringAsFixed(2)} RON',
                      style: const TextStyle(color: AppTheme.accent, fontWeight: FontWeight.w600)),
                ]),
                const SizedBox(height: 16),
                if (ctrl.suppliers.isEmpty)
                  const Expanded(child: Center(child: Text('Niciun furnizor inregistrat', style: TextStyle(color: Colors.grey, fontSize: 16))))
                else
                  Expanded(
                    child: Card(
                      child: SingleChildScrollView(
                        child: DataTable(
                          headingRowColor: WidgetStateProperty.all(AppTheme.primary.withOpacity(0.08)),
                          columns: const [
                            DataColumn(label: Text('Furnizor', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Tip serviciu', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Suma lunara (RON)', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Activ', style: TextStyle(fontWeight: FontWeight.bold))),
                            DataColumn(label: Text('Actiuni', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                          rows: ctrl.suppliers.map((s) => DataRow(cells: [
                            DataCell(Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                            DataCell(Text(s.serviceType)),
                            DataCell(Text(s.monthlyAmount.toStringAsFixed(2))),
                            DataCell(Icon(s.active ? Icons.check_circle : Icons.cancel,
                                color: s.active ? AppTheme.success : Colors.grey)),
                            DataCell(Row(children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: AppTheme.accent),
                                tooltip: 'Editeaza',
                                onPressed: () => _openForm(supplier: s),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
                                tooltip: 'Sterge',
                                onPressed: () => _confirmDelete(s),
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

class _SupplierDialog extends StatefulWidget {
  final Supplier? supplier;
  const _SupplierDialog({this.supplier});

  @override
  State<_SupplierDialog> createState() => _SupplierDialogState();
}

class _SupplierDialogState extends State<_SupplierDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.supplier?.name ?? '');
  late final TextEditingController _type = TextEditingController(text: widget.supplier?.serviceType ?? '');
  late final TextEditingController _amount = TextEditingController(text: widget.supplier?.monthlyAmount.toString() ?? '');
  late bool _active = widget.supplier?.active ?? true;

  bool get isEdit => widget.supplier != null;

  @override
  void dispose() { _name.dispose(); _type.dispose(); _amount.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final body = {
      'name': _name.text.trim(),
      'service_type': _type.text.trim(),
      'monthly_amount': double.tryParse(_amount.text) ?? 0.0,
      'active': _active,
    };
    final ctrl = context.read<SupplierController>();
    final ok = isEdit ? await ctrl.update(widget.supplier!.id, body) : await ctrl.create(body);
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(isEdit ? 'Editeaza furnizor' : 'Furnizor nou'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Denumire furnizor *'),
              validator: (v) => v == null || v.isEmpty ? 'Obligatoriu' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _type,
              decoration: const InputDecoration(labelText: 'Tip serviciu *', hintText: 'ex: Lift, Salubritate, Femeie serviciu'),
              validator: (v) => v == null || v.isEmpty ? 'Obligatoriu' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              decoration: const InputDecoration(labelText: 'Suma lunara (RON) *', suffixText: 'RON'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              validator: (v) {
                final n = double.tryParse(v ?? '');
                return (n == null || n <= 0) ? 'Suma valida > 0' : null;
              },
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Furnizor activ'),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
              activeColor: AppTheme.primary,
            ),
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anuleaza')),
        ElevatedButton(onPressed: _submit, child: Text(isEdit ? 'Salveaza' : 'Adauga')),
      ],
    );
  }
}
