import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import '../camps/camp_detail_screen.dart';
import '../common/notifications_screen.dart';
import '../whatsapp/whatsapp_centre_screen.dart';
import 'donor_donations_screen.dart';
import 'donor_find_requests_screen.dart';
import 'donor_request_detail_screen.dart';

class DonorHomeScreen extends StatelessWidget {
  const DonorHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    final profile = user?.donorProfile;
    if (user == null || profile == null) return const SizedBox.shrink();

    final matchingRequests = state.requests.where((r) {
      if (r.status.isTerminal) return false;
      return profile.bloodGroup.canPotentiallyDonateTo(r.bloodGroup);
    }).toList();

    final upcomingCamps = state.camps
        .where((c) => c.status == CampStatus.upcoming)
        .take(2)
        .toList();

    final myDonations =
        state.donations.where((d) => d.donorId == user.id).toList();
    final hasPendingFollowUp = myDonations.any((d) =>
        d.screening.followUpRequired && !d.screening.donorAcknowledgedFollowUp);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Greeting & Blood Group Hero Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryRed, AppColors.darkRed],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Namaste, ${user.name.split(' ').first}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${user.area}, ${user.city}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      profile.bloodGroup.label,
                      style: const TextStyle(
                        color: AppColors.primaryRed,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Profile Completion: ${profile.profileCompletionPercent}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: profile.profileCompletionPercent / 100,
                          backgroundColor: Colors.white24,
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Availability Toggle Card
        PranaCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          borderColor: profile.isAvailable
              ? AppColors.success.withValues(alpha: 0.4)
              : AppColors.warning.withValues(alpha: 0.4),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: CircleAvatar(
              backgroundColor: profile.isAvailable
                  ? AppColors.successBg
                  : AppColors.warningBg,
              child: Icon(
                profile.isAvailable
                    ? Icons.volunteer_activism_rounded
                    : Icons.pause_circle_outline_rounded,
                color: profile.isAvailable
                    ? AppColors.success
                    : AppColors.warning,
              ),
            ),
            title: Text(
              profile.isAvailable
                  ? state.t('available')
                  : state.t('unavailable'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            subtitle: Text(
              profile.isAvailable
                  ? 'Visible for nearby emergency coordination alerts'
                  : 'Paused — you will not receive new matching alerts',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            value: profile.isAvailable,
            onChanged: (v) {
              state.toggleDonorAvailability(v);
              AppFormatters.showSnack(
                context,
                v
                    ? 'You are now Available for nearby emergency matching.'
                    : 'Availability paused. New matching alerts disabled.',
              );
            },
          ),
        ),

        if (hasPendingFollowUp) ...[
          const SizedBox(height: 12),
          PranaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(
                  body: SafeArea(child: DonorDonationsScreen()),
                ),
              ),
            ),
            backgroundColor: AppColors.warningBg,
            borderColor: AppColors.warning,
            child: Row(
              children: [
                const Icon(Icons.health_and_safety_rounded,
                    color: AppColors.warning),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Confidential Blood Centre Follow-Up',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(color: AppColors.nearBlack),
                      ),
                      const Text(
                        'Tap to review secure instructions inside My Donations.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.darkGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded,
                    color: AppColors.nearBlack),
              ],
            ),
          ),
        ],

        const SizedBox(height: 14),
        // Shortcuts Row (Notifications & WhatsApp)
        Row(
          children: [
            Expanded(
              child: PranaCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_active_outlined,
                        color: AppColors.primaryRed),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notifications',
                              style: Theme.of(context).textTheme.titleSmall),
                          Text('${state.unreadNotificationCount} unread',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: PranaCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const WhatsAppCentreScreen(),
                  ),
                ),
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.chat_outlined,
                        color: AppColors.whatsappGreen),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('WhatsApp Prefs',
                              style: Theme.of(context).textTheme.titleSmall),
                          Text(
                            user.whatsappOptIn ? 'Opted In' : 'Paused',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),
        SectionHeader(
          title: 'Potentially Compatible Nearby Requests',
          subtitle: 'Acceptance = willingness to be contacted only',
          actionLabel: 'View All',
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Find Emergency Requests')),
                body: const DonorFindRequestsScreen(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        if (matchingRequests.isEmpty)
          const PranaCard(
            child: Text(
              'No active potentially compatible emergency requests right now.',
            ),
          )
        else
          for (final req in matchingRequests.take(2)) ...[
            PranaCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => DonorRequestDetailScreen(requestId: req.id),
                ),
              ),
              child: Row(
                children: [
                  BloodGroupBadge(bloodGroup: req.bloodGroup),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${req.unitsRequired}u ${req.component.label} • ${req.hospitalName}',
                                style: Theme.of(context).textTheme.titleSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${req.city} • ${AppFormatters.timeUntil(req.requiredBy)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 6),
                        UrgencyBadge(urgency: req.urgency),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

        const SizedBox(height: 12),
        const SectionHeader(
          title: 'Donation History Summary',
          subtitle: 'Professional review determines final donation readiness',
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Recorded Donations',
                value: '${profile.totalDonations}',
                icon: Icons.favorite_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                label: 'Last Recorded',
                value: profile.lastDonationDate == null
                    ? '—'
                    : '${DateTime.now().difference(profile.lastDonationDate!).inDays}d',
                icon: Icons.calendar_month_rounded,
                color: AppColors.info,
              ),
            ),
          ],
        ),

        const SizedBox(height: 18),
        const SectionHeader(title: 'Upcoming Donation Camps'),
        const SizedBox(height: 10),
        for (final camp in upcomingCamps) ...[
          PranaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => CampDetailScreen(campId: camp.id),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.softRed,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.event_available_rounded,
                      color: AppColors.primaryRed),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(camp.title,
                          style: Theme.of(context).textTheme.titleSmall),
                      Text(
                        '${AppFormatters.formatDate(camp.date)} • ${camp.city} (~${camp.distanceKm.toStringAsFixed(1)} km)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
