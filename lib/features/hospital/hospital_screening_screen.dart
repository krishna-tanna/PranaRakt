import 'package:material_ui/material_ui.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/screening_model.dart';
import '../../services/app_state.dart';

class HospitalScreeningScreen extends StatelessWidget {
  const HospitalScreeningScreen({super.key});

  void _openScreeningEditor(BuildContext context, DonationRecord record) {
    final state = PranaScope.of(context);
    var status = record.screening.status;
    var compatChecked = record.screening.compatibilityChecked;
    final notesCtrl = TextEditingController(text: record.screening.labNotes);
    final followCtrl =
        TextEditingController(text: record.screening.followUpInstructions);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            6,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Screening Workflow • ${record.unitBagCode}',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                Text(
                  'Donor: ${record.donorName} (${record.bloodGroup.label})',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<ScreeningStatus>(
                  initialValue: status,
                  decoration:
                      const InputDecoration(labelText: 'Screening Status'),
                  items: [
                    for (final s in ScreeningStatus.values)
                      DropdownMenuItem(value: s, child: Text(s.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setSheetState(() => status = v);
                  },
                ),
                const SizedBox(height: 10),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: compatChecked,
                  onChanged: (v) =>
                      setSheetState(() => compatChecked = v ?? false),
                  title: const Text(
                    'Authorized Lab Screening & Compatibility Completed',
                    style: TextStyle(fontSize: 13.5),
                  ),
                ),
                TextField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Confidential Institutional Lab Notes',
                  ),
                ),
                if (status.isSensitive) ...[
                  const SizedBox(height: 10),
                  const SafetyDisclaimerBanner(
                    text:
                        'Sensitive status selected: A generic portal alert (without reactive details or diagnosis) will be generated for the donor.',
                    isWarning: true,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: followCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Confidential Donor Follow-Up Instructions',
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: () {
                    final ok = state.updateScreeningStatus(
                      donationId: record.id,
                      newStatus: status,
                      compatibilityChecked: compatChecked,
                      labNotes: notesCtrl.text.trim(),
                      followUpInstructions: followCtrl.text.trim().isEmpty
                          ? null
                          : followCtrl.text.trim(),
                    );
                    if (!ok) {
                      AppFormatters.showSnack(
                        ctx,
                        'Cannot Clear for Release until screening & compatibility procedures are checked.',
                        isError: true,
                      );
                      return;
                    }
                    Navigator.of(ctx).pop();
                    AppFormatters.showSnack(
                      context,
                      'Screening record ${record.id} updated & audit log recorded.',
                      isSuccess: true,
                    );
                  },
                  child: const Text('Save Screening Update'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final isVerified = state.currentUser?.institutionProfile?.verificationStatus ==
        VerificationStatus.verified;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SafetyDisclaimerBanner(
          text:
              'Authorized Blood Centre Workflow Only: Blood cannot be released until all required screening, testing & compatibility checks are completed. Reactive results are NOT confirmed diagnoses.',
          isWarning: true,
        ),
        const SizedBox(height: 12),
        const SectionHeader(
          title: 'Donation & Screening Traceability',
          subtitle: 'Confidential records with access & audit trail',
        ),
        const SizedBox(height: 10),
        for (final don in state.donations) ...[
          PranaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    BloodGroupBadge(bloodGroup: don.bloodGroup, size: 42),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${don.id} • ${don.unitBagCode}',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            '${don.donorName} • ${don.componentPrepared.label} • ${AppFormatters.formatDate(don.donationDate)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    _statusChip(don.screening.status),
                    don.screening.compatibilityChecked
                        ? StatusChip.success('Compatibility Checked')
                        : StatusChip.warning('Compatibility Pending'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Officer: ${don.screening.medicalOfficerName}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (don.screening.labNotes.isNotEmpty)
                  Text(
                    don.screening.labNotes,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const Divider(height: 18),
                Text(
                  'Audit Trail (${don.screening.auditTrail.length} events):',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                const SizedBox(height: 4),
                for (final a in don.screening.auditTrail.take(2))
                  Text(
                    '• ${a.action} — ${a.actor}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: isVerified
                      ? () => _openScreeningEditor(context, don)
                      : null,
                  icon: const Icon(Icons.edit_note_rounded, size: 18),
                  label: const Text('Update Screening / Disposition'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _statusChip(ScreeningStatus status) {
    switch (status) {
      case ScreeningStatus.clearedForRelease:
      case ScreeningStatus.nonReactive:
        return StatusChip.success(status.label);
      case ScreeningStatus.reactive:
      case ScreeningStatus.notSuitableForRelease:
        return StatusChip.danger(status.label);
      case ScreeningStatus.testingPending:
      case ScreeningStatus.underReview:
      case ScreeningStatus.furtherTestingRequired:
        return StatusChip.warning(status.label);
    }
  }
}
