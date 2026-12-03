import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:fintrack/core/utils/formatters.dart';
import 'package:fintrack/core/utils/icons.dart';
import 'package:fintrack/features/categories/presentation/providers/category_providers.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';
import 'package:fintrack/features/transactions/presentation/providers/transaction_providers.dart';

class TransactionFormPage extends ConsumerStatefulWidget {
  final String? transactionId;
  const TransactionFormPage({super.key, this.transactionId});

  @override
  ConsumerState<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String _type = 'expense';
  String? _categoryId;
  DateTime _date = DateTime.now();
  bool _loading = false;
  bool _initialized = false;
  TransactionEntity? _existing;

  bool get isEdit => widget.transactionId != null;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadExisting() async {
    if (_initialized || !isEdit) return;
    _initialized = true;
    final tx = await ref.read(transactionRepositoryProvider).getById(widget.transactionId!);
    if (tx != null && mounted) {
      setState(() {
        _existing = tx;
        _titleCtrl.text = tx.title;
        _amountCtrl.text = tx.amount.toStringAsFixed(0);
        _noteCtrl.text = tx.note;
        _type = tx.type;
        _categoryId = tx.categoryId;
        _date = tx.date;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isEdit) _loadExisting();
    final categoriesAsync = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Transaksi' : 'Tambah Transaksi')),
      body: categoriesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat kategori: $e')),
        data: (allCategories) {
          final filtered = allCategories.where((c) => c.type == _type).toList();
          if (_categoryId != null && !filtered.any((c) => c.id == _categoryId)) {
            _categoryId = null;
          }
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'expense', label: Text('Pengeluaran'), icon: Icon(Icons.arrow_upward)),
                    ButtonSegment(value: 'income', label: Text('Pemasukan'), icon: Icon(Icons.arrow_downward)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() {
                    _type = s.first;
                    _categoryId = null;
                  }),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Judul', prefixIcon: Icon(Icons.title)),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Judul tidak boleh kosong' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _amountCtrl,
                  decoration: const InputDecoration(labelText: 'Nominal (Rp)', prefixIcon: Icon(Icons.payments_outlined)),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) {
                    final n = double.tryParse((v ?? '').replaceAll('.', '').replaceAll(',', ''));
                    if (n == null || n <= 0) return 'Nominal harus lebih besar dari nol';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: _categoryId,
                  decoration: const InputDecoration(labelText: 'Kategori', prefixIcon: Icon(Icons.category_outlined)),
                  items: filtered.map((c) => DropdownMenuItem(
                    value: c.id,
                    child: Row(children: [
                      Icon(AppIcons.fromKey(c.iconKey), size: 20, color: Color(c.colorValue)),
                      const SizedBox(width: 8),
                      Text(c.name),
                    ]),
                  )).toList(),
                  onChanged: (v) => setState(() => _categoryId = v),
                  validator: (v) => v == null ? 'Kategori wajib dipilih' : null,
                ),
                const SizedBox(height: 16),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(labelText: 'Tanggal', prefixIcon: Icon(Icons.calendar_today_outlined)),
                    child: Text(Formatters.date(_date)),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(labelText: 'Catatan (opsional)', prefixIcon: Icon(Icons.notes_outlined)),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _loading ? null : _save,
                  icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined),
                  label: Text(isEdit ? 'Simpan Perubahan' : 'Simpan Transaksi'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      locale: const Locale('id', 'ID'),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final amount = double.parse(_amountCtrl.text.replaceAll('.', '').replaceAll(',', ''));
      final tx = TransactionEntity(
        id: _existing?.id ?? const Uuid().v4(),
        title: _titleCtrl.text.trim(),
        amount: amount,
        type: _type,
        categoryId: _categoryId!,
        date: DateTime(_date.year, _date.month, _date.day),
        note: _noteCtrl.text.trim(),
        createdAt: _existing?.createdAt ?? DateTime.now(),
      );
      await ref.read(transactionRepositoryProvider).save(tx);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(isEdit ? 'Transaksi diperbarui' : 'Transaksi disimpan')));
        context.pop();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}
