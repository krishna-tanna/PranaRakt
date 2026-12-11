import 'package:material_ui/material_ui.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';
import 'request_detail_tracking_screen.dart';

class CreateRequestScreen extends StatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  State<CreateRequestScreen> createState() => _CreateRequestScreenState();
}

class _CreateRequestScreenState extends State<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _patientRefCtrl = TextEditingController();
  final _hospitalCtrl = TextEditingController(
    text: 'Saurashtra Jeevan Blood Centre & Hospital',
  );
  final _addressCtrl = TextEditingController(
    text: 'Near Civil Hospital Chowk, Jamnagar Road',
  );
  final _cityCtrl = TextEditingController(text: 'Rajkot');
  final _phoneCtrl = TextEditingController(text: '+91 98000 20101');
  final _instructionsCtrl = TextEditingController();

  BloodGroup _bloodGroup = BloodGroup.oPos;
  BloodComponent _component = BloodComponent.prbc;
  UrgencyLevel _urgency = UrgencyLevel.high;
  int _units = 2;
  DateTime _requiredBy = DateTime.now().add(const Duration(hours: 6));

  @override
  void dispose() {
    _patientRefCtrl.dispose();
    _hospitalCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _phoneCtrl.dispose();
    _instructionsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickRequiredDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _requiredBy,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_requiredBy),
    );
    if (time == null) return;
    setState(() {
      _requiredBy = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final state = PranaScope.of(context);
    final isDup = state.checkPotentialDuplicateRequest(
      bloodGroup: _bloodGroup,
      component: _component,
      hospitalName: _hospitalCtrl.text.trim(),
    );

    final ok = await showConfirmDialog(
      context,
      title: isDup
          ? 'Possible Duplicate Request Detected'
          : 'Submit Emergency Blood Request?',
      message: isDup
          ? 'An active ${_bloodGroup.label} ${_component.label} request already exists for ${_hospitalCtrl.text.trim()}. Proceed only if this is a separate patient requirement.'
          : 'PRANARAKT will match nearby consenting donors within ${state.config.defaultMatchingRadiusKm.toStringAsFixed(0)} km and dispatch simulated WhatsApp alerts.',
      confirmLabel: 'Submit & Match',
    );
    if (!ok || !mounted) return;

    final created = state.createBloodRequest(
      patientReference: _patientRefCtrl.text.trim(),
      bloodGroup: _bloodGroup,
      component: _component,
      unitsRequired: _units,
      urgency: _urgency,
      requiredBy: _requiredBy,
      hospitalName: _hospitalCtrl.text.trim(),
      hospitalAddress: _addressCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      contactPhone: _phoneCtrl.text.trim(),
      instructions: _instructionsCtrl.text.trim(),
      isSos: _urgency == UrgencyLevel.critical,
    );

    AppFormatters.showSnack(
      context,
      'Request ${created.id} submitted • ${created.matches.length} donor(s) matched!',
      isSuccess: true,
    );

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RequestDetailTrackingScreen(requestId: created.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SafetyDisclaimerBanner(
            text:
                'Urgency prioritizes coordination notifications only—not medical compatibility. Hospital blood bank cross-matching remains mandatory.',
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _patientRefCtrl,
            decoration: const InputDecoration(
              labelText: 'Patient / Case Reference (avoid sensitive diagnoses)',
              hintText: 'e.g. Ward ICU-2 / Case #RJT-910',
            ),
            validator: (v) =>
                AppFormatters.validateRequired(v, 'Patient/Case reference'),
          ),
          const SizedBox(height: 14),
          Text('Required Blood Group',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final g in BloodGroup.values)
                ChoiceChip(
                  label: Text(g.label),
                  selected: _bloodGroup == g,
                  onSelected: (_) => setState(() => _bloodGroup = g),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text('Blood Component',
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in BloodComponent.values)
                ChoiceChip(
                  label: Text(c.label),
                  selected: _component == c,
                  onSelected: (_) => setState(() => _component = c),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  initialValue: _units,
                  decoration: const InputDecoration(labelText: 'Units Required'),
                  items: [
                    for (int i = 1; i <= 6; i++)
                      DropdownMenuItem(value: i, child: Text('$i Unit(s)')),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _units = v);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<UrgencyLevel>(
                  initialValue: _urgency,
                  decoration: const InputDecoration(labelText: 'Urgency'),
                  items: [
                    for (final u in UrgencyLevel.values)
                      DropdownMenuItem(value: u, child: Text(u.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _urgency = v);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PranaCard(
            onTap: _pickRequiredDateTime,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.event_rounded),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Required By Date & Time',
                          style: TextStyle(fontSize: 12)),
                      Text(AppFormatters.formatDateTime(_requiredBy),
                          style: Theme.of(context).textTheme.titleSmall),
                    ],
                  ),
                ),
                const Text('Select'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _hospitalCtrl,
            decoration: const InputDecoration(
              labelText: 'Hospital / Blood Bank Name',
            ),
            validator: (v) =>
                AppFormatters.validateRequired(v, 'Hospital name'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _addressCtrl,
            decoration: const InputDecoration(labelText: 'Hospital Address'),
            validator: (v) =>
                AppFormatters.validateRequired(v, 'Hospital address'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (v) => AppFormatters.validateRequired(v, 'City'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Contact Phone'),
                  validator: AppFormatters.validatePhone,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _instructionsCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Additional Coordination Instructions',
              hintText: 'Blood bank reception desk details, ID requirement...',
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.send_rounded),
            label: const Text('Submit & Find Nearby Donors'),
          ),
        ],
      ),
    );
  }
}
