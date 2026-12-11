import 'package:material_ui/material_ui.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/widgets/role_shell.dart';
import 'admin_camps_screen.dart';
import 'admin_institutions_screen.dart';
import 'admin_overview_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_users_screen.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      role: UserRole.admin,
      tabs: [
        RoleShellTab(
          label: 'Overview',
          icon: Icons.analytics_outlined,
          selectedIcon: Icons.analytics_rounded,
          screen: AdminOverviewScreen(),
        ),
        RoleShellTab(
          label: 'Users',
          icon: Icons.people_outline_rounded,
          selectedIcon: Icons.people_rounded,
          screen: AdminUsersScreen(),
        ),
        RoleShellTab(
          label: 'Institutions',
          icon: Icons.local_hospital_outlined,
          selectedIcon: Icons.local_hospital_rounded,
          screen: AdminInstitutionsScreen(),
        ),
        RoleShellTab(
          label: 'Camps',
          icon: Icons.event_note_outlined,
          selectedIcon: Icons.event_note_rounded,
          screen: AdminCampsScreen(),
        ),
        RoleShellTab(
          label: 'Reports',
          icon: Icons.assessment_outlined,
          selectedIcon: Icons.assessment_rounded,
          screen: AdminReportsScreen(),
        ),
      ],
    );
  }
}
