import 'package:material_ui/material_ui.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/user_model.dart';
import '../../services/app_state.dart';

class DonorHealthQuestionnaireScreen extends StatefulWidget {
  const DonorHealthQuestionnaireScreen({super.key});

  @override
  State<DonorHealthQuestionnaireScreen> createState() =>
      _DonorHealthQuestionnaireScreenState();
}

class _DonorHealthQuestionnaireScreenState
    extends State<DonorHealthQuestionnaireScreen> {
  bool _feelingWell = true;
  bool _recentFever = false;
  bool _recentMeds = false;
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final q = PranaScope.of(context).currentUser?.donorProfile?.healthQuestionnaire;
      if (q != null && mounted) {
        setState(() {
          _feelingWell = q.feelingWellToday;
          _recentFever = q.recentFeverOrInfection;
          _recentMeds = q.recentMedicationOrSurgery;
          _notesCtrl.text = q.notes;
        });
      }
    });
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Health Questionnaire (Self-Reported)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SafetyDisclaimerBanner(
            text:
                'This self-reported questionnaire is shared only for professional blood-centre review. PRANARAKT never issues automated medical eligibility clearance or rejection.',
            isWarning: true,
          ),
          const SizedBox(height: 14),
          PranaCard(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Feeling generally well today'),
                  value: _feelingWell,
                  onChanged: (v) => setState(() => _feelingWell = v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Recent fever, cold, or active infection'),
                  value: _recentFever,
                  onChanged: (v) => setState(() => _recentFever = v),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Recent medication, vaccination, or surgery'),
                  value: _recentMeds,
                  onChanged: (v) => setState(() => _recentMeds = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Additional Notes for Medical Officer Review',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              state.submitHealthQuestionnaire(
                HealthQuestionnaire(
                  feelingWellToday: _feelingWell,
                  recentFeverOrInfection: _recentFever,
                  recentMedicationOrSurgery: _recentMeds,
                  updatedAt: DateTime.now(),
                  notes: _notesCtrl.text.trim(),
                ),
              );
              AppFormatters.showSnack(
                context,
                'Self-reported questionnaire saved for blood-centre review.',
                isSuccess: true,
              );
              Navigator.of(context).pop();
            },
            child: const Text('Save for Professional Review'),
          ),
        ],
      ),
    );
  }
}
