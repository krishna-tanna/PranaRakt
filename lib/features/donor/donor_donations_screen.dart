import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../data/mock_data.dart';
import '../../models/screening_model.dart';
import '../../services/app_state.dart';
import 'donor_certificate_sheet.dart';
import 'donor_health_questionnaire_screen.dart';

class DonorDonationsScreen extends StatelessWidget {
  const DonorDonationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    if (user == null) return const SizedBox.shrink();

    final myDonations =
        state.donations.where((d) => d.donorId == user.id).toList();
    final totalCount =
        user.donorProfile?.totalDonations ?? myDonations.length;
    final achievements = MockData.buildAchievements(totalCount);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SafetyDisclaimerBanner(
          text:
              'Professional Review Guidance: Blood-centre physicians determine safe donation intervals & eligibility. A reactive screening status is NEVER automatically a confirmed diagnosis.',
        ),
        const SizedBox(height: 12),
        PranaCard(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const DonorHealthQuestionnaireScreen(),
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
                child: const Icon(Icons.assignment_outlined,
                    color: AppColors.primaryRed),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Self-Reported Health Questionnaire',
                        style: Theme.of(context).textTheme.titleSmall),
                    Text(
                      user.donorProfile?.healthQuestionnaire != null
                          ? 'Updated ${AppFormatters.timeAgo(user.donorProfile!.healthQuestionnaire!.updatedAt)} (for professional review)'
                          : 'Share self-reported wellness info for blood-centre review',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeader(
          title: 'Donation & Confidential Screening Records',
          subtitle: 'Accessible only inside your authenticated PRANARAKT account',
        ),
        const SizedBox(height: 10),
        if (myDonations.isEmpty)
          const EmptyStateView(
            icon: Icons.favorite_border_rounded,
            title: 'No recorded donations yet',
            subtitle: 'Completed donations at authorized blood centres appear here.',
          )
        else
          for (final don in myDonations) ...[
            _DonationRecordCard(record: don),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 12),
        const SectionHeader(
          title: 'Appreciation Badges',
          subtitle: 'Voluntary recognition without competitive pressure',
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: achievements.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.32,
          ),
          itemBuilder: (context, index) {
            final a = achievements[index];
            return PranaCard(
              padding: const EdgeInsets.all(12),
              borderColor: a.unlocked
                  ? AppColors.primaryRed.withValues(alpha: 0.45)
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        a.unlocked
                            ? Icons.workspace_premium_rounded
                            : Icons.lock_outline_rounded,
                        color: a.unlocked
                            ? AppColors.primaryRed
                            : AppColors.mediumGrey,
                      ),
                      const Spacer(),
                      if (a.unlocked)
                        StatusChip.success('Earned')
                      else
                        StatusChip.neutral('${a.milestoneDonations}+'),
                    ],
                  ),
                  const Spacer(),
                  Text(a.title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(
                    a.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _DonationRecordCard extends StatelessWidget {
  const _DonationRecordCard({required this.record});

  final DonationRecord record;

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final s = record.screening;

    return PranaCard(
      borderColor: s.followUpRequired && !s.donorAcknowledgedFollowUp
          ? AppColors.warning
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              BloodGroupBadge(bloodGroup: record.bloodGroup, size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(record.institutionName,
                        style: Theme.of(context).textTheme.titleSmall),
                    Text(
                      '${AppFormatters.formatDate(record.donationDate)} • ${record.componentPrepared.label} • ${record.unitBagCode}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _screeningChip(s.status),
              StatusChip.neutral('Reviewed by ${s.medicalOfficerName}'),
            ],
          ),
          if (s.followUpRequired) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Confidential Authorized Follow-Up Instructions',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      color: AppColors.nearBlack,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    s.followUpInstructions,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Contact Blood Centre: ${record.institutionPhone}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: AppColors.primaryRed,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (!s.donorAcknowledgedFollowUp)
                    ElevatedButton(
                      onPressed: () {
                        state.acknowledgeFollowUp(record.id);
                        AppFormatters.showSnack(
                          context,
                          'Follow-up acknowledgement recorded securely.',
                          isSuccess: true,
                        );
                      },
                      child: const Text('Acknowledge Follow-Up Notice'),
                    )
                  else
                    StatusChip.success('Acknowledged by Donor'),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => DonorCertificateSheet(record: record),
                  );
                },
                icon: const Icon(Icons.verified_outlined, size: 17),
                label: const Text('View Sample Certificate'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _screeningChip(ScreeningStatus status) {
    switch (status) {
      case ScreeningStatus.clearedForRelease:
      case ScreeningStatus.nonReactive:
        return StatusChip.success(status.label);
      case ScreeningStatus.testingPending:
      case ScreeningStatus.underReview:
      case ScreeningStatus.furtherTestingRequired:
        return StatusChip.warning(status.label);
      case ScreeningStatus.reactive:
      case ScreeningStatus.notSuitableForRelease:
        return StatusChip.danger(status.label);
    }
  }
}
