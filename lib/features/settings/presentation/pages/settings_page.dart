import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:fintrack/core/constants/app_constants.dart';
import 'package:fintrack/features/settings/presentation/providers/settings_providers.dart';

final _packageInfoProvider = FutureProvider<PackageInfo>((ref) => PackageInfo.fromPlatform());

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeSettingProvider).value ?? ThemeMode.system;
    final currency = ref.watch(currencySettingProvider).value ?? AppConstants.currencyCode;
    final pkg = ref.watch(_packageInfoProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          _section(context, 'Tampilan'),
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: const Text('Mode Tema'),
            subtitle: Text(_themeLabel(themeMode)),
            trailing: DropdownButton<ThemeMode>(
              value: themeMode,
              underline: const SizedBox.shrink(),
              onChanged: (v) { if (v != null) ref.read(settingsControllerProvider).setThemeMode(v); },
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('Sistem')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Terang')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Gelap')),
              ],
            ),
          ),
          const Divider(),
          _section(context, 'Preferensi'),
          ListTile(
            leading: const Icon(Icons.attach_money_outlined),
            title: const Text('Mata Uang'),
            subtitle: Text(currency),
            trailing: DropdownButton<String>(
              value: currency,
              underline: const SizedBox.shrink(),
              onChanged: (v) { if (v != null) ref.read(settingsControllerProvider).setCurrency(v); },
              items: const [
                DropdownMenuItem(value: 'IDR', child: Text('IDR - Rupiah')),
                DropdownMenuItem(value: 'USD', child: Text('USD - Dollar')),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.category_outlined),
            title: const Text('Kelola Kategori'),
            subtitle: const Text('Tambah, ubah, atau hapus kategori'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/categories'),
          ),
          const Divider(),
          _section(context, 'Data'),
          ListTile(
            leading: Icon(Icons.delete_forever_outlined, color: Theme.of(context).colorScheme.error),
            title: Text('Hapus Semua Data', style: TextStyle(color: Theme.of(context).colorScheme.error)),
            subtitle: const Text('Menghapus transaksi, anggaran, dan pengaturan'),
            onTap: () => _confirmClear(context, ref),
          ),
          const Divider(),
          _section(context, 'Tentang'),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('FinTrack'),
            subtitle: const Text('Personal Finance Manager'),
          ),
          ListTile(
            leading: const Icon(Icons.verified_outlined),
            title: const Text('Versi Aplikasi'),
            subtitle: Text(pkg.when(data: (p) => '${p.version}+${p.buildNumber}', loading: () => '...', error: (_, _) => '1.0.0+1')),
          ),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
  );

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'Terang',
    ThemeMode.dark => 'Gelap',
    ThemeMode.system => 'Mengikuti sistem',
  };

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus semua data?'),
        content: const Text('Semua transaksi, anggaran, kategori kustom, dan pengaturan akan dihapus. Tindakan ini tidak dapat dibatalkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(settingsControllerProvider).clearAllData();
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Semua data berhasil dihapus')));
    }
  }
}
