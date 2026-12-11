import 'package:material_ui/material_ui.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/widgets/role_shell.dart';
import '../common/profile_screen.dart';
import 'create_camp_screen.dart';
import 'my_camps_screen.dart';
import 'organizer_dashboard_screen.dart';
import 'participants_screen.dart';

class OrganizerShell extends StatelessWidget {
  const OrganizerShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      role: UserRole.campOrganizer,
      tabs: [
        RoleShellTab(
          label: 'Dashboard',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          screen: OrganizerDashboardScreen(),
        ),
        RoleShellTab(
          label: 'Create Camp',
          icon: Icons.add_box_outlined,
          selectedIcon: Icons.add_box_rounded,
          screen: CreateCampScreen(),
        ),
        RoleShellTab(
          label: 'My Camps',
          icon: Icons.campaign_outlined,
          selectedIcon: Icons.campaign_rounded,
          screen: MyCampsScreen(),
        ),
        RoleShellTab(
          label: 'Participants',
          icon: Icons.groups_outlined,
          selectedIcon: Icons.groups_rounded,
          screen: ParticipantsScreen(),
        ),
        RoleShellTab(
          label: 'Profile',
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          screen: ProfileScreen(),
        ),
      ],
    );
  }
}
