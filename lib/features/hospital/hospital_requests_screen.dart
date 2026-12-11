import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import '../requester/request_detail_tracking_screen.dart';

class HospitalRequestsScreen extends StatelessWidget {
  const HospitalRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    final isVerified = user?.institutionProfile?.verificationStatus ==
        VerificationStatus.verified;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!isVerified)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: SafetyDisclaimerBanner(
              text:
                  'Institution verification pending. Verification & completion confirmations are restricted until Admin approval.',
              isWarning: true,
            ),
          ),
        const SectionHeader(
          title: 'Incoming Emergency Requests',
          subtitle: 'Verify, coordinate willing donors, and log documented closure',
        ),
        const SizedBox(height: 12),
        for (final req in state.requests) ...[
          PranaCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    RequestDetailTrackingScreen(requestId: req.id),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BloodGroupBadge(bloodGroup: req.bloodGroup, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${req.id} • ${req.unitsRequired}u ${req.component.label}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            '${req.hospitalName} • ${req.patientReference}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    UrgencyBadge(urgency: req.urgency),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    StatusChip.neutral(req.status.label),
                    StatusChip.success('${req.acceptedCount} Willing Donors'),
                    if (req.isSuspicious) StatusChip.danger('Flagged'),
                  ],
                ),
                if (!req.status.isTerminal) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      OutlinedButton.icon(
                        onPressed: isVerified
                            ? () {
                                state.updateRequestStatus(
                                  req.id,
                                  RequestStatus.verified,
                                  actorNote:
                                      'Verified by ${user?.institutionProfile?.institutionName}',
                                );
                                AppFormatters.showSnack(
                                  context,
                                  '${req.id} marked Verified.',
                                  isSuccess: true,
                                );
                              }
                            : null,
                        icon: const Icon(Icons.verified_outlined, size: 16),
                        label: const Text('Verify'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          AppFormatters.showSnack(
                            context,
                            'Simulated contact initiated with ${req.requesterName} (${req.contactPhone}).',
                          );
                        },
                        icon: const Icon(Icons.call_outlined, size: 16),
                        label: const Text('Contact Requester'),
                      ),
                      ElevatedButton(
                        onPressed: isVerified
                            ? () async {
                                final ok = await showConfirmDialog(
                                  context,
                                  title: 'Confirm Documented Completion?',
                                  message:
                                      'Confirm completion ONLY after institutional documentation, donor screening, and cross-matching records are completed.',
                                  confirmLabel: 'Confirm Completed',
                                );
                                if (ok && context.mounted) {
                                  state.updateRequestStatus(
                                    req.id,
                                    RequestStatus.completed,
                                    actorNote:
                                        'Completed with institutional documentation',
                                  );
                                  AppFormatters.showSnack(
                                    context,
                                    '${req.id} closed as Completed.',
                                    isSuccess: true,
                                  );
                                }
                              }
                            : null,
                        child: const Text('Mark Completed'),
                      ),
                      TextButton(
                        onPressed: () {
                          state.flagRequestSuspicious(req.id, !req.isSuspicious);
                        },
                        child: Text(
                          req.isSuspicious ? 'Clear Flag' : 'Flag',
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
