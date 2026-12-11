import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/prana_logo.dart';
import '../../models/screening_model.dart';

class DonorCertificateSheet extends StatelessWidget {
  const DonorCertificateSheet({super.key, required this.record});

  final DonationRecord record;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.primaryRed, width: 1.5),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFFFFF), Color(0xFFFFF5F5)],
              ),
            ),
            child: Column(
              children: [
                const PranaLogo(size: 46),
                const SizedBox(height: 8),
                const Text(
                  'VOLUNTARY BLOOD DONATION CERTIFICATE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.primaryRed,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    letterSpacing: 0.7,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'SIMULATED SAMPLE DOCUMENT (DEMO)',
                  style: TextStyle(
                    color: AppColors.mediumGrey,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Divider(height: 22),
                Text(
                  record.donorName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.nearBlack,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Blood Group: ${record.bloodGroup.label} • Component: ${record.componentPrepared.label}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.darkGrey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Collected at ${record.institutionName}\nEvent: ${record.collectionEventName}\nDate: ${AppFormatters.formatDate(record.donationDate)}\nUnit Ref: ${record.unitBagCode}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    color: AppColors.darkGrey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
