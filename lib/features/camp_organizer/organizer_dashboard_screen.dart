import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import '../camps/camp_detail_screen.dart';

class OrganizerDashboardScreen extends StatelessWidget {
  const OrganizerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    final org = user?.organizerProfile;
    if (user == null || org == null) return const SizedBox.shrink();

    final isVerified = org.verificationStatus == VerificationStatus.verified;
    final myCamps = state.camps
        .where((c) => c.organizerId == user.id || user.id == 'org-1')
        .toList();
    final totalRegs =
        myCamps.fold<int>(0, (sum, c) => sum + c.registeredCount);
    final totalAttended =
        myCamps.fold<int>(0, (sum, c) => sum + c.attendedCount);
    final totalCap = myCamps.fold<int>(0, (sum, c) => sum + c.capacity);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PranaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.softRed,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(Icons.campaign_rounded,
                        color: AppColors.primaryRed),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(org.organizationName,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(
                          '${org.organizerType.label} • ${user.city}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              isVerified
                  ? StatusChip.success('Verified Organizer')
                  : StatusChip.warning(
                      'Verification ${org.verificationStatus.label}'),
            ],
          ),
        ),
        if (!isVerified) ...[
          const SizedBox(height: 12),
          const SafetyDisclaimerBanner(
            text:
                'Organizer verification pending: You can draft & submit camps for review, but camps require Admin approval before public promotion.',
            isWarning: true,
          ),
        ],
        const SizedBox(height: 12),
        const SafetyDisclaimerBanner(
          text:
              'Safety Requirement: Actual blood collection must be conducted solely by authorized blood centres and qualified medical staff.',
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            StatCard(
              label: 'Managed Camps',
              value: '${myCamps.length}',
              icon: Icons.event_note_rounded,
            ),
            StatCard(
              label: 'Total Registrations',
              value: '$totalRegs',
              icon: Icons.how_to_reg_rounded,
              color: AppColors.info,
            ),
            StatCard(
              label: 'Checked-In Attendance',
              value: '$totalAttended',
              icon: Icons.fact_check_outlined,
              color: AppColors.success,
            ),
            StatCard(
              label: 'Combined Capacity',
              value: '$totalCap',
              icon: Icons.groups_rounded,
              color: AppColors.darkGrey,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'Recent & Upcoming Camps'),
        const SizedBox(height: 10),
        for (final camp in myCamps.take(3)) ...[
          PranaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CampDetailScreen(campId: camp.id),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(camp.title,
                          style: Theme.of(context).textTheme.titleSmall),
                      const SizedBox(height: 2),
                      Text(
                        '${AppFormatters.formatDate(camp.date)} • ${camp.registeredCount}/${camp.capacity} registered',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                StatusChip.neutral(camp.status.label),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
