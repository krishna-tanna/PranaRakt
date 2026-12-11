import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/widgets/common_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  static const _slides = [
    _SlideData(
      icon: Icons.emergency_share_rounded,
      badge: 'EMERGENCY MATCHING',
      title: 'Discover Nearby Consenting Donors Faster',
      subtitle:
          'Raise structured emergency requests or trigger SOS alerts within 5–7 km, with smart expansion and approximate distance privacy.',
      highlight:
          'Acceptance shows willingness to be contacted—licensed blood centres handle all medical eligibility & cross-matching.',
    ),
    _SlideData(
      icon: Icons.local_hospital_rounded,
      badge: 'CAMPS & BLOOD CENTRES',
      title: 'Coordinate Camps, Inventory & Safe Screening',
      subtitle:
          'Discover verified community blood donation camps, view institution-reported stock, and support authorized blood-centre follow-up.',
      highlight:
          'Hospital & organizer accounts require verification before public camp promotion or institutional actions.',
    ),
    _SlideData(
      icon: Icons.chat_rounded,
      badge: 'CONSENT-FIRST WHATSAPP',
      title: 'Targeted Alerts Without Exposing Medical Data',
      subtitle:
          'Simulated WhatsApp notifications alert consenting donors and send camp reminders while keeping sensitive screening records private in-app.',
      highlight: AppStrings.whatsappPrivacyRule,
    ),
  ];

  void _finish() {
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                children: [
                  const Text(
                    'PRANARAKT',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      letterSpacing: 0.8,
                      color: AppColors.primaryRed,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _finish,
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  final s = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 16),
                          Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                colors: [
                                  AppColors.primaryRed.withValues(alpha: 0.16),
                                  AppColors.softRed.withValues(alpha: 0.45),
                                ],
                              ),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Container(
                                width: 90,
                                height: 90,
                                decoration: const BoxDecoration(
                                  color: AppColors.primaryRed,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  s.icon,
                                  size: 44,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          StatusChip.danger(s.badge),
                          const SizedBox(height: 12),
                          Text(
                            s.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.subtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 18),
                          SafetyDisclaimerBanner(
                            text: s.highlight,
                            icon: Icons.health_and_safety_outlined,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Row(
                children: [
                  Row(
                    children: List.generate(
                      _slides.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.only(right: 6),
                        height: 8,
                        width: _page == i ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _page == i
                              ? AppColors.primaryRed
                              : AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: () {
                      if (isLast) {
                        _finish();
                      } else {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    icon: Icon(
                      isLast ? Icons.arrow_forward_rounded : Icons.chevron_right,
                    ),
                    label: Text(isLast ? 'Select Role' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.icon,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.highlight,
  });

  final IconData icon;
  final String badge;
  final String title;
  final String subtitle;
  final String highlight;
}
