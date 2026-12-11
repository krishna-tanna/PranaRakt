import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;

    return Scaffold(
      appBar: AppBar(title: Text(state.t('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PranaCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: Text(state.t('darkMode')),
                  subtitle: const Text(
                    'Switch between Red-White-Black Light and Dark theme',
                  ),
                  value: state.isDarkMode,
                  onChanged: state.toggleDarkMode,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(state.t('language')),
                  subtitle: Text(
                    '${state.language.displayName} (Localized shell & safety strings)',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final lang in AppLanguage.values)
                        ChoiceChip(
                          label: Text(lang.displayName),
                          selected: state.language == lang,
                          onSelected: (_) {
                            state.setLanguage(lang);
                            AppFormatters.showSnack(
                              context,
                              'Display language set to ${lang.displayName}',
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PranaCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('WhatsApp Alerts Opt-In'),
                  value: user?.whatsappOptIn ?? true,
                  onChanged: (v) =>
                      state.updatePrivacyAndWhatsApp(whatsappOptIn: v),
                ),
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.location_on_outlined),
                  title: const Text('Approximate Location Discovery'),
                  subtitle: const Text('Protects donor home address privacy'),
                  value: user?.locationConsent ?? true,
                  onChanged: (v) =>
                      state.updatePrivacyAndWhatsApp(locationConsent: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const SafetyDisclaimerBanner(
            text:
                'Localization Notice: English, Hindi, and Gujarati shell strings are provided in a translation-ready structure. Institutional medical & demo logs remain in English.',
          ),
        ],
      ),
    );
  }
}
