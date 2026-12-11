import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import 'otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+91 98000 ');
  final _passwordCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Rajkot');
  final _areaCtrl = TextEditingController(text: 'Kalawad Road');

  // Hospital fields
  final _instNameCtrl = TextEditingController();
  final _licenseCtrl = TextEditingController(text: 'GJ-SBTC-DEMO-2026');
  String _instType = 'Licensed Blood Bank';
  String _uploadedDocName = 'Supporting_Authorization_Demo.pdf';

  // Organizer fields
  final _orgNameCtrl = TextEditingController();
  OrganizerType _organizerType = OrganizerType.ngo;

  // Donor fields
  BloodGroup _bloodGroup = BloodGroup.oPos;
  DateTime _dob = DateTime(1998, 6, 15);
  bool _obscure = true;
  bool _contactConsent = true;
  bool _locationConsent = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _cityCtrl.dispose();
    _areaCtrl.dispose();
    _instNameCtrl.dispose();
    _licenseCtrl.dispose();
    _orgNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dob,
      firstDate: DateTime(1955),
      lastDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
    );
    if (picked != null) setState(() => _dob = picked);
  }

  void _proceedToOtp() {
    if (!_formKey.currentState!.validate()) return;
    if (widget.role == UserRole.donor && (!_contactConsent || !_locationConsent)) {
      AppFormatters.showSnack(
        context,
        'Please review and accept contact & approximate-location consent to register as a donor.',
        isError: true,
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => OtpScreen(
          phone: _phoneCtrl.text.trim(),
          title: 'Verify Mobile (Simulated OTP)',
          pendingRegistration: PendingRegistrationData(
            name: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            phone: _phoneCtrl.text.trim(),
            role: widget.role,
            city: _cityCtrl.text.trim(),
            area: _areaCtrl.text.trim(),
            bloodGroup: _bloodGroup,
            dateOfBirth: _dob,
            institutionName: _instNameCtrl.text.trim(),
            institutionType: _instType,
            institutionAddress: '${_areaCtrl.text.trim()}, ${_cityCtrl.text.trim()}',
            licenseNumber: _licenseCtrl.text.trim(),
            organizationName: _orgNameCtrl.text.trim(),
            organizerType: _organizerType,
            organizerAddress: '${_areaCtrl.text.trim()}, ${_cityCtrl.text.trim()}',
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Register • ${widget.role.shortLabel}')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.role == UserRole.hospital)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: SafetyDisclaimerBanner(
                      text:
                          'Hospital & Blood Bank accounts remain in Pending Verification status until approved by Admin.',
                      isWarning: true,
                    ),
                  ),
                if (widget.role == UserRole.campOrganizer)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 14),
                    child: SafetyDisclaimerBanner(
                      text:
                          'Camp Organizer accounts must be verified by Admin before public camp promotion.',
                      isWarning: true,
                    ),
                  ),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: InputDecoration(
                    labelText: widget.role == UserRole.hospital
                        ? 'Authorized Medical Officer Name'
                        : 'Full Name',
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                  validator: (v) => AppFormatters.validateRequired(v, 'Name'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: AppFormatters.validateEmailOrPhone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Number (for Simulated OTP)',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: AppFormatters.validatePhone,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Create Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: AppFormatters.validatePassword,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cityCtrl,
                        decoration: const InputDecoration(
                          labelText: 'City (Gujarat)',
                          prefixIcon: Icon(Icons.location_city_outlined),
                        ),
                        validator: (v) =>
                            AppFormatters.validateRequired(v, 'City'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _areaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Area / Locality',
                        ),
                        validator: (v) =>
                            AppFormatters.validateRequired(v, 'Area'),
                      ),
                    ),
                  ],
                ),
                if (widget.role == UserRole.donor) ...[
                  const SizedBox(height: 16),
                  Text('Blood Group',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final bg in BloodGroup.values)
                        ChoiceChip(
                          label: Text(bg.label),
                          selected: _bloodGroup == bg,
                          onSelected: (_) => setState(() => _bloodGroup = bg),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  PranaCard(
                    onTap: _pickDob,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.cake_outlined,
                            color: AppColors.primaryRed),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Date of Birth',
                                  style: TextStyle(fontSize: 12)),
                              Text(AppFormatters.formatDate(_dob),
                                  style:
                                      Theme.of(context).textTheme.titleSmall),
                            ],
                          ),
                        ),
                        const Text('Change',
                            style: TextStyle(color: AppColors.primaryRed)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _contactConsent,
                    onChanged: (v) =>
                        setState(() => _contactConsent = v ?? false),
                    title: const Text(
                      'Explicit Consent for Emergency Contact & WhatsApp Alerts',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _locationConsent,
                    onChanged: (v) =>
                        setState(() => _locationConsent = v ?? false),
                    title: const Text(
                      'Approximate Location Matching Consent (exact address kept private)',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ],
                if (widget.role == UserRole.hospital) ...[
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _instNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Hospital / Blood Bank Name',
                      prefixIcon: Icon(Icons.local_hospital_outlined),
                    ),
                    validator: (v) =>
                        AppFormatters.validateRequired(v, 'Institution Name'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _instType,
                    decoration: const InputDecoration(
                      labelText: 'Institution Category',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Licensed Blood Bank',
                        child: Text('Licensed Blood Bank'),
                      ),
                      DropdownMenuItem(
                        value: 'Hospital Blood Storage Centre',
                        child: Text('Hospital Blood Storage Centre'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _instType = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _licenseCtrl,
                    decoration: const InputDecoration(
                      labelText: 'SBTC / Blood Centre License Reference (Demo)',
                    ),
                    validator: (v) =>
                        AppFormatters.validateRequired(v, 'License Reference'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _uploadedDocName =
                            'SBTC_Authorization_${DateTime.now().minute}.pdf';
                      });
                      AppFormatters.showSnack(
                        context,
                        'Attached simulated license PDF: $_uploadedDocName',
                      );
                    },
                    icon: const Icon(Icons.upload_file_rounded),
                    label: Text('Supporting Document: $_uploadedDocName'),
                  ),
                ],
                if (widget.role == UserRole.campOrganizer) ...[
                  const SizedBox(height: 14),
                  DropdownButtonFormField<OrganizerType>(
                    initialValue: _organizerType,
                    decoration: const InputDecoration(
                      labelText: 'Organizer Type',
                    ),
                    items: [
                      for (final t in OrganizerType.values)
                        DropdownMenuItem(value: t, child: Text(t.label)),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => _organizerType = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _orgNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Organization / College / Group Name',
                      prefixIcon: Icon(Icons.groups_outlined),
                    ),
                    validator: (v) =>
                        AppFormatters.validateRequired(v, 'Organization Name'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _uploadedDocName = 'Organizer_Verification_Letter.pdf';
                      });
                      AppFormatters.showSnack(
                        context,
                        'Simulated document attached: $_uploadedDocName',
                      );
                    },
                    icon: const Icon(Icons.upload_file_rounded),
                    label: Text('Attach Verification Doc: $_uploadedDocName'),
                  ),
                ],
                const SizedBox(height: 22),
                ElevatedButton(
                  onPressed: _proceedToOtp,
                  child: const Text('Continue to Simulated OTP Verification'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
