import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/camp_model.dart';
import '../../services/app_state.dart';
import 'camp_detail_screen.dart';

class CampDiscoveryScreen extends StatefulWidget {
  const CampDiscoveryScreen({super.key});

  @override
  State<CampDiscoveryScreen> createState() => _CampDiscoveryScreenState();
}

class _CampDiscoveryScreenState extends State<CampDiscoveryScreen> {
  final _searchCtrl = TextEditingController();
  bool _onlyRegistered = false;
  double _maxDistanceKm = 30;
  String _selectedOrganizer = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    final query = _searchCtrl.text.trim().toLowerCase();

    final publicCamps = state.camps.where((c) {
      if (c.status == CampStatus.pendingApproval ||
          c.status == CampStatus.rejected) {
        return false;
      }
      if (c.distanceKm > _maxDistanceKm) return false;
      if (_selectedOrganizer != 'All' &&
          c.organizerName != _selectedOrganizer) {
        return false;
      }
      if (_onlyRegistered &&
          !c.registrations.any((r) => r.donorId == user?.id)) {
        return false;
      }
      if (query.isNotEmpty) {
        return c.title.toLowerCase().contains(query) ||
            c.city.toLowerCase().contains(query) ||
            c.venue.toLowerCase().contains(query) ||
            c.organizerName.toLowerCase().contains(query);
      }
      return true;
    }).toList();

    final organizers = <String>{
      'All',
      ...state.camps.map((c) => c.organizerName),
    }.toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SafetyDisclaimerBanner(
          text:
              'Camp blood collection is coordinated strictly with authorized blood centres and qualified medical personnel.',
          icon: Icons.medical_services_outlined,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search camps by city, venue, or organizer...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: _searchCtrl.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() {});
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('My Registered'),
                selected: _onlyRegistered,
                onSelected: (v) => setState(() => _onlyRegistered = v),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text('Within ${_maxDistanceKm.toInt()} km'),
                selected: _maxDistanceKm <= 15,
                onSelected: (v) =>
                    setState(() => _maxDistanceKm = v ? 15 : 30),
              ),
              const SizedBox(width: 8),
              for (final org in organizers) ...[
                ChoiceChip(
                  label: Text(org),
                  selected: _selectedOrganizer == org,
                  onSelected: (_) => setState(() => _selectedOrganizer = org),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (publicCamps.isEmpty)
          const EmptyStateView(
            icon: Icons.event_busy_rounded,
            title: 'No matching blood donation camps',
            subtitle: 'Adjust your search city or distance filter.',
          )
        else
          for (final camp in publicCamps) ...[
            _CampCard(
              camp: camp,
              isRegistered:
                  camp.registrations.any((r) => r.donorId == user?.id),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => CampDetailScreen(campId: camp.id),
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

class _CampCard extends StatelessWidget {
  const _CampCard({
    required this.camp,
    required this.isRegistered,
    required this.onTap,
  });

  final BloodCamp camp;
  final bool isRegistered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PranaCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.softRed,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event_available_rounded,
                  color: AppColors.primaryRed,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(camp.title,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${camp.organizerName} ${camp.organizerVerified ? "• Verified" : ""}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              _campStatusChip(camp.status),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 15),
              const SizedBox(width: 6),
              Text(
                '${AppFormatters.formatDate(camp.date)} • ${camp.startTime}–${camp.endTime}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${camp.venue}, ${camp.city} (~${camp.distanceKm.toStringAsFixed(1)} km)',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.local_hospital_outlined, size: 15),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Authorized Centre: ${camp.partnerBloodCentreName}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: (camp.registeredCount / camp.capacity).clamp(0.0, 1.0),
                  backgroundColor: AppColors.softRed,
                  color: AppColors.primaryRed,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${camp.registeredCount}/${camp.capacity} spots',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              if (isRegistered) ...[
                const SizedBox(width: 8),
                StatusChip.success('Registered'),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _campStatusChip(CampStatus status) {
    switch (status) {
      case CampStatus.upcoming:
        return StatusChip.success('Upcoming');
      case CampStatus.postponed:
        return StatusChip.warning('Postponed');
      case CampStatus.cancelled:
      case CampStatus.rejected:
        return StatusChip.danger(status.label);
      case CampStatus.completed:
        return StatusChip.neutral('Completed');
      case CampStatus.pendingApproval:
        return StatusChip.warning('Pending');
    }
  }
}
