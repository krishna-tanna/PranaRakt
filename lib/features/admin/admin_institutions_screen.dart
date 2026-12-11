import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class AdminInstitutionsScreen extends StatelessWidget {
  const AdminInstitutionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final hospitals = state.hospitals;
    final organizers = state.users
        .where((u) =>
            u.role == UserRole.campOrganizer && u.organizerProfile != null)
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Hospital & Blood Bank Verification',
          subtitle: 'Review authorization documents before granting access',
        ),
        const SizedBox(height: 10),
        for (final h in hospitals) ...[
          Builder(
            builder: (context) {
              final prof = h.institutionProfile!;
              return PranaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(prof.institutionName,
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                        _statusChip(prof.verificationStatus),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${prof.institutionType} • ${h.city}\nLicense: ${prof.licenseNumber}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.description_outlined, size: 15),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Document: ${prof.documentName}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        ElevatedButton.icon(
                          onPressed: prof.verificationStatus ==
                                  VerificationStatus.verified
                              ? null
                              : () {
                                  state.verifyInstitution(
                                    h.id,
                                    VerificationStatus.verified,
                                  );
                                  AppFormatters.showSnack(
                                    context,
                                    '${prof.institutionName} approved & verified.',
                                    isSuccess: true,
                                  );
                                },
                          icon: const Icon(Icons.check_rounded, size: 17),
                          label: const Text('Approve'),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            state.verifyInstitution(
                              h.id,
                              VerificationStatus.rejected,
                              remarks: 'Requested updated SBTC certificate',
                            );
                            AppFormatters.showSnack(
                              context,
                              'Institution marked Rejected.',
                              isError: true,
                            );
                          },
                          child: const Text(
                            'Reject',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
        const SizedBox(height: 14),
        const SectionHeader(
          title: 'Camp Organizer Verification',
          subtitle: 'Required before public camp promotion',
        ),
        const SizedBox(height: 10),
        for (final o in organizers) ...[
          Builder(
            builder: (context) {
              final prof = o.organizerProfile!;
              return PranaCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(prof.organizationName,
                              style: Theme.of(context).textTheme.titleMedium),
                        ),
                        _statusChip(prof.verificationStatus),
                      ],
                    ),
                    Text(
                      '${prof.organizerType.label} • ${o.name} • ${o.city}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      'Doc: ${prof.documentName}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton(
                          onPressed: prof.verificationStatus ==
                                  VerificationStatus.verified
                              ? null
                              : () {
                                  state.verifyOrganizer(
                                    o.id,
                                    VerificationStatus.verified,
                                  );
                                  AppFormatters.showSnack(
                                    context,
                                    '${prof.organizationName} verified!',
                                    isSuccess: true,
                                  );
                                },
                          child: const Text('Approve Organizer'),
                        ),
                        OutlinedButton(
                          onPressed: () {
                            state.verifyOrganizer(
                              o.id,
                              VerificationStatus.rejected,
                            );
                          },
                          child: const Text(
                            'Reject',
                            style: TextStyle(color: AppColors.error),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _statusChip(VerificationStatus s) {
    switch (s) {
      case VerificationStatus.verified:
        return StatusChip.success('Verified');
      case VerificationStatus.pending:
        return StatusChip.warning('Pending');
      case VerificationStatus.rejected:
        return StatusChip.danger('Rejected');
    }
  }
}
