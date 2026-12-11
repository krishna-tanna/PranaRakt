import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/prana_logo.dart';
import '../../services/app_state.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _prefillDemo();
  }

  void _prefillDemo() {
    switch (widget.role) {
      case UserRole.donor:
        _identifierController.text = 'aarav.patel@demo.pranarakt.in';
      case UserRole.requester:
        _identifierController.text = 'priya.parmar@demo.pranarakt.in';
      case UserRole.hospital:
        _identifierController.text = 'bloodbank@saurashtra.demo.in';
      case UserRole.campOrganizer:
        _identifierController.text = 'youthredcross@marwadi.demo.in';
      case UserRole.admin:
        _identifierController.text = 'admin@pranarakt.demo.in';
    }
    _passwordController.text = 'Demo@1234';
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 380));
    if (!mounted) return;

    final state = PranaScope.of(context);
    final ok = state.loginDemo(
      identifier: _identifierController.text,
      role: widget.role,
    );
    setState(() => _isLoading = false);

    if (ok) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    } else {
      AppFormatters.showSnack(
        context,
        'No active demo user found for this role.',
        isError: true,
      );
    }
  }

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.role.shortLabel} Sign In')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const PranaLogo(size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.role.label,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(
                            'Sign in to access your role-specific dashboard',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const SafetyDisclaimerBanner(
                  text: AppStrings.demoAuthBanner,
                  icon: Icons.lock_clock_outlined,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _identifierController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address or Mobile Number',
                    hintText: 'e.g. aarav.patel@demo.pranarakt.in',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: AppFormatters.validateEmailOrPhone,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: AppFormatters.validatePassword,
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ForgotPasswordScreen(role: widget.role),
                        ),
                      );
                    },
                    child: const Text('Forgot Password?'),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : Text('Sign In as ${widget.role.shortLabel}'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    PranaScope.of(context).quickDemoSwitchRole(widget.role);
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  icon: const Icon(Icons.flash_on_rounded),
                  label: const Text('One-Tap Demo Login'),
                ),
                if (widget.role != UserRole.admin) ...[
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('New to PRANARAKT?'),
                      TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  RegisterScreen(role: widget.role),
                            ),
                          );
                        },
                        child: Text('Register as ${widget.role.shortLabel}'),
                      ),
                    ],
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
