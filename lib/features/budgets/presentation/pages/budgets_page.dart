import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:fintrack/core/utils/finance_calculator.dart';
import 'package:fintrack/core/utils/formatters.dart';
import 'package:fintrack/core/utils/icons.dart';
import 'package:fintrack/core/widgets/app_error_view.dart';
import 'package:fintrack/core/widgets/empty_state.dart';
import 'package:fintrack/core/widgets/loading_view.dart';
import 'package:fintrack/features/budgets/domain/budget.dart';
import 'package:fintrack/features/budgets/presentation/providers/budget_providers.dart';
import 'package:fintrack/features/categories/presentation/providers/category_providers.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';
import 'package:fintrack/features/transactions/presentation/providers/transaction_providers.dart';

class BudgetsPage extends ConsumerWidget {
  const BudgetsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedBudgetMonthProvider);
    final budgetsAsync = ref.watch(budgetsForMonthProvider);
    final txAsync = ref.watch(transactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anggaran'),
        actions: [
          IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => ref.read(selectedBudgetMonthProvider.notifier).state = DateTime(month.year, month.month - 1)),
          Center(child: Text(Formatters.monthYear(month), style: const TextStyle(fontWeight: FontWeight.w600))),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => ref.read(selectedBudgetMonthProvider.notifier).state = DateTime(month.year, month.month + 1)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBudgetForm(context, ref, month: month),
        child: const Icon(Icons.add),
      ),
      body: budgetsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => AppErrorView(error: e),
        data: (budgets) => txAsync.when(
          loading: () => const LoadingView(),
          error: (e, _) => AppErrorView(error: e),
          data: (txs) {
            if (budgets.isEmpty) {
              return EmptyState(
                icon: Icons.account_balance_wallet_outlined,
                title: 'Belum ada anggaran',
                message: 'Buat anggaran bulanan per kategori untuk memantau pengeluaran Anda.',
                actionLabel: 'Buat Anggaran',
                onAction: () => _showBudgetForm(context, ref, month: month),
              );
            }
            final totalBudget = budgets.fold<double>(0, (s, b) => s + b.amount);
            final totalSpent = budgets.fold<double>(0, (s, b) => s + FinanceCalculator.budgetSpent(b, txs));
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Ringkasan ${Formatters.monthYear(month)}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      _row('Total Anggaran', Formatters.currency(totalBudget)),
                      _row('Total Terpakai', Formatters.currency(totalSpent)),
                      _row('Sisa Anggaran', Formatters.currency((totalBudget - totalSpent).clamp(0, double.infinity)),
                        valueColor: totalSpent > totalBudget ? const Color(0xFFEF4444) : const Color(0xFF10B981)),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                ...budgets.map((b) => _BudgetCard(budget: b, transactions: txs, month: month)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(label)),
        Text(value, style: TextStyle(fontWeight: FontWeight.w600, color: valueColor)),
      ]),
    );
  }

  Future<void> _showBudgetForm(BuildContext context, WidgetRef ref, {required DateTime month, Budget? existing}) async {
    final cats = await ref.read(expenseCategoriesProvider.future);
    final existingIds = (await ref.read(budgetsForMonthProvider.future)).map((b) => b.categoryId).toSet();
    if (!context.mounted) return;
    final available = existing == null ? cats.where((c) => !existingIds.contains(c.id)).toList() : cats.where((c) => c.id == existing.categoryId || !existingIds.contains(c.id)).toList();
    if (available.isEmpty && existing == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua kategori pengeluaran sudah memiliki anggaran bulan ini.')));
      return;
    }
    String? categoryId = existing?.categoryId ?? available.first.id;
    final amountCtrl = TextEditingController(text: existing != null ? existing.amount.toStringAsFixed(0) : '');
    final formKey = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Form(
          key: formKey,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(existing == null ? 'Buat Anggaran' : 'Ubah Anggaran', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: categoryId,
              decoration: const InputDecoration(labelText: 'Kategori Pengeluaran'),
              items: available.map((c) => DropdownMenuItem(value: c.id, child: Row(children: [Icon(AppIcons.fromKey(c.iconKey), size: 20, color: Color(c.colorValue)), const SizedBox(width: 8), Text(c.name)]))).toList(),
              onChanged: existing != null ? null : (v) => categoryId = v,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: amountCtrl,
              decoration: const InputDecoration(labelText: 'Nominal Anggaran (Rp)'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) { final n = double.tryParse(v ?? ''); if (n == null || n <= 0) return 'Nominal harus lebih dari nol'; return null; },
            ),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, child: FilledButton(onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final amount = double.parse(amountCtrl.text);
              final b = Budget(
                id: existing?.id ?? const Uuid().v4(),
                categoryId: categoryId!,
                amount: amount,
                month: month.month,
                year: month.year,
                createdAt: existing?.createdAt ?? DateTime.now(),
              );
              await ref.read(budgetRepositoryProvider).save(b);
              if (ctx.mounted) Navigator.pop(ctx);
            }, child: const Text('Simpan'))),
          ]),
        ),
      ),
    );
  }
}

class _BudgetCard extends ConsumerWidget {
  final Budget budget;
  final List transactions;
  final DateTime month;
  const _BudgetCard({required this.budget, required this.transactions, required this.month});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spent = FinanceCalculator.budgetSpent(budget, transactions.whereType<TransactionEntity>());
    final progress = budget.amount <= 0 ? 0.0 : spent / budget.amount;
    final status = FinanceCalculator.budgetStatus(progress);
    final color = progress > 1 ? const Color(0xFFEF4444) : progress >= 0.8 ? const Color(0xFFF59E0B) : const Color(0xFF10B981);
    final cat = budget.category;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(backgroundColor: Color(cat?.colorValue ?? 0xFF64748B).withValues(alpha: 0.15), child: Icon(AppIcons.fromKey(cat?.iconKey ?? 'category'), color: Color(cat?.colorValue ?? 0xFF64748B))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(cat?.name ?? 'Kategori', style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(status, style: TextStyle(color: color, fontSize: 12)),
            ])),
          ]),
          const SizedBox(height: 12),
          ClipRRect(borderRadius: BorderRadius.circular(4), child: LinearProgressIndicator(value: progress.clamp(0.0, 1.0), minHeight: 10, color: color, backgroundColor: color.withValues(alpha: 0.15))),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text('${Formatters.currency(spent)} / ${Formatters.currency(budget.amount)}', style: Theme.of(context).textTheme.bodySmall)),
            Text('${(progress * 100).clamp(0, 999).toStringAsFixed(0)}%'),
          ]),
          const SizedBox(height: 8),
          Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            TextButton(onPressed: () => _edit(context, ref), child: const Text('Ubah')),
            TextButton(onPressed: () => _delete(context, ref), child: const Text('Hapus')),
          ]),
        ]),
      ),
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    // Find BudgetsPage state by re-invoking the form via a helper approach: call page method through provider context is not easy.
    // Simpler: duplicate small form logic here.
    final amountCtrl = TextEditingController(text: budget.amount.toStringAsFixed(0));
    final formKey = GlobalKey<FormState>();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Form(key: formKey, child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Ubah Anggaran - ${budget.category?.name ?? ''}', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextFormField(controller: amountCtrl, decoration: const InputDecoration(labelText: 'Nominal Anggaran (Rp)'), keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v){ final n=double.tryParse(v??''); if(n==null||n<=0) return 'Nominal harus lebih dari nol'; return null;}),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            await ref.read(budgetRepositoryProvider).save(Budget(id: budget.id, categoryId: budget.categoryId, amount: double.parse(amountCtrl.text), month: budget.month, year: budget.year, createdAt: budget.createdAt, category: budget.category));
            if (ctx.mounted) Navigator.pop(ctx);
          }, child: const Text('Simpan'))),
        ])),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Hapus anggaran?'),
      content: Text('Anggaran untuk ${budget.category?.name ?? 'kategori ini'} akan dihapus.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus'))],
    ));
    if (ok == true) await ref.read(budgetRepositoryProvider).delete(budget.id);
  }
}

