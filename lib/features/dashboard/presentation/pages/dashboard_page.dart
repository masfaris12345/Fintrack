import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:fintrack/core/utils/finance_calculator.dart';
import 'package:fintrack/core/utils/formatters.dart';
import 'package:fintrack/core/utils/icons.dart';
import 'package:fintrack/core/widgets/app_error_view.dart';
import 'package:fintrack/core/widgets/empty_state.dart';
import 'package:fintrack/core/widgets/loading_view.dart';
import 'package:fintrack/core/widgets/section_card.dart';
import 'package:fintrack/features/budgets/domain/budget.dart';
import 'package:fintrack/features/budgets/presentation/providers/budget_providers.dart';
import 'package:fintrack/features/categories/presentation/providers/category_providers.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';
import 'package:fintrack/features/transactions/presentation/providers/transaction_providers.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txAsync = ref.watch(transactionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('FinTrack', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Kelola keuangan Anda', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/transactions/new'),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: txAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => AppErrorView(error: e),
        data: (txs) {
          if (txs.isEmpty) {
            return EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Selamat datang di FinTrack',
              message: 'Belum ada transaksi. Tambahkan transaksi pertama Anda atau isi data contoh untuk melihat dashboard.',
              actionLabel: 'Tambah Transaksi',
              onAction: () => context.push('/transactions/new'),
            )._withDemoButton(context, ref);
          }
          return _DashboardBody(transactions: txs);
        },
      ),
    );
  }
}

extension on Widget {
  Widget _withDemoButton(BuildContext context, WidgetRef ref) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            this,
            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: OutlinedButton.icon(
                onPressed: () => _seedDemoData(ref, context),
                icon: const Icon(Icons.auto_awesome_outlined),
                label: const Text('Isi Data Contoh'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _seedDemoData(WidgetRef ref, BuildContext context) async {
  final txRepo = ref.read(transactionRepositoryProvider);
  final catRepo = ref.read(categoryRepositoryProvider);
  final budgetRepo = ref.read(budgetRepositoryProvider);
  final cats = await catRepo.getAll();
  String? idByName(String name, String type) =>
      cats.where((c) => c.name == name && c.type == type).map((c) => c.id).firstOrNull;
  final now = DateTime.now();
  final uuid = const Uuid();
  final samples = <TransactionEntity>[
    TransactionEntity(id: uuid.v4(), title: 'Gaji Bulanan', amount: 8500000, type: 'income', categoryId: idByName('Gaji', 'income') ?? cats.first.id, date: DateTime(now.year, now.month, 1), note: 'Gaji bulan ini', createdAt: now),
    TransactionEntity(id: uuid.v4(), title: 'Freelance Project', amount: 1500000, type: 'income', categoryId: idByName('Bisnis', 'income') ?? cats.first.id, date: DateTime(now.year, now.month, 5), note: '', createdAt: now),
    TransactionEntity(id: uuid.v4(), title: 'Makan Siang', amount: 45000, type: 'expense', categoryId: idByName('Makanan', 'expense') ?? cats.last.id, date: DateTime(now.year, now.month, 2), note: '', createdAt: now),
    TransactionEntity(id: uuid.v4(), title: 'Belanja Bulanan', amount: 750000, type: 'expense', categoryId: idByName('Belanja', 'expense') ?? cats.last.id, date: DateTime(now.year, now.month, 3), note: 'Supermarket', createdAt: now),
    TransactionEntity(id: uuid.v4(), title: 'Bensin', amount: 200000, type: 'expense', categoryId: idByName('Transportasi', 'expense') ?? cats.last.id, date: DateTime(now.year, now.month, 4), note: '', createdAt: now),
    TransactionEntity(id: uuid.v4(), title: 'Listrik & Internet', amount: 550000, type: 'expense', categoryId: idByName('Tagihan', 'expense') ?? cats.last.id, date: DateTime(now.year, now.month, 5), note: '', createdAt: now),
    TransactionEntity(id: uuid.v4(), title: 'Nonton Bioskop', amount: 120000, type: 'expense', categoryId: idByName('Hiburan', 'expense') ?? cats.last.id, date: DateTime(now.year, now.month, 6), note: '', createdAt: now),
  ];
  for (final t in samples) {
    await txRepo.save(t);
  }
  final foodId = idByName('Makanan', 'expense');
  final transportId = idByName('Transportasi', 'expense');
  if (foodId != null) {
    await budgetRepo.save(Budget(id: uuid.v4(), categoryId: foodId, amount: 1500000, month: now.month, year: now.year, createdAt: now));
  }
  if (transportId != null) {
    await budgetRepo.save(Budget(id: uuid.v4(), categoryId: transportId, amount: 800000, month: now.month, year: now.year, createdAt: now));
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Data contoh berhasil ditambahkan')));
  }
}
class _DashboardBody extends ConsumerWidget {
  final List<TransactionEntity> transactions;
  const _DashboardBody({required this.transactions});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final monthTx = transactions.where((t) => t.date.year == now.year && t.date.month == now.month).toList();
    final income = FinanceCalculator.totalIncome(monthTx);
    final expense = FinanceCalculator.totalExpense(monthTx);
    final balance = FinanceCalculator.balance(transactions);
    final recent = transactions.take(5).toList();
    final budgetsAsync = ref.watch(budgetsForMonthProvider);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        _BalanceCard(balance: balance, income: income, expense: expense),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _StatCard(label: 'Pemasukan', value: income, color: const Color(0xFF10B981), icon: Icons.south_west_rounded)),
            const SizedBox(width: 12),
            Expanded(child: _StatCard(label: 'Pengeluaran', value: expense, color: const Color(0xFFEF4444), icon: Icons.north_east_rounded)),
          ],
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Ringkasan Pengeluaran',
          child: SizedBox(height: 220, child: _ExpenseChart(transactions: monthTx)),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Ringkasan Anggaran',
          trailing: TextButton(onPressed: () => context.go('/budgets'), child: const Text('Lihat semua')),
          child: budgetsAsync.when(
            loading: () => const SizedBox(height: 60, child: Center(child: CircularProgressIndicator())),
            error: (e, _) => Text('Gagal memuat anggaran: $e'),
            data: (budgets) {
              if (budgets.isEmpty) return const Text('Belum ada anggaran bulan ini.');
              return Column(
                children: budgets.take(3).map((b) {
                  final spent = FinanceCalculator.budgetSpent(b, transactions);
                  final progress = (spent / (b.amount <= 0 ? 1 : b.amount)).clamp(0.0, 2.0);
                  final color = progress > 1 ? const Color(0xFFEF4444) : progress >= 0.8 ? const Color(0xFFF59E0B) : const Color(0xFF10B981);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(b.category?.name ?? 'Kategori', style: const TextStyle(fontWeight: FontWeight.w500))),
                            Text('${Formatters.compactCurrency(spent)} / ${Formatters.compactCurrency(b.amount)}', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0), minHeight: 8, color: color, backgroundColor: color.withValues(alpha: 0.15)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        SectionCard(
          title: 'Transaksi Terbaru',
          trailing: TextButton(onPressed: () => context.go('/transactions'), child: const Text('Lihat semua')),
          child: Column(
            children: recent.map((t) {
              final isIncome = t.type == 'income';
              final color = isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444);
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: (Color(t.category?.colorValue ?? 0xFF64748B)).withValues(alpha: 0.15),
                  child: Icon(AppIcons.fromKey(t.category?.iconKey ?? 'category'), color: Color(t.category?.colorValue ?? 0xFF64748B), size: 20),
                ),
                title: Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(Formatters.date(t.date)),
                trailing: Text('${isIncome ? '+' : '-'} ${Formatters.currency(t.amount)}', style: TextStyle(color: color, fontWeight: FontWeight.w600)),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;
  const _BalanceCard({required this.balance, required this.income, required this.expense});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF14213D), Color(0xFF27406D)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Total Saldo', style: TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 8),
          Text(Formatters.currency(balance), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            children: [
              _mini('Pemasukan', income, Icons.south_west_rounded, const Color(0xFF10B981)),
              const SizedBox(width: 24),
              _mini('Pengeluaran', expense, Icons.north_east_rounded, const Color(0xFFEF4444)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _mini(String label, double value, IconData icon, Color color) {
    return Expanded(
      child: Row(
        children: [
          CircleAvatar(radius: 14, backgroundColor: color.withValues(alpha: 0.2), child: Icon(icon, size: 14, color: color)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
              Text(Formatters.compactCurrency(value), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
            ]),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;
  const _StatCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 18, backgroundColor: color.withValues(alpha: 0.12), child: Icon(icon, color: color, size: 18)),
          const SizedBox(height: 12),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          Text(Formatters.compactCurrency(value), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}

class _ExpenseChart extends StatelessWidget {
  final List<TransactionEntity> transactions;
  const _ExpenseChart({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final expenses = transactions.where((t) => t.type == 'expense').toList();
    if (expenses.isEmpty) {
      return const Center(child: Text('Belum ada pengeluaran bulan ini.'));
    }
    final byCat = <String, double>{};
    final colors = <String, Color>{};
    final names = <String, String>{};
    for (final t in expenses) {
      final key = t.categoryId;
      byCat[key] = (byCat[key] ?? 0) + t.amount;
      colors[key] = Color(t.category?.colorValue ?? 0xFF64748B);
      names[key] = t.category?.name ?? 'Lainnya';
    }
    final entries = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (s, e) => s + e.value);
    return Row(
      children: [
        Expanded(
          child: PieChart(PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 36,
            sections: entries.take(5).map((e) {
              final pct = total == 0 ? 0 : (e.value / total * 100);
              return PieChartSectionData(
                value: e.value,
                color: colors[e.key],
                radius: 46,
                title: '${pct.toStringAsFixed(0)}%',
                titleStyle: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              );
            }).toList(),
          )),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: entries.take(5).map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Container(width: 10, height: 10, decoration: BoxDecoration(color: colors[e.key], borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 6),
                Expanded(child: Text(names[e.key]!, style: const TextStyle(fontSize: 12), overflow: TextOverflow.ellipsis)),
              ]),
            )).toList(),
          ),
        ),
      ],
    );
  }
}
