import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/demo_map_widget.dart';
import '../../services/app_state.dart';

class CampDetailScreen extends StatelessWidget {
  const CampDetailScreen({super.key, required this.campId});

  final String campId;

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final camp = state.camps.firstWhere((c) => c.id == campId);
    final user = state.currentUser;
    final isRegistered = camp.registrations.any((r) => r.donorId == user?.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Camp Details')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryRed, AppColors.darkRed],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusChip(
                      label: camp.status.label,
                      color: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                    ),
                    const Spacer(),
                    if (camp.organizerVerified)
                      StatusChip(
                        label: 'Verified Organizer',
                        color: Colors.white,
                        backgroundColor: Colors.white.withValues(alpha: 0.16),
                        icon: Icons.verified_rounded,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  camp.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'By ${camp.organizerName}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PranaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Schedule & Venue',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 10),
                _detailRow(
                  Icons.calendar_today_outlined,
                  '${AppFormatters.formatDate(camp.date)} (${camp.startTime} – ${camp.endTime})',
                ),
                const SizedBox(height: 8),
                _detailRow(
                  Icons.location_on_outlined,
                  '${camp.venue}, ${camp.address}',
                ),
                const SizedBox(height: 8),
                _detailRow(
                  Icons.local_hospital_outlined,
                  'Partner Blood Centre: ${camp.partnerBloodCentreName}',
                ),
                const SizedBox(height: 8),
                _detailRow(
                  Icons.phone_outlined,
                  'Coordinator Contact: ${camp.contactPhone}',
                ),
                const SizedBox(height: 8),
                _detailRow(
                  Icons.groups_outlined,
                  'Registrations: ${camp.registeredCount} / ${camp.capacity} • Deadline: ${AppFormatters.formatDate(camp.registrationDeadline)}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PranaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Purpose & Description',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(camp.purpose,
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(camp.description,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: 12),
          DemoMapWidget(
            height: 190,
            cityLabel: '${camp.city} Camp Location (Demo)',
            radiusKm: 5,
            pins: [
              DemoMapPin(
                id: camp.id,
                title: camp.venue,
                subtitle: camp.address,
                xFactor: 0.5,
                yFactor: 0.5,
                type: DemoPinType.camp,
                badgeText: '${camp.distanceKm.toStringAsFixed(1)} km',
              ),
              DemoMapPin(
                id: camp.partnerBloodCentreId,
                title: camp.partnerBloodCentreName,
                subtitle: 'Authorized Partner Blood Centre',
                xFactor: 0.68,
                yFactor: 0.36,
                type: DemoPinType.hospital,
              ),
            ],
          ),
          const SizedBox(height: 14),
          const SafetyDisclaimerBanner(
            text:
                'Actual blood donation eligibility is evaluated on-site by the authorized blood centre medical team.',
          ),
          const SizedBox(height: 16),
          if (user?.role == UserRole.donor &&
              camp.status == CampStatus.upcoming)
            ElevatedButton.icon(
              onPressed: () {
                final ok = state.toggleCampRegistration(camp.id);
                if (!ok) {
                  AppFormatters.showSnack(
                    context,
                    'Camp capacity reached.',
                    isError: true,
                  );
                } else {
                  AppFormatters.showSnack(
                    context,
                    isRegistered
                        ? 'Camp registration cancelled.'
                        : 'Registered! Simulated WhatsApp confirmation logged.',
                    isSuccess: !isRegistered,
                  );
                }
              },
              icon: Icon(
                isRegistered
                    ? Icons.cancel_outlined
                    : Icons.check_circle_outline_rounded,
              ),
              label: Text(
                isRegistered ? 'Cancel Registration' : 'Register for Camp',
              ),
            ),
          if (user?.role == UserRole.hospital)
            ElevatedButton.icon(
              onPressed: camp.hospitalPartnerInterest
                  ? null
                  : () {
                      state.expressHospitalCampInterest(camp.id);
                      AppFormatters.showSnack(
                        context,
                        'Hospital collection coordination interest sent.',
                        isSuccess: true,
                      );
                    },
              icon: const Icon(Icons.handshake_outlined),
              label: Text(
                camp.hospitalPartnerInterest
                    ? 'Coordination Interest Logged'
                    : 'Coordinate Collection Team',
              ),
            ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.primaryRed),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    );
  }
}
