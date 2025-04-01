import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/supabase_client.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/signup_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/transactions/transactions_screen.dart';
import '../../features/transactions/add_edit_transaction_screen.dart';
import '../../features/stats/stats_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/categories/categories_screen.dart';
import '../../features/categories/add_edit_category_screen.dart';
import '../../models/transaction.dart';
import '../../models/category.dart';
import 'bottom_nav_scaffold.dart';

class _AuthNotifier extends ChangeNotifier {
  late final StreamSubscription<AuthState> _sub;

  _AuthNotifier() {
    _sub = supabase.auth.onAuthStateChange.listen((_) {
      Future.microtask(notifyListeners);
    });
  }

  bool get isLoggedIn => supabase.auth.currentSession != null;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final _authNotifier = _AuthNotifier();

final appRouter = GoRouter(
  initialLocation: '/',
  refreshListenable: _authNotifier,
  redirect: (context, state) {
    final loggedIn = _authNotifier.isLoggedIn;
    final path = state.uri.path;
    final isAuth = path == '/login' || path == '/signup';
    if (!loggedIn && !isAuth) return '/login';
    if (loggedIn && isAuth) return '/';
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (_ , _) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (_ , _) => const SignupScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) =>
          BottomNavScaffold(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/', builder: (_ , _) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/transactions',
            builder: (_ , _) => const TransactionsScreen(),
            routes: [
              GoRoute(
                path: 'add',
                builder: (_ , _) => const AddEditTransactionScreen(),
              ),
              GoRoute(
                path: ':id/edit',
                builder: (_, state) => AddEditTransactionScreen(
                  transaction: state.extra as Transaction?,
                ),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/stats', builder: (_ , _) => const StatsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/settings',
            builder: (_ , _) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'categories',
                builder: (_ , _) => const CategoriesScreen(),
                routes: [
                  GoRoute(
                    path: 'add',
                    builder: (_ , _) => const AddEditCategoryScreen(),
                  ),
                  GoRoute(
                    path: ':id/edit',
                    builder: (_, state) => AddEditCategoryScreen(
                      category: state.extra as Category?,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ]),
      ],
    ),
  ],
);
