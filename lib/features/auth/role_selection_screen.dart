import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/prana_logo.dart';
import '../../services/app_state.dart';
import 'login_screen.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  IconData _iconForRole(UserRole role) {
    switch (role) {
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

  String _demoUserHint(UserRole role) {
    switch (role) {
      case UserRole.donor:
        return 'Aarav Patel (O+, Rajkot)';
      case UserRole.requester:
        return 'Priya Parmar (Rajkot)';
      case UserRole.hospital:
        return 'Saurashtra Jeevan Blood Centre';
      case UserRole.campOrganizer:
        return 'Saurashtra Yuva Seva Mandal';
      case UserRole.admin:
        return 'Raghavendra Desai (Platform Admin)';
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const PranaLogo(size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Choose Your PRANARAKT Role',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(fontSize: 20),
                              ),
                              Text(
                                'Separate workflows & permissions for each role',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const DemoModeBanner(label: 'FRONTEND DEMO AUTHENTICATION'),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              sliver: SliverList.separated(
                itemCount: UserRole.values.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final role = UserRole.values[index];
                  return PranaCard(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LoginScreen(role: role),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: AppColors.softRed,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Icon(
                                _iconForRole(role),
                                color: AppColors.primaryRed,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    role.label,
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    role.description,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.mediumGrey,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Demo: ${_demoUserHint(role)}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelSmall
                                    ?.copyWith(color: AppColors.darkGrey),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () {
                                state.quickDemoSwitchRole(role);
                              },
                              icon: const Icon(Icons.flash_on_rounded, size: 16),
                              label: const Text('Instant Demo'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 10, 20, 24),
                child: SafetyDisclaimerBanner(
                  text: AppStrings.medicalSafetyBanner,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
