import 'package:material_ui/material_ui.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _contactCtrl = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _contactCtrl.dispose();
    super.dispose();
  }

  void _sendReset() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sent = true);
    AppFormatters.showSnack(
      context,
      'Simulated password reset instruction generated.',
      isSuccess: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset Password (Demo)')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SafetyDisclaimerBanner(
                  text:
                      'Simulated Password Recovery: In production, reset links/OTPs are dispatched via secure authentication backend.',
                ),
                const SizedBox(height: 20),
                Text(
                  'Recover ${widget.role.shortLabel} Account',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _contactCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Registered Email or Mobile',
                    prefixIcon: Icon(Icons.mark_email_read_outlined),
                  ),
                  validator: AppFormatters.validateEmailOrPhone,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _sendReset,
                  child: const Text('Send Simulated Reset Link'),
                ),
                if (_sent) ...[
                  const SizedBox(height: 18),
                  PranaCard(
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.green),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Simulated recovery notification recorded for ${_contactCtrl.text.trim()}. Return to sign in with your demo credentials.',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
