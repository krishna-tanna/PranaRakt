import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import '../camps/camp_detail_screen.dart';

class MyCampsScreen extends StatefulWidget {
  const MyCampsScreen({super.key});

  @override
  State<MyCampsScreen> createState() => _MyCampsScreenState();
}

class _MyCampsScreenState extends State<MyCampsScreen> {
  CampStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final camps = state.camps.where((c) {
      if (_statusFilter != null && c.status != _statusFilter) return false;
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All'),
                selected: _statusFilter == null,
                onSelected: (_) => setState(() => _statusFilter = null),
              ),
              const SizedBox(width: 8),
              for (final s in CampStatus.values) ...[
                FilterChip(
                  label: Text(s.label),
                  selected: _statusFilter == s,
                  onSelected: (_) => setState(
                    () => _statusFilter = _statusFilter == s ? null : s,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (camps.isEmpty)
          const EmptyStateView(
            icon: Icons.campaign_outlined,
            title: 'No camps in this status',
            subtitle: 'Create a new camp or adjust the status filter.',
          )
        else
          for (final camp in camps) ...[
            PranaCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => CampDetailScreen(campId: camp.id),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(camp.title,
                            style: Theme.of(context).textTheme.titleMedium),
                      ),
                      StatusChip.neutral(camp.status.label),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${AppFormatters.formatDate(camp.date)} • ${camp.venue}, ${camp.city}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    'Registrations: ${camp.registeredCount}/${camp.capacity} • Partner: ${camp.partnerBloodCentreName}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (camp.status == CampStatus.upcoming ||
                      camp.status == CampStatus.postponed) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            state.sendCampAnnouncement(
                              camp.id,
                              'Reminder: Carry Govt ID & stay hydrated before visiting',
                            );
                            AppFormatters.showSnack(
                              context,
                              'Simulated WhatsApp reminder dispatched to ${camp.registeredCount} donor(s).',
                              isSuccess: true,
                            );
                          },
                          child: const Text('Send Reminder'),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            state.updateCampStatus(
                              camp.id,
                              CampStatus.postponed,
                            );
                            AppFormatters.showSnack(
                              context,
                              'Camp postponed & simulated WhatsApp notice sent.',
                            );
                          },
                          child: const Text('Postpone'),
                        ),
                        TextButton(
                          onPressed: () async {
                            final ok = await showConfirmDialog(
                              context,
                              title: 'Cancel Camp?',
                              message:
                                  'All registered donors will receive a simulated cancellation notification.',
                              confirmLabel: 'Cancel Camp',
                              isDestructive: true,
                            );
                            if (ok && context.mounted) {
                              state.updateCampStatus(
                                camp.id,
                                CampStatus.cancelled,
                              );
                            }
                          },
                          child: const Text(
                            'Cancel',
                            style: TextStyle(color: AppColors.error),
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
