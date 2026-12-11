import 'package:material_ui/material_ui.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class ParticipantsScreen extends StatefulWidget {
  const ParticipantsScreen({super.key});

  @override
  State<ParticipantsScreen> createState() => _ParticipantsScreenState();
}

class _ParticipantsScreenState extends State<ParticipantsScreen> {
  String? _selectedCampId;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    if (state.camps.isEmpty) {
      return const EmptyStateView(
        icon: Icons.groups_outlined,
        title: 'No camps available',
        subtitle: 'Create a camp to track participant registrations.',
      );
    }

    _selectedCampId ??= state.camps.first.id;
    final camp = state.camps.firstWhere(
      (c) => c.id == _selectedCampId,
      orElse: () => state.camps.first,
    );

    final q = _searchCtrl.text.trim().toLowerCase();
    final regs = camp.registrations.where((r) {
      if (q.isEmpty) return true;
      return r.donorName.toLowerCase().contains(q) ||
          r.bloodGroup.label.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        DropdownButtonFormField<String>(
          initialValue: camp.id,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Select Camp'),
          items: [
            for (final c in state.camps)
              DropdownMenuItem(
                value: c.id,
                child: Text(
                  '${c.title} (${c.registeredCount}/${c.capacity})',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (v) => setState(() => _selectedCampId = v),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search participant by name or blood group...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                'Attendance: ${camp.attendedCount}/${camp.registeredCount} checked in',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            TextButton.icon(
              onPressed: camp.registrations.isEmpty
                  ? null
                  : () {
                      state.sendCampAnnouncement(
                        camp.id,
                        'Camp schedule reminder for registered participants',
                      );
                      AppFormatters.showSnack(
                        context,
                        'Simulated reminder sent to ${camp.registeredCount} participants.',
                        isSuccess: true,
                      );
                    },
              icon: const Icon(Icons.notifications_active_outlined, size: 17),
              label: const Text('Remind All'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (regs.isEmpty)
          const EmptyStateView(
            icon: Icons.person_search_outlined,
            title: 'No registered participants found',
            subtitle: 'Registered donors appear here for attendance check-in.',
          )
        else
          for (final r in regs) ...[
            PranaCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  BloodGroupBadge(bloodGroup: r.bloodGroup, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.donorName,
                            style: Theme.of(context).textTheme.titleSmall),
                        Text(
                          '${r.phoneMasked} • Registered ${AppFormatters.timeAgo(r.registeredAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  FilterChip(
                    label: Text(r.attended ? 'Attended' : 'Check In'),
                    selected: r.attended,
                    onSelected: (_) =>
                        state.toggleParticipantAttendance(camp.id, r.donorId),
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
