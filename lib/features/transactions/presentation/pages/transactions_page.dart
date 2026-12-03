import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:fintrack/core/utils/formatters.dart';
import 'package:fintrack/core/utils/icons.dart';
import 'package:fintrack/core/widgets/app_error_view.dart';
import 'package:fintrack/core/widgets/empty_state.dart';
import 'package:fintrack/core/widgets/loading_view.dart';
import 'package:fintrack/features/categories/domain/category.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';
import 'package:fintrack/features/transactions/presentation/providers/transaction_providers.dart';

class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  String _query = '';
  String _typeFilter = 'all';
  String? _categoryFilter;
  DateTimeRange? _dateRange;
  String _sort = 'date_desc';

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(transactionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi'),
        actions: [
          IconButton(icon: const Icon(Icons.filter_alt_outlined), onPressed: () => _openFilterSheet(context, txAsync.value ?? [])),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/transactions/new'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari transaksi...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          _buildFilterChips(),
          Expanded(
            child: txAsync.when(
              loading: () => const LoadingView(),
              error: (e, _) => AppErrorView(error: e),
              data: (txs) {
                final filtered = _applyFilters(txs);
                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'Belum ada transaksi',
                    message: _hasActiveFilters
                        ? 'Tidak ada transaksi yang cocok dengan filter.'
                        : 'Mulai catat pemasukan dan pengeluaran Anda.',
                    actionLabel: _hasActiveFilters ? null : 'Tambah Transaksi',
                    onAction: _hasActiveFilters ? null : () => context.push('/transactions/new'),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => _TransactionTile(tx: filtered[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  bool get _hasActiveFilters => _query.isNotEmpty || _typeFilter != 'all' || _categoryFilter != null || _dateRange != null;

  Widget _buildFilterChips() {
    final chips = <Widget>[];
    if (_typeFilter != 'all') {
      chips.add(InputChip(label: Text(_typeFilter == 'income' ? 'Pemasukan' : 'Pengeluaran'), onDeleted: () => setState(() => _typeFilter = 'all')));
    }
    if (_categoryFilter != null) {
      chips.add(InputChip(label: const Text('Kategori'), onDeleted: () => setState(() => _categoryFilter = null)));
    }
    if (_dateRange != null) {
      chips.add(InputChip(label: const Text('Rentang tanggal'), onDeleted: () => setState(() => _dateRange = null)));
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Align(alignment: Alignment.centerLeft, child: Wrap(spacing: 8, children: chips)),
    );
  }

  List<TransactionEntity> _applyFilters(List<TransactionEntity> txs) {
    var list = txs.where((t) {
      if (_query.isNotEmpty) {
        final hay = '${t.title} ${t.note} ${t.category?.name ?? ''}'.toLowerCase();
        if (!hay.contains(_query)) return false;
      }
      if (_typeFilter != 'all' && t.type != _typeFilter) return false;
      if (_categoryFilter != null && t.categoryId != _categoryFilter) return false;
      if (_dateRange != null) {
        final d = DateTime(t.date.year, t.date.month, t.date.day);
        final start = DateTime(_dateRange!.start.year, _dateRange!.start.month, _dateRange!.start.day);
        final end = DateTime(_dateRange!.end.year, _dateRange!.end.month, _dateRange!.end.day);
        if (d.isBefore(start) || d.isAfter(end)) return false;
      }
      return true;
    }).toList();

    list.sort((a, b) {
      switch (_sort) {
        case 'date_asc':
          return a.date.compareTo(b.date);
        case 'amount_desc':
          return b.amount.compareTo(a.amount);
        case 'amount_asc':
          return a.amount.compareTo(b.amount);
        case 'date_desc':
        default:
          return b.date.compareTo(a.date);
      }
    });
    return list;
  }

  Future<void> _openFilterSheet(BuildContext context, List<TransactionEntity> txs) async {
    final categories = <String, Category>{};
    for (final t in txs) {
      if (t.category != null) categories[t.categoryId] = t.category!;
    }
    String tmpType = _typeFilter;
    String? tmpCat = _categoryFilter;
    DateTimeRange? tmpRange = _dateRange;
    String tmpSort = _sort;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Filter & Urutkan', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: tmpType,
                  decoration: const InputDecoration(labelText: 'Jenis'),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('Semua')),
                    DropdownMenuItem(value: 'income', child: Text('Pemasukan')),
                    DropdownMenuItem(value: 'expense', child: Text('Pengeluaran')),
                  ],
                  onChanged: (v) => setModal(() => tmpType = v ?? 'all'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: tmpCat,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    const DropdownMenuItem<String?>(value: null, child: Text('Semua kategori')),
                    ...categories.values.map((c) => DropdownMenuItem<String?>(value: c.id, child: Text(c.name))),
                  ],
                  onChanged: (v) => setModal(() => tmpCat = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: tmpSort,
                  decoration: const InputDecoration(labelText: 'Urutkan'),
                  items: const [
                    DropdownMenuItem(value: 'date_desc', child: Text('Tanggal terbaru')),
                    DropdownMenuItem(value: 'date_asc', child: Text('Tanggal terlama')),
                    DropdownMenuItem(value: 'amount_desc', child: Text('Nominal terbesar')),
                    DropdownMenuItem(value: 'amount_asc', child: Text('Nominal terkecil')),
                  ],
                  onChanged: (v) => setModal(() => tmpSort = v ?? 'date_desc'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.date_range),
                        label: Text(tmpRange == null ? 'Pilih rentang tanggal' : '${Formatters.dateShort(tmpRange!.start)} - ${Formatters.dateShort(tmpRange!.end)}'),
                        onPressed: () async {
                          final picked = await showDateRangePicker(
                            context: ctx,
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                            initialDateRange: tmpRange,
                            locale: const Locale('id', 'ID'),
                          );
                          if (picked != null) setModal(() => tmpRange = picked);
                        },
                      ),
                    ),
                    if (tmpRange != null) IconButton(onPressed: () => setModal(() => tmpRange = null), icon: const Icon(Icons.clear)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      setState(() {
                        _typeFilter = tmpType;
                        _categoryFilter = tmpCat;
                        _dateRange = tmpRange;
                        _sort = tmpSort;
                      });
                      Navigator.pop(ctx);
                    },
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _TransactionTile extends ConsumerWidget {
  final TransactionEntity tx;
  const _TransactionTile({required this.tx});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = tx.type == 'income';
    final color = isIncome ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final cat = tx.category;
    return Card(
      child: ListTile(
        onTap: () => context.push('/transactions/${tx.id}/edit'),
        leading: CircleAvatar(
          backgroundColor: (cat != null ? Color(cat.colorValue) : color).withValues(alpha: 0.15),
          child: Icon(AppIcons.fromKey(cat?.iconKey ?? 'category'), color: cat != null ? Color(cat.colorValue) : color),
        ),
        title: Text(tx.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${cat?.name ?? 'Kategori'} • ${Formatters.date(tx.date)}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${isIncome ? '+' : '-'} ${Formatters.currency(tx.amount)}', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            InkWell(
              onTap: () => _confirmDelete(context, ref),
              child: const Icon(Icons.delete_outline, size: 18),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text('Transaksi "${tx.title}" akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(transactionRepositoryProvider).delete(tx.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi dihapus')));
      }
    }
  }
}
