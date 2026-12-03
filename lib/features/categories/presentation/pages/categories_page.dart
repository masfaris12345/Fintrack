import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:fintrack/core/utils/icons.dart';
import 'package:fintrack/core/widgets/app_error_view.dart';
import 'package:fintrack/core/widgets/loading_view.dart';
import 'package:fintrack/features/categories/domain/category.dart';
import 'package:fintrack/features/categories/presentation/providers/category_providers.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catsAsync = ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Kategori')),
      floatingActionButton: FloatingActionButton(onPressed: () => _showForm(context, ref), child: const Icon(Icons.add)),
      body: catsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => AppErrorView(error: e),
        data: (cats) {
          final income = cats.where((c) => c.type == 'income').toList();
          final expense = cats.where((c) => c.type == 'expense').toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _section(context, 'Pemasukan'),
              ...income.map((c) => _tile(context, ref, c)),
              const SizedBox(height: 16),
              _section(context, 'Pengeluaran'),
              ...expense.map((c) => _tile(context, ref, c)),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  Widget _section(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
  );

  Widget _tile(BuildContext context, WidgetRef ref, Category c) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Color(c.colorValue).withValues(alpha: 0.15), child: Icon(AppIcons.fromKey(c.iconKey), color: Color(c.colorValue))),
        title: Text(c.name),
        subtitle: Text(c.isDefault ? 'Bawaan' : 'Kustom'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(icon: const Icon(Icons.edit_outlined), onPressed: () => _showForm(context, ref, existing: c)),
          IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(context, ref, c)),
        ]),
      ),
    );
  }

  Future<void> _showForm(BuildContext context, WidgetRef ref, {Category? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    String type = existing?.type ?? 'expense';
    String iconKey = existing?.iconKey ?? 'category';
    int colorValue = existing?.colorValue ?? 0xFF64748B;
    final formKey = GlobalKey<FormState>();
    final colors = [0xFFEF4444,0xFFF97316,0xFFF59E0B,0xFF10B981,0xFF14B8A6,0xFF3B82F6,0xFF6366F1,0xFF8B5CF6,0xFFEC4899,0xFF64748B];

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setModal) => Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(ctx).viewInsets.bottom),
        child: Form(key: formKey, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(existing == null ? 'Tambah Kategori' : 'Ubah Kategori', style: Theme.of(ctx).textTheme.titleLarge),
          const SizedBox(height: 16),
          TextFormField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Kategori'), validator: (v) => (v==null||v.trim().isEmpty)?'Nama wajib diisi':null),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(initialValue: type, decoration: const InputDecoration(labelText: 'Jenis'), items: const [DropdownMenuItem(value:'income',child:Text('Pemasukan')), DropdownMenuItem(value:'expense',child:Text('Pengeluaran'))], onChanged: existing?.isDefault == true ? null : (v)=>setModal(()=>type=v??'expense')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(initialValue: iconKey, decoration: const InputDecoration(labelText: 'Ikon'), items: AppIcons.availableKeys.map((k)=>DropdownMenuItem(value:k, child: Row(children:[Icon(AppIcons.fromKey(k)), const SizedBox(width:8), Text(k)]))).toList(), onChanged: (v)=>setModal(()=>iconKey=v??'category')),
          const SizedBox(height: 12),
          const Text('Warna'),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: colors.map((c) => InkWell(onTap: ()=>setModal(()=>colorValue=c), child: CircleAvatar(radius: 16, backgroundColor: Color(c), child: colorValue==c?const Icon(Icons.check, color: Colors.white, size: 16):null))).toList()),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () async {
            if (!formKey.currentState!.validate()) return;
            final cat = Category(id: existing?.id ?? const Uuid().v4(), name: nameCtrl.text.trim(), iconKey: iconKey, colorValue: colorValue, type: type, isDefault: existing?.isDefault ?? false, createdAt: existing?.createdAt ?? DateTime.now());
            await ref.read(categoryRepositoryProvider).save(cat);
            if (ctx.mounted) Navigator.pop(ctx);
          }, child: const Text('Simpan'))),
        ]))),
      )),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Category c) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Hapus kategori?'),
      content: Text('Kategori "${c.name}" akan dihapus.'),
      actions: [TextButton(onPressed: ()=>Navigator.pop(ctx,false), child: const Text('Batal')), FilledButton(onPressed: ()=>Navigator.pop(ctx,true), child: const Text('Hapus'))],
    ));
    if (ok != true) return;
    final err = await ref.read(categoryRepositoryProvider).delete(c.id);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err ?? 'Kategori dihapus')));
    }
  }
}
