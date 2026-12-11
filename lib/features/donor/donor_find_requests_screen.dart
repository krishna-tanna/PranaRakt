import 'package:material_ui/material_ui.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import 'donor_request_detail_screen.dart';

class DonorFindRequestsScreen extends StatefulWidget {
  const DonorFindRequestsScreen({super.key});

  @override
  State<DonorFindRequestsScreen> createState() =>
      _DonorFindRequestsScreenState();
}

class _DonorFindRequestsScreenState extends State<DonorFindRequestsScreen> {
  UrgencyLevel? _urgencyFilter;
  BloodComponent? _componentFilter;
  bool _onlyPotentiallyCompatible = true;
  double _maxRadius = 15;

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    final donorBg = user?.donorProfile?.bloodGroup ?? BloodGroup.oPos;
    final isAvailable = user?.donorProfile?.isAvailable ?? true;

    final filtered = state.requests.where((r) {
      if (r.status.isTerminal) return false;
      if (_urgencyFilter != null && r.urgency != _urgencyFilter) return false;
      if (_componentFilter != null && r.component != _componentFilter) {
        return false;
      }
      if (r.searchRadiusKm > _maxRadius) return false;
      if (_onlyPotentiallyCompatible &&
          !donorBg.canPotentiallyDonateTo(r.bloodGroup)) {
        return false;
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (!isAvailable)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: SafetyDisclaimerBanner(
              text:
                  'Your donor availability is currently OFF. You can still browse requests, or toggle Available on Home to receive alerts.',
              isWarning: true,
            ),
          ),
        const SafetyDisclaimerBanner(
          text:
              'Preliminary matching only. Accepting a request confirms willingness to be contacted—medical officer screening & lab cross-match are still required.',
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: Text('Compatible w/ ${donorBg.label}'),
                selected: _onlyPotentiallyCompatible,
                onSelected: (v) =>
                    setState(() => _onlyPotentiallyCompatible = v),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text('Radius ≤ ${_maxRadius.toInt()} km'),
                selected: _maxRadius <= 7,
                onSelected: (v) => setState(() => _maxRadius = v ? 7 : 15),
              ),
              const SizedBox(width: 8),
              for (final u in UrgencyLevel.values) ...[
                ChoiceChip(
                  label: Text(u.label),
                  selected: _urgencyFilter == u,
                  onSelected: (_) => setState(
                    () => _urgencyFilter = _urgencyFilter == u ? null : u,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final c in BloodComponent.values) ...[
                ChoiceChip(
                  label: Text(c.label),
                  selected: _componentFilter == c,
                  onSelected: (_) => setState(
                    () => _componentFilter = _componentFilter == c ? null : c,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (filtered.isEmpty)
          const EmptyStateView(
            icon: Icons.search_off_rounded,
            title: 'No matching emergency requests',
            subtitle: 'Try expanding distance or clearing component/urgency filters.',
          )
        else
          for (final req in filtered) ...[
            Builder(
              builder: (context) {
                final myMatch = req.matches
                    .where((m) => m.donorId == user?.id)
                    .firstOrNull;
                final approxDist = myMatch?.approxDistanceKm ?? 3.5;

                return PranaCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          DonorRequestDetailScreen(requestId: req.id),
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
                                  '${req.unitsRequired} Unit(s) ${req.component.label}',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  req.hospitalName,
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
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          Text(
                            '~${approxDist.toStringAsFixed(1)} km • ${req.city}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          Text(
                            'Required: ${AppFormatters.formatDateTime(req.requiredBy)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          StatusChip.neutral(req.status.label),
                          const Spacer(),
                          if (myMatch != null &&
                              myMatch.responseState !=
                                  DonorResponseState.pending)
                            myMatch.responseState == DonorResponseState.accepted
                                ? StatusChip.success('Willing to Contact')
                                : StatusChip.danger('Declined')
                          else
                            const Text(
                              'Tap to Respond →',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}
