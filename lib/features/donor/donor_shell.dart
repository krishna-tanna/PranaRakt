import 'package:material_ui/material_ui.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/widgets/role_shell.dart';
import '../camps/camp_discovery_screen.dart';
import '../common/profile_screen.dart';
import 'donor_donations_screen.dart';
import 'donor_find_requests_screen.dart';
import 'donor_home_screen.dart';

class DonorShell extends StatelessWidget {
  const DonorShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      role: UserRole.donor,
      tabs: [
        RoleShellTab(
          label: 'Home',
          icon: Icons.home_outlined,
          selectedIcon: Icons.home_rounded,
          screen: DonorHomeScreen(),
        ),
        RoleShellTab(
          label: 'Find Requests',
          icon: Icons.bloodtype_outlined,
          selectedIcon: Icons.bloodtype_rounded,
          screen: DonorFindRequestsScreen(),
        ),
        RoleShellTab(
          label: 'Camps',
          icon: Icons.event_outlined,
          selectedIcon: Icons.event_available_rounded,
          screen: CampDiscoveryScreen(),
        ),
        RoleShellTab(
          label: 'My Donations',
          icon: Icons.favorite_outline_rounded,
          selectedIcon: Icons.favorite_rounded,
          screen: DonorDonationsScreen(),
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
