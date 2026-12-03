import 'dart:io';

import 'package:csv/csv.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:fintrack/core/utils/finance_calculator.dart';
import 'package:fintrack/core/utils/formatters.dart';
import 'package:fintrack/core/widgets/app_error_view.dart';
import 'package:fintrack/core/widgets/empty_state.dart';
import 'package:fintrack/core/widgets/loading_view.dart';
import 'package:fintrack/core/widgets/section_card.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';
import 'package:fintrack/features/transactions/presentation/providers/transaction_providers.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  String _period = 'monthly'; // daily, weekly, monthly

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(transactionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan'),
        actions: [
          IconButton(icon: const Icon(Icons.download_outlined), tooltip: 'Ekspor CSV', onPressed: () => _exportCsv(txAsync.value ?? [])),
        ],
      ),
      body: txAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => AppErrorView(error: e),
        data: (txs) {
          if (txs.isEmpty) {
            return const EmptyState(icon: Icons.bar_chart_outlined, title: 'Belum ada data', message: 'Tambahkan transaksi untuk melihat laporan keuangan.');
          }
          final filtered = _filterByPeriod(txs);
          final income = FinanceCalculator.totalIncome(filtered);
          final expense = FinanceCalculator.totalExpense(filtered);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'daily', label: Text('Harian')),
                  ButtonSegment(value: 'weekly', label: Text('Mingguan')),
                  ButtonSegment(value: 'monthly', label: Text('Bulanan')),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
              const SizedBox(height: 16),
              _summaryCard(income, expense),
              const SizedBox(height: 16),
              SectionCard(title: 'Pemasukan vs Pengeluaran', child: SizedBox(height: 220, child: _IncomeExpenseChart(transactions: filtered, period: _period))),
              const SizedBox(height: 16),
              SectionCard(title: 'Pengeluaran per Kategori', child: SizedBox(height: 260, child: _CategoryPie(transactions: filtered))),
              const SizedBox(height: 16),
              SectionCard(title: 'Ringkasan Periode', child: _periodSummary(filtered)),
            ],
          );
        },
      ),
    );
  }

  List<TransactionEntity> _filterByPeriod(List<TransactionEntity> txs) {
    final now = DateTime.now();
    return txs.where((t) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      final today = DateTime(now.year, now.month, now.day);
      switch (_period) {
        case 'daily':
          return d == today;
        case 'weekly':
          final start = today.subtract(Duration(days: today.weekday - 1));
          final end = start.add(const Duration(days: 7));
          return !d.isBefore(start) && d.isBefore(end);
        case 'monthly':
        default:
          return t.date.year == now.year && t.date.month == now.month;
      }
    }).toList();
  }

  Widget _summaryCard(double income, double expense) {
    final balance = income - expense;
    return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(children: [
      _row('Total Pemasukan', Formatters.currency(income), const Color(0xFF10B981)),
      const Divider(),
      _row('Total Pengeluaran', Formatters.currency(expense), const Color(0xFFEF4444)),
      const Divider(),
      _row('Selisih', Formatters.currency(balance), balance >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444)),
    ])));
  }

  Widget _row(String label, String value, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [Expanded(child: Text(label)), Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color))]),
  );

  Widget _periodSummary(List<TransactionEntity> txs) {
    if (txs.isEmpty) return const Text('Tidak ada transaksi pada periode ini.');
    final incomeCount = txs.where((t) => t.type == 'income').length;
    final expenseCount = txs.where((t) => t.type == 'expense').length;
    final avgExpense = expenseCount == 0 ? 0.0 : FinanceCalculator.totalExpense(txs) / expenseCount;
    return Column(children: [
      _row('Jumlah Transaksi', '${txs.length}', Theme.of(context).colorScheme.primary),
      _row('Transaksi Pemasukan', '$incomeCount', const Color(0xFF10B981)),
      _row('Transaksi Pengeluaran', '$expenseCount', const Color(0xFFEF4444)),
      _row('Rata-rata Pengeluaran', Formatters.currency(avgExpense), const Color(0xFFF59E0B)),
    ]);
  }

  Future<void> _exportCsv(List<TransactionEntity> txs) async {
    if (txs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak ada transaksi untuk diekspor.')));
      return;
    }
    try {
      final rows = <List<dynamic>>[
        ['ID', 'Judul', 'Nominal', 'Jenis', 'Kategori', 'Tanggal', 'Catatan', 'Dibuat Pada'],
        ...txs.map((t) => [
              t.id,
              t.title,
              t.amount.toStringAsFixed(0),
              t.type == 'income' ? 'Pemasukan' : 'Pengeluaran',
              t.category?.name ?? '-',
              Formatters.csvDate(t.date),
              t.note,
              Formatters.csvDate(t.createdAt),
            ]),
      ];
      final csv = const CsvEncoder().convert(rows);
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/fintrack_transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
      await file.writeAsString(csv);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], text: 'Laporan Transaksi FinTrack'));
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV berhasil diekspor.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal ekspor CSV: $e')));
    }
  }
}

class _IncomeExpenseChart extends StatelessWidget {
  final List<TransactionEntity> transactions;
  final String period;
  const _IncomeExpenseChart({required this.transactions, required this.period});

  @override
  Widget build(BuildContext context) {
    if (transactions.isEmpty) return const Center(child: Text('Tidak ada data pada periode ini.'));
    final groups = <String, Map<String, double>>{};
    for (final t in transactions) {
      String key;
      if (period == 'monthly') {
        key = '${t.date.day}';
      } else if (period == 'weekly') {
        const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
        key = days[t.date.weekday - 1];
      } else {
        key = '${t.date.hour}:00';
      }
      groups.putIfAbsent(key, () => {'income': 0, 'expense': 0});
      groups[key]![t.type] = (groups[key]![t.type] ?? 0) + t.amount;
    }
    final keys = groups.keys.toList();
    if (period == 'monthly') {
      keys.sort((a, b) => int.parse(a).compareTo(int.parse(b)));
    }
    final bars = <BarChartGroupData>[];
    for (var i = 0; i < keys.length; i++) {
      final g = groups[keys[i]]!;
      bars.add(BarChartGroupData(x: i, barRods: [
        BarChartRodData(toY: g['income'] ?? 0, color: const Color(0xFF10B981), width: 10, borderRadius: BorderRadius.circular(2)),
        BarChartRodData(toY: g['expense'] ?? 0, color: const Color(0xFFEF4444), width: 10, borderRadius: BorderRadius.circular(2)),
      ]));
    }
    return BarChart(BarChartData(
      barGroups: bars,
      gridData: const FlGridData(show: true, drawVerticalLine: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 44, getTitlesWidget: (v, _) => Text(Formatters.compactCurrency(v), style: const TextStyle(fontSize: 10)))),
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, _) {
          final i = v.toInt();
          if (i < 0 || i >= keys.length) return const SizedBox.shrink();
          return Padding(padding: const EdgeInsets.only(top: 4), child: Text(keys[i], style: const TextStyle(fontSize: 10)));
        })),
      ),
    ));
  }
}

class _CategoryPie extends StatelessWidget {
  final List<TransactionEntity> transactions;
  const _CategoryPie({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final expenses = transactions.where((t) => t.type == 'expense').toList();
    if (expenses.isEmpty) return const Center(child: Text('Tidak ada pengeluaran pada periode ini.'));
    final byCat = <String, double>{};
    final colors = <String, Color>{};
    final names = <String, String>{};
    for (final t in expenses) {
      byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
      colors[t.categoryId] = Color(t.category?.colorValue ?? 0xFF64748B);
      names[t.categoryId] = t.category?.name ?? 'Lainnya';
    }
    final entries = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (s, e) => s + e.value);
    return Column(
      children: [
        Expanded(
          child: PieChart(PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 30,
            sections: entries.map((e) => PieChartSectionData(
              value: e.value,
              color: colors[e.key],
              title: '${(e.value / total * 100).toStringAsFixed(0)}%',
              titleStyle: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              radius: 50,
            )).toList(),
          )),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, children: entries.take(6).map((e) => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 10, height: 10, color: colors[e.key]),
          const SizedBox(width: 4),
          Text(names[e.key]!, style: const TextStyle(fontSize: 11)),
        ])).toList()),
      ],
    );
  }
}
