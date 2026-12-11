import 'package:material_ui/material_ui.dart';
import 'core/constants/blood_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/admin/admin_shell.dart';
import 'features/auth/role_selection_screen.dart';
import 'features/camp_organizer/organizer_shell.dart';
import 'features/donor/donor_shell.dart';
import 'features/hospital/hospital_shell.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/onboarding/splash_screen.dart';
import 'features/requester/requester_shell.dart';
import 'services/app_state.dart';

class PranaRaktApp extends StatefulWidget {
  const PranaRaktApp({super.key, this.skipSplash = false});

  final bool skipSplash;

  @override
  State<PranaRaktApp> createState() => _PranaRaktAppState();
}

class _PranaRaktAppState extends State<PranaRaktApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PranaScope(
      appState: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'PRANARAKT',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode:
                _appState.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: _HomeRouter(skipSplash: widget.skipSplash),
          );
        },
      ),
    );
  }
}

class _HomeRouter extends StatefulWidget {
  const _HomeRouter({required this.skipSplash});

  final bool skipSplash;

  @override
  State<_HomeRouter> createState() => _HomeRouterState();
}

class _HomeRouterState extends State<_HomeRouter> {
  late bool _splashDone;
  bool _onboardingDone = false;

  @override
  void initState() {
    super.initState();
    _splashDone = widget.skipSplash;
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;

    Widget child;
    if (user != null) {
      switch (user.role) {
        case UserRole.donor:
          child = const DonorShell(key: ValueKey('shell-donor'));
        case UserRole.requester:
          child = const RequesterShell(key: ValueKey('shell-requester'));
        case UserRole.hospital:
          child = const HospitalShell(key: ValueKey('shell-hospital'));
        case UserRole.campOrganizer:
          child = const OrganizerShell(key: ValueKey('shell-organizer'));
        case UserRole.admin:
          child = const AdminShell(key: ValueKey('shell-admin'));
      }
    } else if (!_splashDone) {
      child = SplashScreen(
        key: const ValueKey('splash'),
        onFinished: () => setState(() => _splashDone = true),
      );
    } else if (!_onboardingDone) {
      child = OnboardingScreen(
        key: const ValueKey('onboarding'),
        onFinished: () => setState(() => _onboardingDone = true),
      );
    } else {
      child = const RoleSelectionScreen(key: ValueKey('role-selection'));
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      child: child,
    );
  }
}
