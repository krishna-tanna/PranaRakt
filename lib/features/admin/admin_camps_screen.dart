import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import '../camps/camp_detail_screen.dart';

class AdminCampsScreen extends StatelessWidget {
  const AdminCampsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Camp Listings & Public Approval Queue',
          subtitle: 'Approve camps only with authorized blood-centre partners',
        ),
        const SizedBox(height: 12),
        for (final camp in state.camps) ...[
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
                  '${camp.organizerName} • ${camp.city} • ${AppFormatters.formatDate(camp.date)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  'Partner Blood Centre: ${camp.partnerBloodCentreName}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    if (camp.status == CampStatus.pendingApproval) ...[
                      ElevatedButton(
                        onPressed: () {
                          state.updateCampStatus(camp.id, CampStatus.upcoming);
                          AppFormatters.showSnack(
                            context,
                            'Camp "${camp.title}" approved for public discovery.',
                            isSuccess: true,
                          );
                        },
                        child: const Text('Approve Camp'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          state.updateCampStatus(camp.id, CampStatus.rejected);
                          AppFormatters.showSnack(
                            context,
                            'Camp rejected.',
                            isError: true,
                          );
                        },
                        child: const Text(
                          'Reject',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                    ] else if (camp.status == CampStatus.upcoming)
                      OutlinedButton(
                        onPressed: () => state.updateCampStatus(
                          camp.id,
                          CampStatus.cancelled,
                        ),
                        child: const Text(
                          'Cancel Public Listing',
                          style: TextStyle(color: AppColors.error),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
