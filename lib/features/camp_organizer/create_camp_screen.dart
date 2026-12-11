import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/user_model.dart';
import '../../services/app_state.dart';

class CreateCampScreen extends StatefulWidget {
  const CreateCampScreen({super.key});

  @override
  State<CreateCampScreen> createState() => _CreateCampScreenState();
}

class _CreateCampScreenState extends State<CreateCampScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _purposeCtrl = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController(text: 'Rajkot');
  final _phoneCtrl = TextEditingController(text: '+91 98000 40101');
  final _capacityCtrl = TextEditingController(text: '100');
  final _startCtrl = TextEditingController(text: '09:00 AM');
  final _endCtrl = TextEditingController(text: '03:00 PM');

  DateTime _campDate = DateTime.now().add(const Duration(days: 10));
  DateTime _deadline = DateTime.now().add(const Duration(days: 9));
  String _posterLabel = 'No banner attached (optional demo)';
  String? _selectedCentreId;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _purposeCtrl.dispose();
    _venueCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _phoneCtrl.dispose();
    _capacityCtrl.dispose();
    _startCtrl.dispose();
    _endCtrl.dispose();
    super.dispose();
  }

  void _previewAndSubmit(AppUser selectedCentre) {
    if (!_formKey.currentState!.validate()) return;
    final state = PranaScope.of(context);
    final cap = int.tryParse(_capacityCtrl.text.trim()) ?? 100;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Camp Preview', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 10),
            Text(_titleCtrl.text.trim(),
                style: Theme.of(ctx).textTheme.titleMedium),
            Text(
                '${AppFormatters.formatDate(_campDate)} • ${_startCtrl.text} – ${_endCtrl.text}'),
            Text('${_venueCtrl.text.trim()}, ${_cityCtrl.text.trim()}'),
            Text(
                'Partner Blood Centre: ${selectedCentre.institutionProfile!.institutionName}'),
            Text('Capacity: $cap donors'),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () {
                final created = state.createCamp(
                  title: _titleCtrl.text,
                  description: _descCtrl.text,
                  purpose: _purposeCtrl.text,
                  date: _campDate,
                  startTime: _startCtrl.text.trim(),
                  endTime: _endCtrl.text.trim(),
                  venue: _venueCtrl.text,
                  address: _addressCtrl.text,
                  city: _cityCtrl.text,
                  contactPhone: _phoneCtrl.text,
                  capacity: cap,
                  registrationDeadline: _deadline,
                  partnerBloodCentre: selectedCentre,
                );
                Navigator.of(ctx).pop();
                _titleCtrl.clear();
                _descCtrl.clear();
                _purposeCtrl.clear();
                _venueCtrl.clear();
                _addressCtrl.clear();
                AppFormatters.showSnack(
                  context,
                  'Camp ${created.id} submitted for Admin approval!',
                  isSuccess: true,
                );
              },
              child: const Text('Submit for Admin Approval'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final centres = state.verifiedHospitals;
    if (centres.isEmpty) {
      return const EmptyStateView(
        icon: Icons.local_hospital_outlined,
        title: 'No Verified Blood Centres Available',
        subtitle:
            'Camp collection requires a verified participating blood centre.',
      );
    }

    _selectedCentreId ??= centres.first.id;
    final selectedCentre = centres.firstWhere(
      (c) => c.id == _selectedCentreId,
      orElse: () => centres.first,
    );

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SafetyDisclaimerBanner(
            text:
                'Public camp listings require Admin approval and partnership with a licensed blood centre.',
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Camp Title'),
            validator: (v) => AppFormatters.validateRequired(v, 'Camp title'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _purposeCtrl,
            decoration: const InputDecoration(labelText: 'Purpose / Cause'),
            validator: (v) => AppFormatters.validateRequired(v, 'Purpose'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descCtrl,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Camp Description'),
            validator: (v) => AppFormatters.validateRequired(v, 'Description'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: selectedCentre.id,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Participating Authorized Blood Centre',
            ),
            items: [
              for (final c in centres)
                DropdownMenuItem(
                  value: c.id,
                  child: Text(
                    c.institutionProfile!.institutionName,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (v) => setState(() => _selectedCentreId = v),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PranaCard(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _campDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 180)),
                    );
                    if (d != null) setState(() => _campDate = d);
                  },
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Camp Date', style: TextStyle(fontSize: 11.5)),
                      Text(AppFormatters.formatDate(_campDate),
                          style: Theme.of(context).textTheme.titleSmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PranaCard(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _deadline,
                      firstDate: DateTime.now(),
                      lastDate: _campDate,
                    );
                    if (d != null) setState(() => _deadline = d);
                  },
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Reg. Deadline',
                          style: TextStyle(fontSize: 11.5)),
                      Text(AppFormatters.formatDate(_deadline),
                          style: Theme.of(context).textTheme.titleSmall),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _startCtrl,
                  decoration: const InputDecoration(labelText: 'Start Time'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _endCtrl,
                  decoration: const InputDecoration(labelText: 'End Time'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _venueCtrl,
            decoration: const InputDecoration(labelText: 'Venue Name'),
            validator: (v) => AppFormatters.validateRequired(v, 'Venue'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _addressCtrl,
            decoration: const InputDecoration(labelText: 'Venue Address'),
            validator: (v) => AppFormatters.validateRequired(v, 'Address'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(labelText: 'City'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextFormField(
                  controller: _capacityCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Capacity'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phoneCtrl,
            decoration: const InputDecoration(labelText: 'Contact Phone'),
            validator: AppFormatters.validatePhone,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              setState(() => _posterLabel = 'Camp_Banner_Rajkot_Demo.png');
              AppFormatters.showSnack(
                context,
                'Simulated poster image attached.',
              );
            },
            icon: const Icon(Icons.image_outlined, color: AppColors.primaryRed),
            label: Text('Poster Upload UI: $_posterLabel'),
          ),
          const SizedBox(height: 18),
          ElevatedButton.icon(
            onPressed: () => _previewAndSubmit(selectedCentre),
            icon: const Icon(Icons.preview_rounded),
            label: const Text('Preview & Submit for Approval'),
          ),
        ],
      ),
    );
  }
}
