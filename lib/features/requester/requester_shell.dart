import 'package:material_ui/material_ui.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/widgets/role_shell.dart';
import '../common/profile_screen.dart';
import 'create_request_screen.dart';
import 'nearby_institutions_screen.dart';
import 'requester_home_screen.dart';
import 'track_requests_screen.dart';

class RequesterShell extends StatelessWidget {
  const RequesterShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      role: UserRole.requester,
      tabs: [
        RoleShellTab(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          screen: RequesterHomeScreen(),
        ),
        RoleShellTab(
          label: 'Create Request',
          icon: Icons.add_circle_outline_rounded,
          selectedIcon: Icons.add_circle_rounded,
          screen: CreateRequestScreen(),
        ),
        RoleShellTab(
          label: 'Track Requests',
          icon: Icons.track_changes_outlined,
          selectedIcon: Icons.track_changes_rounded,
          screen: TrackRequestsScreen(),
        ),
        RoleShellTab(
          label: 'Nearby',
          icon: Icons.local_hospital_outlined,
          selectedIcon: Icons.local_hospital_rounded,
          screen: NearbyInstitutionsScreen(),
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
