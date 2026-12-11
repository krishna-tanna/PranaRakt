import 'package:material_ui/material_ui.dart';
import '../../features/common/notifications_screen.dart';
import '../../features/common/profile_screen.dart';
import '../../features/whatsapp/whatsapp_centre_screen.dart';
import '../../services/app_state.dart';
import '../constants/app_colors.dart';
import '../constants/blood_constants.dart';
import 'prana_logo.dart';

class RoleShellTab {
  const RoleShellTab({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.screen,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Widget screen;
}

class RoleShell extends StatefulWidget {
  const RoleShell({
    super.key,
    required this.role,
    required this.tabs,
    this.initialIndex = 0,
  });

  final UserRole role;
  final List<RoleShellTab> tabs;
  final int initialIndex;

  @override
  State<RoleShell> createState() => _RoleShellState();
}

class _RoleShellState extends State<RoleShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void _openDemoRoleSwitcher(BuildContext context) {
    final state = PranaScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Demo Role Switcher (Hackathon Preview)',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Explore all 5 role-based dashboards & permissions cleanly.',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (final r in UserRole.values)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: r == widget.role
                        ? AppColors.primaryRed
                        : AppColors.softRed,
                    child: Icon(
                      _roleIcon(r),
                      size: 19,
                      color: r == widget.role
                          ? AppColors.white
                          : AppColors.primaryRed,
                    ),
                  ),
                  title: Text(r.label),
                  subtitle: Text(
                    r.shortLabel == widget.role.shortLabel
                        ? 'Currently active'
                        : 'Tap to preview ${r.shortLabel} workspace',
                  ),
                  trailing: r == widget.role
                      ? const Icon(Icons.check_circle, color: AppColors.primaryRed)
                      : const Icon(Icons.arrow_forward_ios_rounded, size: 15),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    if (r != widget.role) {
                      state.quickDemoSwitchRole(r);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _roleIcon(UserRole r) {
    switch (r) {
      case UserRole.donor:
        return Icons.volunteer_activism_rounded;
      case UserRole.requester:
        return Icons.emergency_rounded;
      case UserRole.hospital:
        return Icons.local_hospital_rounded;
      case UserRole.campOrganizer:
        return Icons.campaign_rounded;
      case UserRole.admin:
        return Icons.admin_panel_settings_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final unread = state.unreadNotificationCount;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 14,
        title: Row(
          children: [
            const PranaLogo(size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PRANARAKT',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.4,
                    ),
                  ),
                  Text(
                    '${widget.role.shortLabel} • Demo',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.primaryRed,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'WhatsApp Communication Centre',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const WhatsAppCentreScreen(),
                ),
              );
            },
            icon: const Icon(Icons.chat_bubble_outline_rounded),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              backgroundColor: AppColors.primaryRed,
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          IconButton(
            tooltip: 'Switch Demo Role',
            onPressed: () => _openDemoRoleSwitcher(context),
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
          if (widget.role == UserRole.hospital || widget.role == UserRole.admin)
            IconButton(
              tooltip: 'Profile & Settings',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(
                      body: SafeArea(child: ProfileScreen(showBackButton: true)),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.person_outline_rounded),
            ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey('${widget.role.name}-$_index'),
          child: widget.tabs[_index].screen,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          for (final tab in widget.tabs)
            NavigationDestination(
              icon: Icon(tab.icon),
              selectedIcon: Icon(tab.selectedIcon),
              label: tab.label,
            ),
        ],
      ),
    );
  }
}
