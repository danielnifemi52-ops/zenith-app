import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:zenith/features/auth/welcome_screen.dart';
import 'package:zenith/features/auth/signin_screen.dart';
import 'package:zenith/features/auth/signup_screen.dart';
import 'package:zenith/features/focus/focus_screen.dart';
import 'package:zenith/features/tasks/tasks_screen.dart';
import 'package:zenith/features/habits/habits_screen.dart';
import 'package:zenith/features/notes/notes_screen.dart';
import 'package:zenith/features/notes/note_editor_screen.dart';
import 'package:zenith/features/blocking/blocking_screen.dart';
import 'package:zenith/features/blocking/blocking_permissions_screen.dart';
import 'package:zenith/features/blocking/block_rule_detail_screen.dart';
import 'package:zenith/features/blocking/block_overlay_screen.dart';
import 'package:zenith/features/blocking/blocking_provider.dart';
import 'package:zenith/services/auth_service.dart';
import 'package:zenith/services/offline_sync_service.dart';
import 'package:zenith/core/theme.dart';
import 'package:flutter/material.dart';
import 'dart:io';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final blockingState = ref.watch(blockingProvider);

  return GoRouter(
    initialLocation: '/welcome',
    refreshListenable: authState,
    redirect: (context, state) {
      final session = AuthService.instance.currentSession;
      final isAuth = session != null;
      final isOnAuth = state.matchedLocation == '/welcome' ||
          state.matchedLocation == '/signin' ||
          state.matchedLocation == '/signup';

      if (!isAuth && !isOnAuth) return '/welcome';
      if (isAuth && isOnAuth)  return '/tabs/focus';
      
      // If navigating to blocking, check permissions
      if (isAuth && state.matchedLocation == '/tabs/blocking') {
        final bState = blockingState.valueOrNull;
        if (bState != null) {
          final hasPerms = Platform.isWindows || (bState.hasUsageStats && bState.hasAccessibility);
          if (!hasPerms) return '/blocking/permissions';
        }
      }

      return null;
    },
    routes: [
      GoRoute(path: '/welcome',  builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: '/signin',   builder: (_, __) => const SigninScreen()),
      GoRoute(path: '/signup',   builder: (_, __) => const SignupScreen()),
      GoRoute(path: '/blocking/permissions', builder: (_, __) => const BlockingPermissionsScreen()),
      GoRoute(
        path: '/notes/edit',
        builder: (context, state) => NoteEditorScreen(note: state.extra as Map<String, dynamic>?),
      ),
      GoRoute(
        path: '/blocking/detail',
        builder: (context, state) => BlockRuleDetailScreen(rule: state.extra as Map<String, dynamic>),
      ),
      GoRoute(
        path: '/block-overlay',
        builder: (context, state) {
          final packageName = state.uri.queryParameters['packageName'] ?? '';
          final label = state.uri.queryParameters['label'] ?? '';
          return BlockOverlayScreen(packageName: packageName, label: label);
        },
      ),
      ShellRoute(
        builder: (context, state, child) => _TabShell(child: child),
        routes: [
          GoRoute(path: '/tabs/focus',    builder: (_, __) => const FocusScreen()),
          GoRoute(path: '/tabs/tasks',    builder: (_, __) => const TasksScreen()),
          GoRoute(path: '/tabs/habits',   builder: (_, __) => const HabitsScreen()),
          GoRoute(path: '/tabs/notes',    builder: (_, __) => const NotesScreen()),
          GoRoute(path: '/tabs/blocking', builder: (_, __) => const BlockingScreen()),
        ],
      ),
    ],
  );
});

// A provider that notifies the router when auth state changes
final authStateProvider = Provider<AuthListenable>((ref) {
  return AuthListenable(AuthService.instance.authStateChanges);
});

class AuthListenable extends ChangeNotifier {
  AuthListenable(Stream<dynamic> stream) {
    notifyListeners();
    stream.listen((_) => notifyListeners());
  }
}

// ─── Placeholder scaffold — replaced screen by screen ────────────────────────

class _Placeholder extends StatelessWidget {
  final String title;
  const _Placeholder(this.title);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('$title Screen (Coming Soon)')),
    );
  }
}

// ─── Main Tab Shell ─────────────────────────────────────────────────────────

class _TabShell extends ConsumerWidget {
  final Widget child;
  const _TabShell({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final blockingState = ref.watch(blockingProvider);
    
    int getIndex() {
      if (location.startsWith('/tabs/focus')) return 0;
      if (location.startsWith('/tabs/tasks')) return 1;
      if (location.startsWith('/tabs/habits')) return 2;
      if (location.startsWith('/tabs/notes')) return 3;
      if (location.startsWith('/tabs/blocking')) return 4;
      return 0;
    }

    Widget buildBlockingIcon() {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.block),
          blockingState.when(
            data: (state) {
              final hasPerms = Platform.isWindows || (state.hasUsageStats && state.hasAccessibility);
              final color = !hasPerms ? Colors.red : (state.rules.any((r) => r['is_active']) ? Colors.green : Colors.grey);
              return Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: ZenithColors.card, width: 1.5)),
                ),
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      );
    }

    return Scaffold(
      body: Column(
        children: [
          StreamBuilder<bool>(
            stream: OfflineSyncService.instance.syncStatusStream,
            builder: (context, snapshot) {
              final isSyncing = snapshot.data ?? false;
              if (!isSyncing) return const SizedBox.shrink();
              return Container(
                width: double.infinity,
                color: ZenithColors.accent,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: const Text(
                  'Syncing changes...',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
          StreamBuilder<List<ConnectivityResult>>(
            stream: Connectivity().onConnectivityChanged,
            builder: (context, snapshot) {
              final results = snapshot.data ?? [ConnectivityResult.wifi];
              final isOffline = results.every((r) => r == ConnectivityResult.none);
              
              if (!isOffline) return const SizedBox.shrink();
              
              return Container(
                width: double.infinity,
                color: Colors.redAccent.withOpacity(0.9),
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: const Text(
                  'You\'re offline. Some actions will be queued.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              );
            },
          ),
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: getIndex(),
        onTap: (index) {
          switch (index) {
            case 0: context.go('/tabs/focus'); break;
            case 1: context.go('/tabs/tasks'); break;
            case 2: context.go('/tabs/habits'); break;
            case 3: context.go('/tabs/notes'); break;
            case 4: context.go('/tabs/blocking'); break;
          }
        },
        type: BottomNavigationBarType.fixed,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Focus'),
          const BottomNavigationBarItem(icon: Icon(Icons.check_circle), label: 'Tasks'),
          const BottomNavigationBarItem(icon: Icon(Icons.repeat), label: 'Habits'),
          const BottomNavigationBarItem(icon: Icon(Icons.note), label: 'Notes'),
          BottomNavigationBarItem(icon: buildBlockingIcon(), label: 'Blocking'),
        ],
      ),
    );
  }
}
