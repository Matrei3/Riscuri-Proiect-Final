import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import '../../controllers/billing_controller.dart';
import '../../controllers/apartment_controller.dart';
import '../../models/monthly_bill.dart';
import '../../models/apartment.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/app_drawer.dart';
import '../../services/api_service.dart';

const List<String> _monthNames = ['', 'Ianuarie', 'Februarie', 'Martie', 'Aprilie', 'Mai',
  'Iunie', 'Iulie', 'August', 'Septembrie', 'Octombrie', 'Noiembrie', 'Decembrie'];

class BillingView extends StatefulWidget {
  const BillingView({super.key});

  @override
  State<BillingView> createState() => _BillingViewState();
}

class _BillingViewState extends State<BillingView> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final billing = context.read<BillingController>();
      final apts = context.read<ApartmentController>();
      apts.load();
      billing.loadBills();
      billing.loadGasInvoice();
      billing.loadWaterIndexes(apts.apartments);
    });
  }

  @override
  void dispose() { _tabCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Facturare lunara'),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.water_drop), text: 'Indexuri Apa'),
            Tab(icon: Icon(Icons.local_fire_department), text: 'Factura Gaz'),
            Tab(icon: Icon(Icons.receipt_long), text: 'Facturi Apartamente'),
          ],
        ),
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          _MonthSelector(),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: const [
                _WaterIndexTab(),
                _GasInvoiceTab(),
                _BillsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Consumer<BillingController>(
      builder: (_, billing, __) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          color: Colors.white,
          child: Row(
            children: [
              const Text('Luna: ', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              DropdownButton<int>(
                value: billing.selectedMonth,
                items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(_monthNames[i + 1]))),
                onChanged: (m) => billing.setMonth(m!, billing.selectedYear),
              ),
              const SizedBox(width: 16),
              DropdownButton<int>(
                value: billing.selectedYear,
                items: List.generate(5, (i) {
                  final y = DateTime.now().year - 2 + i;
                  return DropdownMenuItem(value: y, child: Text('$y'));
                }),
                onChanged: (y) => billing.setMonth(billing.selectedMonth, y!),
              ),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Reincarca'),
                onPressed: () {
                  billing.loadBills();
                  billing.loadGasInvoice();
                  billing.loadWaterIndexes([]);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WaterIndexTab extends StatelessWidget {
  const _WaterIndexTab();

  @override
  Widget build(BuildContext context) {
    return Consumer2<BillingController, ApartmentController>(
      builder: (_, billing, apts, __) {
        if (apts.isLoading) return const Center(child: CircularProgressIndicator());
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text('Introduceti indexurile de apa pentru luna selectata.',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            ...apts.apartments.map((apt) => _WaterIndexCard(apt: apt, billing: billing)),
          ],
        );
      },
    );
  }
}

class _WaterIndexCard extends StatefulWidget {
  final Apartment apt;
  final BillingController billing;
  const _WaterIndexCard({required this.apt, required this.billing});

  @override
  State<_WaterIndexCard> createState() => _WaterIndexCardState();
}

class _WaterIndexCardState extends State<_WaterIndexCard> {
  final _prevCtrl = TextEditingController();
  final _currCtrl = TextEditingController();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  void _loadExisting() {
    final wi = widget.billing.waterIndexes.firstWhere(
      (w) => w['apartment_id'] == widget.apt.id,
      orElse: () => {},
    );
    if (wi.isNotEmpty) {
      _prevCtrl.text = '${wi['previous_index'] ?? 0}';
      _currCtrl.text = '${wi['current_index'] ?? 0}';
      _saved = true;
    }
  }

  @override
  void dispose() { _prevCtrl.dispose(); _currCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
            child: Center(child: Text(widget.apt.number, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary))),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(widget.apt.ownerName)),
          const SizedBox(width: 16),
          SizedBox(
            width: 120,
            child: TextField(
              controller: _prevCtrl,
              decoration: const InputDecoration(labelText: 'Index vechi', isDense: true),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: TextField(
              controller: _currCtrl,
              decoration: const InputDecoration(labelText: 'Index nou', isDense: true),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: _saved ? AppTheme.success : AppTheme.primary),
            onPressed: () async {
              final prev = double.tryParse(_prevCtrl.text) ?? 0.0;
              final curr = double.tryParse(_currCtrl.text) ?? 0.0;
              final ok = await widget.billing.saveWaterIndex(widget.apt.id, prev, curr);
              if (ok) setState(() => _saved = true);
            },
            child: Text(_saved ? 'Salvat ✓' : 'Salveaza'),
          ),
        ]),
      ),
    );
  }
}

class _GasInvoiceTab extends StatefulWidget {
  const _GasInvoiceTab();

  @override
  State<_GasInvoiceTab> createState() => _GasInvoiceTabState();
}

class _GasInvoiceTabState extends State<_GasInvoiceTab> {
  final _ctrl = TextEditingController();
  bool _saved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final gi = context.read<BillingController>().gasInvoice;
    if (gi != null && (gi['total_amount'] ?? 0) > 0) {
      _ctrl.text = '${gi['total_amount']}';
      _saved = true;
    }
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Consumer<BillingController>(
      builder: (_, billing, __) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Introduceti valoarea totala a facturii de gaz pentru luna selectata.',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            const Text('Suma va fi impartita in mod egal intre toate apartamentele.',
                style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 24),
            SizedBox(
              width: 300,
              child: TextField(
                controller: _ctrl,
                decoration: const InputDecoration(
                  labelText: 'Valoare factura gaz (RON)',
                  suffixText: 'RON',
                  prefixIcon: Icon(Icons.local_fire_department, color: Colors.orange),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: Text(_saved ? 'Actualizat ✓' : 'Salveaza'),
              style: ElevatedButton.styleFrom(backgroundColor: _saved ? AppTheme.success : AppTheme.primary),
              onPressed: () async {
                final amount = double.tryParse(_ctrl.text) ?? 0.0;
                final ok = await billing.saveGasInvoice(amount);
                if (ok) setState(() => _saved = true);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _BillsTab extends StatelessWidget {
  const _BillsTab();

  @override
  Widget build(BuildContext context) {
    return Consumer<BillingController>(
      builder: (_, billing, __) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.calculate),
                  label: const Text('Genereaza facturi'),
                  onPressed: billing.isLoading ? null : () => billing.generateBills(),
                ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  icon: const Icon(Icons.download, color: AppTheme.success),
                  label: const Text('Export Excel', style: TextStyle(color: AppTheme.success)),
                  onPressed: billing.bills.isEmpty ? null : () async {
                    final bytes = await ApiService.exportExcel(billing.selectedMonth, billing.selectedYear);
                    final blob = html.Blob([bytes], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
                    final url = html.Url.createObjectUrlFromBlob(blob);
                    final anchor = html.AnchorElement(href: url)
                      ..setAttribute('download', 'intretinere_${billing.selectedYear}_${billing.selectedMonth.toString().padLeft(2, '0')}.xlsx')
                      ..click();
                    html.Url.revokeObjectUrl(url);
                  },
                ),
              ]),
              const SizedBox(height: 16),
              if (billing.isLoading)
                const Expanded(child: Center(child: CircularProgressIndicator()))
              else if (billing.bills.isEmpty)
                const Expanded(child: Center(child: Text('Apasati "Genereaza facturi" pentru a crea facturile lunii selectate.',
                    style: TextStyle(color: Colors.grey))))
              else
                Expanded(child: _BillsTable(bills: billing.bills, billing: billing)),
            ],
          ),
        );
      },
    );
  }
}

class _BillsTable extends StatelessWidget {
  final List<MonthlyBill> bills;
  final BillingController billing;
  const _BillsTable({required this.bills, required this.billing});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SingleChildScrollView(
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(AppTheme.primary.withOpacity(0.08)),
            columns: const [
              DataColumn(label: Text('Nr. Apt.', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Proprietar', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Consum Apa\n(m³)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Apa\n(RON)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Gaz\n(RON)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Comune\n(RON)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('TOTAL\n(RON)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Platit', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Data platii', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: bills.map((b) => DataRow(
              color: WidgetStateProperty.resolveWith((states) =>
                  b.paid ? AppTheme.success.withOpacity(0.05) : AppTheme.danger.withOpacity(0.04)),
              cells: [
                DataCell(Text(b.apartmentNumber ?? '-', style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(b.ownerName ?? '-')),
                DataCell(Text(b.waterConsumption.toStringAsFixed(2))),
                DataCell(Text(b.waterAmount.toStringAsFixed(2))),
                DataCell(Text(b.gasAmount.toStringAsFixed(2))),
                DataCell(Text(b.commonAmount.toStringAsFixed(2))),
                DataCell(Text(b.totalAmount.toStringAsFixed(2),
                    style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Switch(
                  value: b.paid,
                  activeColor: AppTheme.success,
                  onChanged: (val) => billing.markPaid(b.id, val),
                )),
                DataCell(Text(b.paidDate ?? '-')),
              ],
            )).toList(),
          ),
        ),
      ),
    );
  }
}
