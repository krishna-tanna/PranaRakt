import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class AdminOverviewScreen extends StatelessWidget {
  const AdminOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);

    final activeRequests =
        state.requests.where((r) => !r.status.isTerminal).length;
    final completedRequests = state.requests
        .where((r) => r.status == RequestStatus.completed)
        .length;
    final pendingHospitals = state.hospitals
        .where((h) =>
            h.institutionProfile?.verificationStatus ==
            VerificationStatus.pending)
        .length;
    final pendingOrganizers = state.users
        .where((u) =>
            u.role == UserRole.campOrganizer &&
            u.organizerProfile?.verificationStatus ==
                VerificationStatus.pending)
        .length;
    final upcomingCamps = state.camps
        .where((c) => c.status == CampStatus.upcoming)
        .length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const DemoModeBanner(label: 'PLATFORM ADMIN GOVERNANCE CONSOLE'),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            StatCard(
              label: 'Total Platform Users',
              value: '${state.users.length}',
              icon: Icons.people_rounded,
            ),
            StatCard(
              label: 'Active Available Donors',
              value: '${state.activeDonors.length}',
              icon: Icons.volunteer_activism_rounded,
              color: AppColors.success,
            ),
            StatCard(
              label: 'Active Requests',
              value: '$activeRequests',
              icon: Icons.emergency_rounded,
              color: AppColors.primaryRed,
            ),
            StatCard(
              label: 'Completed Requests',
              value: '$completedRequests',
              icon: Icons.task_alt_rounded,
              color: AppColors.info,
            ),
            StatCard(
              label: 'Pending Institutions',
              value: '$pendingHospitals',
              icon: Icons.local_hospital_rounded,
              color: AppColors.warning,
            ),
            StatCard(
              label: 'Pending Organizers',
              value: '$pendingOrganizers',
              icon: Icons.campaign_rounded,
              color: AppColors.warning,
            ),
            StatCard(
              label: 'Upcoming Public Camps',
              value: '$upcomingCamps',
              icon: Icons.event_available_rounded,
              color: AppColors.info,
            ),
            StatCard(
              label: 'WhatsApp Messages',
              value: '${state.whatsAppMessages.length}',
              icon: Icons.chat_rounded,
              color: AppColors.whatsappGreen,
            ),
          ],
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'Users by Role'),
        const SizedBox(height: 8),
        PranaCard(
          child: Column(
            children: [
              for (final role in UserRole.values)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(child: Text(role.label)),
                      StatusChip.neutral(
                        '${state.users.where((u) => u.role == role).length}',
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'Recent Platform Activity & Audit Feed'),
        const SizedBox(height: 8),
        for (final log in state.auditLogs.take(5)) ...[
          PranaCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log.action, style: Theme.of(context).textTheme.titleSmall),
                Text(
                  '${log.target} • By ${log.actorName} (${log.actorRole})',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  AppFormatters.timeAgo(log.timestamp),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
