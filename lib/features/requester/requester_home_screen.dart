import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import 'create_request_screen.dart';
import 'nearby_institutions_screen.dart';
import 'request_detail_tracking_screen.dart';

class RequesterHomeScreen extends StatelessWidget {
  const RequesterHomeScreen({super.key});

  Future<void> _triggerQuickSos(BuildContext context) async {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    BloodGroup selectedGroup = BloodGroup.oPos;
    BloodComponent selectedComp = BloodComponent.prbc;
    final hospitalCtrl = TextEditingController(
      text: 'Saurashtra Jeevan Blood Centre & Hospital',
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.emergency_rounded, color: AppColors.primaryRed),
              SizedBox(width: 8),
              Text('Confirm Emergency SOS'),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SOS alerts nearby consenting donors within 6 km immediately via simulated WhatsApp & in-app notifications.',
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<BloodGroup>(
                  initialValue: selectedGroup,
                  decoration: const InputDecoration(labelText: 'Blood Group'),
                  items: [
                    for (final g in BloodGroup.values)
                      DropdownMenuItem(value: g, child: Text(g.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedGroup = v);
                  },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<BloodComponent>(
                  initialValue: selectedComp,
                  decoration: const InputDecoration(labelText: 'Component'),
                  items: [
                    for (final c in BloodComponent.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setDialogState(() => selectedComp = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: hospitalCtrl,
                  decoration: const InputDecoration(labelText: 'Hospital'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Send SOS Alert'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final req = state.createBloodRequest(
      patientReference: 'SOS Emergency (${user?.name ?? "Patient"})',
      bloodGroup: selectedGroup,
      component: selectedComp,
      unitsRequired: 2,
      urgency: UrgencyLevel.critical,
      requiredBy: DateTime.now().add(const Duration(hours: 2)),
      hospitalName: hospitalCtrl.text.trim(),
      hospitalAddress: '${user?.area ?? "Civil Chowk"}, ${user?.city ?? "Rajkot"}',
      city: user?.city ?? 'Rajkot',
      contactPhone: user?.phone ?? '+91 98000 20101',
      instructions: 'Emergency SOS dispatch — hospital blood bank coordination.',
      isSos: true,
    );

    AppFormatters.showSnack(
      context,
      'SOS ${req.id} dispatched to ${req.matches.length} nearby consenting donor(s).',
      isSuccess: true,
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RequestDetailTrackingScreen(requestId: req.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    final myRequests = state.requests
        .where((r) => r.requesterId == user?.id || user?.role == UserRole.requester)
        .toList();
    final activeRequests =
        myRequests.where((r) => !r.status.isTerminal).toList();

    final totalContacted =
        myRequests.fold<int>(0, (sum, r) => sum + r.notificationsSent);
    final totalAccepted =
        myRequests.fold<int>(0, (sum, r) => sum + r.acceptedCount);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Welcome, ${user?.name ?? "Requester"}',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 2),
        Text(
          '${user?.area ?? "Raiya Road"}, ${user?.city ?? "Rajkot"} • Emergency Coordination Desk',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 14),

        // Prominent SOS Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primaryRed, AppColors.darkRed],
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryRed.withValues(alpha: 0.28),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emergency_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EMERGENCY BLOOD SOS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Find consenting compatible donors within 5–7 km',
                          style: TextStyle(color: Colors.white70, fontSize: 12.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primaryRed,
                      ),
                      onPressed: () => _triggerQuickSos(context),
                      icon: const Icon(Icons.bolt_rounded),
                      label: const Text('Trigger SOS'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => Scaffold(
                            appBar: AppBar(
                                title: const Text('Create Blood Request')),
                            body: const CreateRequestScreen(),
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.edit_note_rounded),
                      label: const Text('Full Form'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Donor Response Statistics
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: 'Active Requests',
                value: '${activeRequests.length}',
                icon: Icons.pending_actions_rounded,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                label: 'Donors Alerted',
                value: '$totalContacted',
                icon: Icons.notifications_active_outlined,
                color: AppColors.info,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StatCard(
                label: 'Willing to Contact',
                value: '$totalAccepted',
                icon: Icons.how_to_reg_rounded,
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        const SectionHeader(
          title: 'Active Emergency Requests',
          subtitle: 'Tap a request to manage radius & donor responses',
        ),
        const SizedBox(height: 10),
        if (activeRequests.isEmpty)
          const PranaCard(
            child: Text('No active emergency requests right now.'),
          )
        else
          for (final req in activeRequests) ...[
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
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      StatusChip.neutral(req.status.label),
                      StatusChip.success('${req.acceptedCount} Accepted'),
                      StatusChip.warning('${req.pendingCount} Pending'),
                      if (req.notificationsFailed > 0)
                        StatusChip.danger('${req.notificationsFailed} Failed'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],

        const SizedBox(height: 12),
        SectionHeader(
          title: 'Nearby Verified Hospitals & Blood Banks',
          actionLabel: 'See Map',
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Nearby Blood Centres')),
                body: const NearbyInstitutionsScreen(),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        for (final h in state.verifiedHospitals.take(2)) ...[
          PranaCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.local_hospital_rounded,
                    color: AppColors.primaryRed),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(h.institutionProfile!.institutionName,
                          style: Theme.of(context).textTheme.titleSmall),
                      Text(
                        '${h.city} • ~${h.institutionProfile!.distanceKm} km • ${h.phone}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                StatusChip.success('Verified'),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
