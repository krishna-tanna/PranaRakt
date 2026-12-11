import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class DonorRequestDetailScreen extends StatefulWidget {
  const DonorRequestDetailScreen({super.key, required this.requestId});

  final String requestId;

  @override
  State<DonorRequestDetailScreen> createState() =>
      _DonorRequestDetailScreenState();
}

class _DonorRequestDetailScreenState extends State<DonorRequestDetailScreen> {
  final _noteCtrl = TextEditingController();

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _respond(bool accept) async {
    final confirmed = await showConfirmDialog(
      context,
      title: accept
          ? 'Confirm Willingness to Be Contacted?'
          : 'Decline This Request?',
      message: accept
          ? 'Accepting shares your consent to be contacted by the hospital/requester for coordination. It is NOT medical clearance or a confirmed donation.'
          : 'You can decline without penalty. Other nearby consenting donors will be prioritized.',
      confirmLabel: accept ? 'Confirm Accept' : 'Decline',
      isDestructive: !accept,
    );
    if (!confirmed || !mounted) return;

    final state = PranaScope.of(context);
    final userId = state.currentUser?.id ?? 'donor-1';
    state.respondToRequest(
      requestId: widget.requestId,
      donorId: userId,
      accept: accept,
      note: _noteCtrl.text,
    );

    AppFormatters.showSnack(
      context,
      accept
          ? 'Accepted! Willingness to be contacted sent (simulated WhatsApp & app update).'
          : 'Request declined respectfully.',
      isSuccess: accept,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final req = state.requests.firstWhere((r) => r.id == widget.requestId);
    final user = state.currentUser;
    final myMatch =
        req.matches.where((m) => m.donorId == user?.id).firstOrNull;

    return Scaffold(
      appBar: AppBar(title: Text('Request ${req.id}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PranaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BloodGroupBadge(bloodGroup: req.bloodGroup, size: 52),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${req.unitsRequired} Unit(s) • ${req.component.label}',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 4),
                          UrgencyBadge(urgency: req.urgency),
                        ],
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                _info(Icons.local_hospital_outlined, 'Hospital',
                    '${req.hospitalName}\n${req.hospitalAddress}'),
                const SizedBox(height: 10),
                _info(
                  Icons.schedule_rounded,
                  'Required By',
                  AppFormatters.formatDateTime(req.requiredBy),
                ),
                const SizedBox(height: 10),
                _info(
                  Icons.location_on_outlined,
                  'Approximate Distance',
                  '~${(myMatch?.approxDistanceKm ?? 3.2).toStringAsFixed(1)} km (${req.city})',
                ),
                if (req.instructions.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _info(Icons.info_outline_rounded, 'Instructions',
                      req.instructions),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SafetyDisclaimerBanner(
            text:
                'Medical Safety Notice: Accepting this request ONLY indicates willingness to be contacted. Final donor eligibility, hemoglobin & medical screening, and blood cross-matching are conducted solely by authorized blood-centre personnel.',
            isWarning: true,
          ),
          const SizedBox(height: 14),
          if (myMatch != null &&
              myMatch.responseState != DonorResponseState.pending) ...[
            PranaCard(
              backgroundColor:
                  myMatch.responseState == DonorResponseState.accepted
                      ? AppColors.successBg
                      : AppColors.errorBg,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    myMatch.responseState == DonorResponseState.accepted
                        ? 'You Accepted Contact Coordination'
                        : 'You Declined This Request',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(color: AppColors.nearBlack),
                  ),
                  if (myMatch.responseNote != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Your note: "${myMatch.responseNote}"',
                        style: const TextStyle(color: AppColors.darkGrey),
                      ),
                    ),
                ],
              ),
            ),
          ] else ...[
            TextField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Optional Response Note (e.g. ETA or availability)',
                hintText: 'Available after 5 PM; will carry Govt ID',
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _respond(false),
                    icon: const Icon(Icons.close_rounded, color: AppColors.error),
                    label: const Text('Decline',
                        style: TextStyle(color: AppColors.error)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _respond(true),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: const Text('Accept (Willing to Contact)'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _info(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppColors.primaryRed),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11.5)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
