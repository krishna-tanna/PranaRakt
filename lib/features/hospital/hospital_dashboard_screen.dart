import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class HospitalDashboardScreen extends StatelessWidget {
  const HospitalDashboardScreen({super.key});

  void _showReportsSheet(BuildContext context) {
    final state = PranaScope.of(context);
    final totalUnits = state.inventory
        .fold<int>(0, (sum, item) => sum + item.unitsAvailable);
    final completedReqs = state.requests
        .where((r) => r.status == RequestStatus.completed)
        .length;
    final followUps = state.donations
        .where((d) => d.screening.followUpRequired)
        .length;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Institutional Summary Report (Demo)',
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            _reportRow('Total Units Across Demo Stock', '$totalUnits units'),
            _reportRow('Total Recorded Donations', '${state.donations.length}'),
            _reportRow('Completed Emergency Requests', '$completedReqs'),
            _reportRow('Active Screening Follow-Ups', '$followUps'),
            _reportRow('Partnered Upcoming Camps',
                '${state.camps.where((c) => c.status == CampStatus.upcoming).length}'),
          ],
        ),
      ),
    );
  }

  Widget _reportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    final inst = user?.institutionProfile;
    if (user == null || inst == null) return const SizedBox.shrink();

    final isVerified = inst.verificationStatus == VerificationStatus.verified;
    final myInventory =
        state.inventory.where((i) => i.institutionId == user.id).toList();
    final lowStock = myInventory.where((i) => i.isLowStock).toList();
    final activeRequests =
        state.requests.where((r) => !r.status.isTerminal).toList();
    final pendingScreening = state.donations
        .where((d) =>
            d.screening.status == ScreeningStatus.testingPending ||
            d.screening.status == ScreeningStatus.underReview)
        .length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        PranaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: AppColors.softRed,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(Icons.local_hospital_rounded,
                        color: AppColors.primaryRed),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(inst.institutionName,
                            style: Theme.of(context).textTheme.titleMedium),
                        Text(inst.institutionType,
                            style: Theme.of(context).textTheme.bodySmall),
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
                  isVerified
                      ? StatusChip.success('Admin Verified Institution')
                      : StatusChip.warning(
                          'Verification ${inst.verificationStatus.label}'),
                  StatusChip.neutral(inst.licenseNumber),
                ],
              ),
            ],
          ),
        ),
        if (!isVerified) ...[
          const SizedBox(height: 12),
          const SafetyDisclaimerBanner(
            text:
                'Restricted Institutional Access: Your Hospital/Blood Bank account is Pending Admin Verification. Inventory edits and screening sign-offs unlock once approved by Admin.',
            isWarning: true,
          ),
        ],
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.45,
          children: [
            StatCard(
              label: 'Active Emergency Requests',
              value: '${activeRequests.length}',
              icon: Icons.emergency_rounded,
            ),
            StatCard(
              label: 'Low-Stock Alerts',
              value: '${lowStock.length}',
              icon: Icons.warning_amber_rounded,
              color: AppColors.warning,
            ),
            StatCard(
              label: 'Screening Queue',
              value: '$pendingScreening',
              icon: Icons.biotech_rounded,
              color: AppColors.info,
            ),
            StatCard(
              label: 'Demo Stock Units',
              value:
                  '${myInventory.fold<int>(0, (s, e) => s + e.unitsAvailable)}',
              icon: Icons.inventory_2_rounded,
              color: AppColors.success,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: SectionHeader(
                title: 'Low-Stock Alerts (Demo)',
                subtitle: 'Institution-reported thresholds',
                actionLabel: 'Reports',
                onAction: () => _showReportsSheet(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (lowStock.isEmpty)
          const PranaCard(
            child: Text('No blood components currently below threshold.'),
          )
        else
          for (final item in lowStock) ...[
            PranaCard(
              padding: const EdgeInsets.all(12),
              borderColor: AppColors.warning.withValues(alpha: 0.45),
              child: Row(
                children: [
                  BloodGroupBadge(bloodGroup: item.bloodGroup, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${item.component.label} Low Stock',
                            style: Theme.of(context).textTheme.titleSmall),
                        Text(
                          '${item.unitsAvailable} units left (Threshold: ${item.lowStockThreshold})',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  StatusChip.warning('Low'),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
      ],
    );
  }
}
