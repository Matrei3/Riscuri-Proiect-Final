import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import '../../controllers/billing_controller.dart';
import '../../models/monthly_bill.dart';
import '../../widgets/app_theme.dart';
import '../../widgets/app_drawer.dart';
import '../../services/api_service.dart';

const List<String> _monthNames = ['', 'Ianuarie', 'Februarie', 'Martie', 'Aprilie', 'Mai',
  'Iunie', 'Iulie', 'August', 'Septembrie', 'Octombrie', 'Noiembrie', 'Decembrie'];

class ReportsView extends StatefulWidget {
  const ReportsView({super.key});

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<BillingController>().loadBills());
  }

  Future<void> _exportExcel(BillingController billing) async {
    try {
      final bytes = await ApiService.exportExcel(billing.selectedMonth, billing.selectedYear);
      final blob = html.Blob([bytes], 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'intretinere_${billing.selectedYear}_${billing.selectedMonth.toString().padLeft(2, '0')}.xlsx')
        ..click();
      html.Url.revokeObjectUrl(url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Eroare export: $e'), backgroundColor: AppTheme.danger),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rapoarte si Export')),
      drawer: const AppDrawer(),
      body: Consumer<BillingController>(
        builder: (_, billing, __) {
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MonthBar(billing: billing),
                const SizedBox(height: 16),
                _SummaryRow(bills: billing.bills),
                const SizedBox(height: 16),
                Row(children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Incarca'),
                    onPressed: billing.loadBills,
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.download, color: AppTheme.success),
                    label: const Text('Export Excel', style: TextStyle(color: AppTheme.success)),
                    onPressed: billing.bills.isEmpty ? null : () => _exportExcel(billing),
                  ),
                ]),
                const SizedBox(height: 16),
                if (billing.isLoading)
                  const Expanded(child: Center(child: CircularProgressIndicator()))
                else if (billing.bills.isEmpty)
                  const Expanded(child: Center(child: Text('Nu exista facturi pentru luna selectata.',
                      style: TextStyle(color: Colors.grey))))
                else
                  Expanded(child: _ReportTable(bills: billing.bills, billing: billing)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MonthBar extends StatelessWidget {
  final BillingController billing;
  const _MonthBar({required this.billing});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      const Text('Luna: ', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(width: 8),
      DropdownButton<int>(
        value: billing.selectedMonth,
        items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(_monthNames[i + 1]))),
        onChanged: (m) { billing.setMonth(m!, billing.selectedYear); billing.loadBills(); },
      ),
      const SizedBox(width: 12),
      DropdownButton<int>(
        value: billing.selectedYear,
        items: List.generate(5, (i) {
          final y = DateTime.now().year - 2 + i;
          return DropdownMenuItem(value: y, child: Text('$y'));
        }),
        onChanged: (y) { billing.setMonth(billing.selectedMonth, y!); billing.loadBills(); },
      ),
    ]);
  }
}

class _SummaryRow extends StatelessWidget {
  final List<MonthlyBill> bills;
  const _SummaryRow({required this.bills});

  @override
  Widget build(BuildContext context) {
    if (bills.isEmpty) return const SizedBox.shrink();
    final total = bills.fold(0.0, (s, b) => s + b.totalAmount);
    final paid = bills.where((b) => b.paid).fold(0.0, (s, b) => s + b.totalAmount);
    final unpaid = total - paid;
    final paidCount = bills.where((b) => b.paid).length;
    final unpaidCount = bills.where((b) => !b.paid).length;

    return Wrap(spacing: 16, runSpacing: 8, children: [
      _Chip(label: 'Total', value: '${total.toStringAsFixed(2)} RON', color: AppTheme.primary),
      _Chip(label: 'Incasat ($paidCount apt.)', value: '${paid.toStringAsFixed(2)} RON', color: AppTheme.success),
      _Chip(label: 'Restant ($unpaidCount apt.)', value: '${unpaid.toStringAsFixed(2)} RON', color: AppTheme.danger),
    ]);
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _Chip({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 12, color: color)),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ]),
    );
  }
}

class _ReportTable extends StatelessWidget {
  final List<MonthlyBill> bills;
  final BillingController billing;
  const _ReportTable({required this.bills, required this.billing});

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
              DataColumn(label: Text('Apa (RON)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Gaz (RON)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Comune (RON)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('TOTAL (RON)', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Scadenta', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Platit', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: [
              ...bills.map((b) => DataRow(
                color: WidgetStateProperty.resolveWith((_) =>
                    b.paid ? AppTheme.success.withOpacity(0.05) : AppTheme.danger.withOpacity(0.04)),
                cells: [
                  DataCell(Text(b.apartmentNumber ?? '-', style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(b.ownerName ?? '-')),
                  DataCell(Text(b.waterAmount.toStringAsFixed(2))),
                  DataCell(Text(b.gasAmount.toStringAsFixed(2))),
                  DataCell(Text(b.commonAmount.toStringAsFixed(2))),
                  DataCell(Text(b.totalAmount.toStringAsFixed(2), style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(b.dueDate ?? '-')),
                  DataCell(Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: b.paid ? AppTheme.success.withOpacity(0.1) : AppTheme.danger.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(b.paid ? 'PLATIT' : 'NEPLATIT',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: b.paid ? AppTheme.success : AppTheme.danger)),
                  )),
                  DataCell(Switch(
                    value: b.paid,
                    activeColor: AppTheme.success,
                    onChanged: (val) => billing.markPaid(b.id, val),
                  )),
                ],
              )),
              DataRow(
                color: WidgetStateProperty.all(AppTheme.primary.withOpacity(0.08)),
                cells: [
                  const DataCell(Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold))),
                  const DataCell(Text('')),
                  DataCell(Text(bills.fold(0.0, (s, b) => s + b.waterAmount).toStringAsFixed(2),
                      style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(bills.fold(0.0, (s, b) => s + b.gasAmount).toStringAsFixed(2),
                      style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(bills.fold(0.0, (s, b) => s + b.commonAmount).toStringAsFixed(2),
                      style: const TextStyle(fontWeight: FontWeight.bold))),
                  DataCell(Text(bills.fold(0.0, (s, b) => s + b.totalAmount).toStringAsFixed(2),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary))),
                  const DataCell(Text('')),
                  const DataCell(Text('')),
                  const DataCell(Text('')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
