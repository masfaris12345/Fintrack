import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fintrack/features/budgets/presentation/pages/budgets_page.dart';
import 'package:fintrack/features/categories/presentation/pages/categories_page.dart';
import 'package:fintrack/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:fintrack/features/reports/presentation/pages/reports_page.dart';
import 'package:fintrack/features/settings/presentation/pages/settings_page.dart';
import 'package:fintrack/features/transactions/presentation/pages/transactions_page.dart';
import 'package:fintrack/features/transactions/presentation/pages/transaction_form_page.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/dashboard',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/dashboard', builder: (c, s) => const DashboardPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/transactions', builder: (c, s) => const TransactionsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/budgets', builder: (c, s) => const BudgetsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/reports', builder: (c, s) => const ReportsPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/settings', builder: (c, s) => const SettingsPage()),
          ]),
        ],
      ),
      GoRoute(
        path: '/transactions/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (c, s) => const TransactionFormPage(),
      ),
      GoRoute(
        path: '/transactions/:id/edit',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (c, s) => TransactionFormPage(transactionId: s.pathParameters['id']),
      ),
      GoRoute(
        path: '/categories',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (c, s) => const CategoriesPage(),
      ),
    ],
  );
}

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const AppShell({super.key, required this.navigationShell});

  void _onTap(int index) {
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard_rounded), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long_rounded), label: 'Transaksi'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet_rounded), label: 'Anggaran'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart_rounded), label: 'Laporan'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings_rounded), label: 'Pengaturan'),
        ],
      ),
    );
  }
}
