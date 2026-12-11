import 'package:material_ui/material_ui.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import 'request_detail_tracking_screen.dart';

class TrackRequestsScreen extends StatefulWidget {
  const TrackRequestsScreen({super.key});

  @override
  State<TrackRequestsScreen> createState() => _TrackRequestsScreenState();
}

class _TrackRequestsScreenState extends State<TrackRequestsScreen> {
  bool _activeOnly = false;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final q = _searchCtrl.text.trim().toLowerCase();

    final list = state.requests.where((r) {
      if (_activeOnly && r.status.isTerminal) return false;
      if (q.isNotEmpty) {
        return r.id.toLowerCase().contains(q) ||
            r.hospitalName.toLowerCase().contains(q) ||
            r.bloodGroup.label.toLowerCase().contains(q) ||
            r.city.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search request ID, blood group, hospital...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            FilterChip(
              label: const Text('Active Only'),
              selected: _activeOnly,
              onSelected: (v) => setState(() => _activeOnly = v),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () {
                final expired = state.expireOldRequestsSimulation();
                AppFormatters.showSnack(
                  context,
                  expired == 0
                      ? 'No requests passed expiry window yet.'
                      : '$expired old request(s) expired.',
                );
              },
              icon: const Icon(Icons.timer_off_outlined, size: 17),
              label: const Text('Run Expiry Check'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (list.isEmpty)
          const EmptyStateView(
            icon: Icons.track_changes_rounded,
            title: 'No requests found',
            subtitle: 'Create a blood request to track live matching.',
          )
        else
          for (final req in list) ...[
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
                      BloodGroupBadge(bloodGroup: req.bloodGroup),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${req.id} • ${req.unitsRequired}u ${req.component.label}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${req.hospitalName} (${req.city})',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      UrgencyBadge(urgency: req.urgency),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      StatusChip.neutral(req.status.label),
                      StatusChip.success('${req.acceptedCount} Accepted'),
                      StatusChip.warning('${req.pendingCount} Pending'),
                      StatusChip.danger('${req.declinedCount} Declined'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Radius: ${req.searchRadiusKm.toStringAsFixed(0)} km • Notified: ${req.notificationsSent} • Delivered: ${req.notificationsDelivered}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}
