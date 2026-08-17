import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme/aegis_theme.dart';
import 'components/aegis_canvas_background.dart';
import 'views/home_landing_view.dart';
import 'views/connection_dashboard.dart';
import 'views/isp_admin_dashboard.dart';
import 'views/client_history_view.dart';
import 'views/client_tickets_view.dart';
import 'views/about_privacy_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: WifiDiagnosticApp(),
    ),
  );
}

class WifiDiagnosticApp extends StatelessWidget {
  const WifiDiagnosticApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aegis Network Intelligence',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: AegisColors.background,
        cardColor: AegisColors.surfaceCard,
        dividerColor: AegisColors.borderSubtle,
        colorScheme: const ColorScheme.dark(
          primary: AegisColors.cyan,
          surface: AegisColors.surfaceCard,
        ),
      ),
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  // -1: Home Landing Screen, 0: User Console, 1: NOC Console, 2: About & Privacy (Trust Center)
  int _activeConsoleIndex = -1;
  // User Console Sub-tabs: 0: Connection, 1: History, 2: Tickets
  int _userSubTabIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget activeBody;
    if (_activeConsoleIndex == -1) {
      activeBody = HomeLandingView(
        onSelectUserConsole: () => setState(() {
          _activeConsoleIndex = 0;
          _userSubTabIndex = 0;
        }),
        onSelectNocConsole: () => setState(() {
          _activeConsoleIndex = 1;
        }),
        onSelectTrustCenter: () => setState(() {
          _activeConsoleIndex = 2;
        }),
      );
    } else if (_activeConsoleIndex == 0) {
      switch (_userSubTabIndex) {
        case 0:
          activeBody = const ConnectionDashboardView();
          break;
        case 1:
          activeBody = const ClientHistoryView();
          break;
        case 2:
          activeBody = const ClientTicketsView();
          break;
        default:
          activeBody = const ConnectionDashboardView();
      }
    } else if (_activeConsoleIndex == 1) {
      activeBody = const IspAdminDashboardView();
    } else {
      activeBody = AboutPrivacyView(
        onNavigateToDashboard: () => setState(() {
          _activeConsoleIndex = 0;
          _userSubTabIndex = 0;
        }),
      );
    }

    return Scaffold(
      backgroundColor: AegisColors.background,
      body: AegisCanvasBackground(
        child: Column(
          children: [
            // Global Header Shell
            Container(
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: 28),
              decoration: const BoxDecoration(
                color: AegisColors.surfacePrimary,
                border: Border(
                  bottom: BorderSide(color: AegisColors.borderSubtle, width: 1),
                ),
              ),
              child: Row(
                children: [
                  // LEFT: Brand Icon & Home Button
                  InkWell(
                    onTap: () => setState(() => _activeConsoleIndex = -1),
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AegisColors.cyanGlow,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AegisColors.cyan.withValues(alpha: 0.3)),
                            ),
                            child: const Icon(Icons.shield_outlined, color: AegisColors.cyan, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'AEGIS',
                                style: TextStyle(
                                  color: AegisColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              Text(
                                'NETWORK INTELLIGENCE',
                                style: AegisTypography.eyebrow.copyWith(
                                  fontSize: 9,
                                  color: AegisColors.textMuted,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // CENTER: Sub-navigation (Visible in User Console)
                  Expanded(
                    child: Center(
                      child: _activeConsoleIndex == 0
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildNavSubTab(0, 'Connection'),
                                const SizedBox(width: 24),
                                _buildNavSubTab(1, 'History'),
                                const SizedBox(width: 24),
                                _buildNavSubTab(2, 'Tickets'),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),

                  // RIGHT: Console Switcher
                  Row(
                    children: [
                      _buildConsoleTab(-1, 'Home', Icons.grid_view),
                      const SizedBox(width: 8),
                      _buildConsoleTab(0, 'User Console', Icons.person_outline),
                      const SizedBox(width: 8),
                      _buildConsoleTab(1, 'NOC Console', Icons.admin_panel_settings_outlined),
                      const SizedBox(width: 8),
                      _buildConsoleTab(2, 'About', Icons.shield_outlined),
                    ],
                  ),
                ],
              ),
            ),

            // Active Page Body
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.0, 0.05),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey('$_activeConsoleIndex-$_userSubTabIndex'),
                  child: activeBody,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavSubTab(int index, String label) {
    final isSelected = _userSubTabIndex == index;
    return InkWell(
      onTap: () => setState(() => _userSubTabIndex = index),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AegisColors.textPrimary : AegisColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              height: 2,
              width: isSelected ? 20 : 0,
              decoration: BoxDecoration(
                color: AegisColors.cyan,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsoleTab(int index, String label, IconData icon) {
    final isSelected = _activeConsoleIndex == index;
    return InkWell(
      onTap: () => setState(() => _activeConsoleIndex = index),
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AegisColors.surfaceElevated : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AegisColors.borderMedium : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 15,
              color: isSelected ? AegisColors.cyan : AegisColors.textMuted,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? AegisColors.textPrimary : AegisColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
