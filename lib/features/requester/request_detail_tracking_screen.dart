import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/demo_map_widget.dart';
import '../../services/app_state.dart';

class RequestDetailTrackingScreen extends StatelessWidget {
  const RequestDetailTrackingScreen({super.key, required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final req = state.requests.firstWhere((r) => r.id == requestId);

    final pins = <DemoMapPin>[
      DemoMapPin(
        id: 'hosp',
        title: req.hospitalName,
        subtitle: '${req.hospitalAddress}, ${req.city}',
        xFactor: 0.5,
        yFactor: 0.5,
        type: DemoPinType.hospital,
        badgeText: req.bloodGroup.label,
      ),
      for (int i = 0; i < req.matches.length; i++)
        DemoMapPin(
          id: req.matches[i].donorId,
          title: req.matches[i].donorDisplayAlias,
          subtitle:
              'Approx. ${req.matches[i].approxDistanceKm.toStringAsFixed(1)} km (${req.matches[i].area})',
          xFactor: (0.25 + ((i * 0.22) % 0.55)),
          yFactor: (0.28 + ((i * 0.27) % 0.50)),
          type: DemoPinType.donor,
          badgeText: req.matches[i].bloodGroup.label,
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text('Track ${req.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (req.isDuplicateWarning)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: SafetyDisclaimerBanner(
                text:
                    'Duplicate Warning Flagged: Another active request with matching hospital & blood type was created recently.',
                isWarning: true,
              ),
            ),
          PranaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BloodGroupBadge(bloodGroup: req.bloodGroup, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${req.unitsRequired}u ${req.component.label} • ${req.patientReference}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            req.hospitalName,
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
                    StatusChip.neutral('Status: ${req.status.label}'),
                    UrgencyBadge(urgency: req.urgency),
                    StatusChip(
                      label: 'Radius ${req.searchRadiusKm.toStringAsFixed(0)} km',
                      color: AppColors.info,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Stats Grid
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Contacted',
                  value: '${req.notificationsSent}',
                  icon: Icons.send_rounded,
                  color: AppColors.info,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatCard(
                  label: 'Accepted',
                  value: '${req.acceptedCount}',
                  icon: Icons.check_circle_outline,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: StatCard(
                  label: 'Pending',
                  value: '${req.pendingCount}',
                  icon: Icons.hourglass_bottom_rounded,
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          DemoMapWidget(
            pins: pins,
            radiusKm: req.searchRadiusKm,
            cityLabel: '${req.city} Privacy Zone (Demo)',
            height: 210,
          ),
          const SizedBox(height: 12),

          if (!req.status.isTerminal) ...[
            Row(
              children: [
                if (req.searchRadiusKm < state.config.maxExpandedRadiusKm)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final nextRadius = (req.searchRadiusKm + 5.0)
                            .clamp(6.0, state.config.maxExpandedRadiusKm);
                        final added = state.expandRequestRadius(
                          req.id,
                          nextRadius,
                        );
                        AppFormatters.showSnack(
                          context,
                          'Radius expanded to ${nextRadius.toStringAsFixed(0)} km (+$added new donor(s) matched).',
                          isSuccess: added > 0,
                        );
                      },
                      icon: const Icon(Icons.radar_rounded),
                      label: Text(
                        'Expand to ${(req.searchRadiusKm + 5).clamp(6, 20).toInt()} km',
                      ),
                    ),
                  ),
                if (req.searchRadiusKm < state.config.maxExpandedRadiusKm)
                  const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final ok = await showConfirmDialog(
                        context,
                        title: 'Cancel Emergency Request?',
                        message:
                            'Cancelling halts further simulated WhatsApp & donor notifications.',
                        confirmLabel: 'Cancel Request',
                        isDestructive: true,
                      );
                      if (ok && context.mounted) {
                        state.updateRequestStatus(
                          req.id,
                          RequestStatus.cancelled,
                        );
                        AppFormatters.showSnack(
                          context,
                          'Request ${req.id} cancelled and notifications halted.',
                        );
                      }
                    },
                    icon: const Icon(Icons.cancel_outlined,
                        color: AppColors.error),
                    label: const Text(
                      'Cancel Request',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],

          const SectionHeader(
            title: 'Matched Donors & Privacy-Protected Responses',
            subtitle:
                'Phone shared only when donor accepted & granted contact consent',
          ),
          const SizedBox(height: 8),
          if (req.matches.isEmpty)
            const PranaCard(
              child: Text(
                'No consenting donors matched yet within current radius. Try expanding search radius.',
              ),
            )
          else
            for (final m in req.matches) ...[
              PranaCard(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        BloodGroupBadge(bloodGroup: m.bloodGroup, size: 38),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(m.donorDisplayAlias,
                                  style:
                                      Theme.of(context).textTheme.titleSmall),
                              Text(
                                '~${m.approxDistanceKm.toStringAsFixed(1)} km • ${m.area}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        m.responseState == DonorResponseState.accepted
                            ? StatusChip.success('Accepted Contact')
                            : m.responseState == DonorResponseState.declined
                                ? StatusChip.danger('Declined')
                                : StatusChip.warning('Pending'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      m.contactConsentShared
                          ? 'Contact (Consent Granted): ${m.maskedPhone}'
                          : 'Contact Hidden Until Donor Accepts • WhatsApp: ${m.deliveryStatus.label}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (m.responseNote != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Note: "${m.responseNote}"',
                          style: const TextStyle(
                            fontSize: 12,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],

          const SizedBox(height: 12),
          const SectionHeader(title: 'Coordination Timeline'),
          const SizedBox(height: 8),
          for (final ev in req.timeline.reversed) ...[
            PranaCard(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.timeline_rounded,
                      size: 18, color: AppColors.primaryRed),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ev.title,
                            style: Theme.of(context).textTheme.titleSmall),
                        Text(ev.subtitle,
                            style: Theme.of(context).textTheme.bodySmall),
                        Text(
                          AppFormatters.formatDateTime(ev.timestamp),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
