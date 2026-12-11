import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/demo_map_widget.dart';
import '../../services/app_state.dart';

class NearbyInstitutionsScreen extends StatelessWidget {
  const NearbyInstitutionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final hospitals = state.hospitals;

    final pins = [
      for (int i = 0; i < hospitals.length; i++)
        DemoMapPin(
          id: hospitals[i].id,
          title: hospitals[i].institutionProfile!.institutionName,
          subtitle:
              '${hospitals[i].city} • ${hospitals[i].institutionProfile!.institutionType}',
          xFactor: 0.25 + ((i * 0.18) % 0.55),
          yFactor: 0.26 + ((i * 0.21) % 0.50),
          type: DemoPinType.hospital,
          badgeText:
              '${hospitals[i].institutionProfile!.distanceKm.toStringAsFixed(1)} km',
        ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SafetyDisclaimerBanner(
          text:
              'Institution-reported stock is shown separately as demo data and does NOT confirm real-time reserved availability or transfusion compatibility.',
        ),
        const SizedBox(height: 12),
        DemoMapWidget(
          pins: pins,
          radiusKm: 10,
          cityLabel: 'Gujarat Partner Blood Centres (Demo)',
          height: 220,
        ),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Hospitals & Licensed Blood Banks'),
        const SizedBox(height: 10),
        for (final h in hospitals) ...[
          Builder(
            builder: (context) {
              final prof = h.institutionProfile!;
              final stock = state.inventory
                  .where((i) => i.institutionId == h.id)
                  .toList();

              return PranaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.softRed,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.local_hospital_rounded,
                              color: AppColors.primaryRed),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(prof.institutionName,
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              Text(
                                '${prof.institutionType} • ~${prof.distanceKm.toStringAsFixed(1)} km',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        prof.verificationStatus == VerificationStatus.verified
                            ? StatusChip.success('Verified')
                            : StatusChip.warning(prof.verificationStatus.label),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(prof.address,
                        style: Theme.of(context).textTheme.bodySmall),
                    Text('Contact: ${h.phone}',
                        style: Theme.of(context).textTheme.bodySmall),
                    if (stock.isNotEmpty) ...[
                      const Divider(height: 18),
                      Text(
                        'Institution-Reported Stock (Demo Only):',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final item in stock)
                            StatusChip(
                              label:
                                  '${item.bloodGroup.label} ${item.component.label}: ${item.unitsAvailable}u',
                              color: item.isLowStock
                                  ? AppColors.warning
                                  : AppColors.success,
                            ),
                        ],
                      ),
                    ],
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
