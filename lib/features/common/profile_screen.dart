import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import '../auth/otp_screen.dart';
import '../whatsapp/whatsapp_centre_screen.dart';
import 'activity_history_screen.dart';
import 'help_support_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.showBackButton = false});

  final bool showBackButton;

  void _openEditProfileSheet(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    if (user == null) return;

    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final emailCtrl = TextEditingController(text: user.email);
    final cityCtrl = TextEditingController(text: user.city);
    final areaCtrl = TextEditingController(text: user.area);
    BloodGroup? bg = user.donorProfile?.bloodGroup;
    DateTime? lastDonation = user.donorProfile?.lastDonationDate;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Edit Profile', style: Theme.of(ctx).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Mobile Number'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: cityCtrl,
                        decoration: const InputDecoration(labelText: 'City'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: areaCtrl,
                        decoration: const InputDecoration(labelText: 'Area'),
                      ),
                    ),
                  ],
                ),
                if (user.role == UserRole.donor) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<BloodGroup>(
                    initialValue: bg,
                    decoration: const InputDecoration(labelText: 'Blood Group'),
                    items: [
                      for (final g in BloodGroup.values)
                        DropdownMenuItem(value: g, child: Text(g.label)),
                    ],
                    onChanged: (v) => setSheetState(() => bg = v),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: lastDonation ?? DateTime.now(),
                        firstDate: DateTime(2015),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setSheetState(() => lastDonation = picked);
                      }
                    },
                    icon: const Icon(Icons.calendar_today_outlined, size: 16),
                    label: Text(
                      lastDonation == null
                          ? 'Set Last Donation Date'
                          : 'Last Donation: ${AppFormatters.formatDate(lastDonation!)}',
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    state.updateCurrentProfile(
                      name: nameCtrl.text.trim(),
                      phone: phoneCtrl.text.trim(),
                      email: emailCtrl.text.trim(),
                      city: cityCtrl.text.trim(),
                      area: areaCtrl.text.trim(),
                      bloodGroup: bg,
                      lastDonationDate: lastDonation,
                    );
                    Navigator.of(ctx).pop();
                    AppFormatters.showSnack(
                      context,
                      'Profile updated in local state.',
                      isSuccess: true,
                    );
                  },
                  child: const Text('Save Changes'),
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
    final user = state.currentUser;
    if (user == null) return const SizedBox.shrink();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (showBackButton)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded),
              label: const Text('Back'),
            ),
          ),
        PranaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primaryRed,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'P',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${user.role.label} • ${user.area}, ${user.city}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (user.donorProfile != null)
                    BloodGroupBadge(
                      bloodGroup: user.donorProfile!.bloodGroup,
                      size: 42,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  user.isVerified
                      ? StatusChip.success('Verified Account (Demo)')
                      : StatusChip.warning('Pending Verification'),
                  if (user.whatsappVerified)
                    StatusChip.success('WhatsApp Verified'),
                ],
              ),
              const SizedBox(height: 12),
              Text('Mobile: ${user.phone}',
                  style: Theme.of(context).textTheme.bodyMedium),
              Text('Email: ${user.email}',
                  style: Theme.of(context).textTheme.bodyMedium),
              if (user.donorProfile != null) ...[
                Text(
                  'DOB: ${AppFormatters.formatDate(user.donorProfile!.dateOfBirth)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  'Last Donation: ${user.donorProfile!.lastDonationDate != null ? AppFormatters.formatDate(user.donorProfile!.lastDonationDate!) : "Not recorded"}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              if (user.institutionProfile != null) ...[
                const Divider(height: 20),
                Text(
                  user.institutionProfile!.institutionName,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                Text(
                  'License: ${user.institutionProfile!.licenseNumber}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              if (user.organizerProfile != null) ...[
                const Divider(height: 20),
                Text(
                  '${user.organizerProfile!.organizationName} (${user.organizerProfile!.organizerType.label})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openEditProfileSheet(context),
                      icon: const Icon(Icons.edit_outlined, size: 17),
                      label: const Text('Edit Profile'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => OtpScreen(
                              phone: user.phone,
                              title: 'Security OTP Check (Demo)',
                              onVerified: () {
                                AppFormatters.showSnack(
                                  context,
                                  'Sensitive account security verification passed.',
                                  isSuccess: true,
                                );
                              },
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.security_rounded, size: 17),
                      label: const Text('Verify OTP'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (user.role == UserRole.donor && user.donorProfile != null) ...[
          const SizedBox(height: 12),
          PranaCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Available to Donate'),
                  subtitle: const Text(
                    'Turn off to pause incoming emergency matching alerts',
                  ),
                  value: user.donorProfile!.isAvailable,
                  onChanged: state.toggleDonorAvailability,
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Contact Sharing Consent'),
                  subtitle: const Text(
                    'Only shared when you explicitly Accept a request',
                  ),
                  value: user.contactConsent,
                  onChanged: (v) =>
                      state.updatePrivacyAndWhatsApp(contactConsent: v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Approximate Location Consent'),
                  subtitle: const Text(
                    'Shows area distance (km) without exposing private address',
                  ),
                  value: user.locationConsent,
                  onChanged: (v) =>
                      state.updatePrivacyAndWhatsApp(locationConsent: v),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        PranaCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.chat_outlined,
                    color: AppColors.whatsappGreen),
                title: const Text('WhatsApp Preferences & Message Centre'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const WhatsAppCentreScreen(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.tune_rounded),
                title: const Text('Settings, Language & Dark Mode'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SettingsScreen(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.history_rounded),
                title: const Text('Activity History'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const ActivityHistoryScreen(),
                  ),
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.help_outline_rounded),
                title: const Text('Help, FAQs & Medical Safety Policy'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HelpSupportScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () async {
            final ok = await showConfirmDialog(
              context,
              title: 'Log Out?',
              message: 'Sign out of this demo session and return to role selection.',
              confirmLabel: 'Log Out',
            );
            if (ok && context.mounted) {
              state.logout();
              Navigator.of(context).popUntil((r) => r.isFirst);
            }
          },
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Log Out'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () async {
            final ok = await showConfirmDialog(
              context,
              title: 'Deactivate Demo Account?',
              message:
                  'Your account will be marked inactive in local state and removed from donor matching.',
              confirmLabel: 'Deactivate',
              isDestructive: true,
            );
            if (ok && context.mounted) {
              state.deactivateCurrentAccount();
              Navigator.of(context).popUntil((r) => r.isFirst);
            }
          },
          icon: const Icon(Icons.person_off_outlined, color: AppColors.error),
          label: const Text(
            'Deactivate Account',
            style: TextStyle(color: AppColors.error),
          ),
        ),
      ],
    );
  }
}
