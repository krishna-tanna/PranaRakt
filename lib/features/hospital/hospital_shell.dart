import 'package:material_ui/material_ui.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/widgets/role_shell.dart';
import 'hospital_camps_screen.dart';
import 'hospital_dashboard_screen.dart';
import 'hospital_inventory_screen.dart';
import 'hospital_requests_screen.dart';
import 'hospital_screening_screen.dart';

class HospitalShell extends StatelessWidget {
  const HospitalShell({super.key});

  @override
  Widget build(BuildContext context) {
    return const RoleShell(
      role: UserRole.hospital,
      tabs: [
        RoleShellTab(
          label: 'Dashboard',
          icon: Icons.dashboard_outlined,
          selectedIcon: Icons.dashboard_rounded,
          screen: HospitalDashboardScreen(),
        ),
        RoleShellTab(
          label: 'Requests',
          icon: Icons.emergency_outlined,
          selectedIcon: Icons.emergency_rounded,
          screen: HospitalRequestsScreen(),
        ),
        RoleShellTab(
          label: 'Inventory',
          icon: Icons.inventory_2_outlined,
          selectedIcon: Icons.inventory_2_rounded,
          screen: HospitalInventoryScreen(),
        ),
        RoleShellTab(
          label: 'Screening',
          icon: Icons.biotech_outlined,
          selectedIcon: Icons.biotech_rounded,
          screen: HospitalScreeningScreen(),
        ),
        RoleShellTab(
          label: 'Camps',
          icon: Icons.event_outlined,
          selectedIcon: Icons.event_available_rounded,
          screen: HospitalCampsScreen(),
        ),
      ],
    );
  }
}
