import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class PendingRegistrationData {
  const PendingRegistrationData({
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.city,
    required this.area,
    this.bloodGroup,
    this.dateOfBirth,
    this.institutionName,
    this.institutionType,
    this.institutionAddress,
    this.licenseNumber,
    this.organizationName,
    this.organizerType,
    this.organizerAddress,
  });

  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String city;
  final String area;
  final BloodGroup? bloodGroup;
  final DateTime? dateOfBirth;
  final String? institutionName;
  final String? institutionType;
  final String? institutionAddress;
  final String? licenseNumber;
  final String? organizationName;
  final OrganizerType? organizerType;
  final String? organizerAddress;
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.phone,
    required this.title,
    this.pendingRegistration,
    this.onVerified,
  });

  final String phone;
  final String title;
  final PendingRegistrationData? pendingRegistration;
  final VoidCallback? onVerified;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _otpCtrl = TextEditingController(text: '123456');
  bool _loading = false;

  @override
  void dispose() {
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final state = PranaScope.of(context);
    if (!state.verifyOtp(_otpCtrl.text)) {
      AppFormatters.showSnack(
        context,
        'Enter any 6-digit simulated OTP (e.g. 123456).',
        isError: true,
      );
      return;
    }

    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final pending = widget.pendingRegistration;
    if (pending != null) {
      state.registerDemoUser(
        name: pending.name,
        email: pending.email,
        phone: pending.phone,
        role: pending.role,
        city: pending.city,
        area: pending.area,
        bloodGroup: pending.bloodGroup,
        dateOfBirth: pending.dateOfBirth,
        institutionName: pending.institutionName,
        institutionType: pending.institutionType,
        institutionAddress: pending.institutionAddress,
        licenseNumber: pending.licenseNumber,
        organizationName: pending.organizationName,
        organizerType: pending.organizerType,
        organizerAddress: pending.organizerAddress,
      );
      AppFormatters.showSnack(
        context,
        'Simulated OTP verified! Account created in local demo state.',
        isSuccess: true,
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    setState(() => _loading = false);
    widget.onVerified?.call();
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SafetyDisclaimerBanner(
                text:
                    'Simulated OTP Verification: No real SMS is sent in this frontend-only prototype. Enter any 6-digit code (default: 123456).',
                icon: Icons.sms_outlined,
              ),
              const SizedBox(height: 24),
              Text(
                'Enter 6-Digit Verification Code',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                'Simulated verification for ${widget.phone}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              TextField(
                controller: _otpCtrl,
                keyboardType: TextInputType.number,
                maxLength: 6,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 10,
                ),
                decoration: const InputDecoration(
                  hintText: '123456',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _loading ? null : _verify,
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Text('Verify & Continue'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () {
                  _otpCtrl.text = '123456';
                  AppFormatters.showSnack(
                    context,
                    'Simulated OTP re-issued: 123456',
                  );
                },
                child: const Text('Resend Simulated OTP'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
