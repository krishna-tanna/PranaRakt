import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final msgCtrl = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: const Text('Help, Support & Medical Safety')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SafetyDisclaimerBanner(
            text: AppStrings.medicalSafetyBanner,
            icon: Icons.medical_information_outlined,
          ),
          const SizedBox(height: 14),
          const PranaCard(
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Does accepting a request mean I am cleared to donate?'),
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'No. Accepting in PRANARAKT only signals willingness to be contacted. Final donor eligibility, hemoglobin check, medical history review, and cross-matching are always performed by licensed blood-centre staff.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const PranaCard(
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Are real WhatsApp messages or OTPs sent?'),
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'No. This frontend phase simulates OTPs, WhatsApp alerts, and webhooks locally with mock Gujarat data. Sensitive screening outcomes are never included in WhatsApp messages.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const PranaCard(
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text('Who can approve hospitals and public camps?'),
              children: [
                Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'Only Platform Admins verify hospital/blood bank registrations, organizer accounts, and public camp announcements. Actual blood collection requires authorized blood centres.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PranaCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Contact PRANARAKT Support (Demo)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: msgCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    hintText: 'Describe coordination or technical feedback...',
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    if (msgCtrl.text.trim().isEmpty) return;
                    msgCtrl.clear();
                    AppFormatters.showSnack(
                      context,
                      'Support ticket logged locally (Demo).',
                      isSuccess: true,
                    );
                  },
                  child: const Text('Submit Support Inquiry'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
