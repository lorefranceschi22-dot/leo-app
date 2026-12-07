import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'features/crescita/crescita_screen.dart';
import 'features/diario/diario_screen.dart';
import 'features/export/backup_screen.dart';
import 'features/export/export_screen.dart';
import 'features/home/home_screen.dart';
import 'features/vaccini/vaccini_screen.dart';
import 'features/onboarding/welcome_screen.dart';
import 'features/profilo/child_form.dart';
import 'features/profilo/profilo_screen.dart';
import 'l10n/app_localizations.dart';
import 'state/app_state.dart';

final _rootKey = GlobalKey<NavigatorState>();

/// Navigazione principale: quattro destinazioni in basso (MVP).
/// Agenda e Sviluppo verranno aggiunte quando saranno costruite.
/// Senza bambini salvati si va sempre al benvenuto.
GoRouter buildRouter(AppState state) => GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/home',
  refreshListenable: state.routeStatus,
  redirect: (context, route) {
    if (!state.loaded) return null;
    final atWelcome = route.matchedLocation == '/benvenuto';
    if (!state.hasChildren) return atWelcome ? null : '/benvenuto';
    return atWelcome ? '/home' : null;
  },
  routes: [
    GoRoute(path: '/benvenuto', builder: (_, _) => const WelcomeScreen()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/home', builder: (_, _) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/diario', builder: (_, _) => const DiarioScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/crescita',
              builder: (_, _) => const CrescitaScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/vaccini', builder: (_, _) => const VacciniScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profilo',
              builder: (_, _) => const ProfiloScreen(),
              routes: [
                GoRoute(
                  path: 'nuovo',
                  parentNavigatorKey: _rootKey,
                  builder: (_, _) => const ChildFormScreen(),
                ),
                GoRoute(
                  path: 'esporta',
                  parentNavigatorKey: _rootKey,
                  builder: (_, _) => const ExportScreen(),
                ),
                GoRoute(
                  path: 'backup',
                  parentNavigatorKey: _rootKey,
                  builder: (_, _) => const BackupScreen(),
                ),
                GoRoute(
                  path: 'bambino/:id',
                  parentNavigatorKey: _rootKey,
                  builder: (_, s) =>
                      ChildFormScreen(childId: s.pathParameters['id']),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);

class _Shell extends StatelessWidget {
  const _Shell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l.navHome,
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_note_outlined),
            selectedIcon: const Icon(Icons.event_note_rounded),
            label: l.navDiario,
          ),
          NavigationDestination(
            icon: const Icon(Icons.show_chart_rounded),
            selectedIcon: const Icon(Icons.insights_rounded),
            label: l.navCrescita,
          ),
          NavigationDestination(
            icon: const Icon(Icons.vaccines_outlined),
            selectedIcon: const Icon(Icons.vaccines_rounded),
            label: l.navVaccini,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l.navProfilo,
          ),
        ],
      ),
    );
  }
}
