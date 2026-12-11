import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/inventory_model.dart';
import '../../services/app_state.dart';

class HospitalInventoryScreen extends StatefulWidget {
  const HospitalInventoryScreen({super.key});

  @override
  State<HospitalInventoryScreen> createState() =>
      _HospitalInventoryScreenState();
}

class _HospitalInventoryScreenState extends State<HospitalInventoryScreen> {
  BloodComponent? _componentFilter;

  void _openEditDialog(BuildContext context, {InventoryRecord? existing}) {
    final state = PranaScope.of(context);
    final user = state.currentUser!;
    BloodGroup bg = existing?.bloodGroup ?? BloodGroup.oPos;
    BloodComponent comp = existing?.component ?? BloodComponent.prbc;
    final unitsCtrl =
        TextEditingController(text: '${existing?.unitsAvailable ?? 5}');
    final threshCtrl = TextEditingController(
      text:
          '${existing?.lowStockThreshold ?? state.config.defaultLowStockThreshold}',
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(existing == null ? 'Add Stock Record' : 'Update Stock'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<BloodGroup>(
                  initialValue: bg,
                  decoration: const InputDecoration(labelText: 'Blood Group'),
                  items: [
                    for (final g in BloodGroup.values)
                      DropdownMenuItem(value: g, child: Text(g.label)),
                  ],
                  onChanged: existing != null
                      ? null
                      : (v) {
                          if (v != null) setDialogState(() => bg = v);
                        },
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<BloodComponent>(
                  initialValue: comp,
                  decoration: const InputDecoration(labelText: 'Component'),
                  items: [
                    for (final c in BloodComponent.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: existing != null
                      ? null
                      : (v) {
                          if (v != null) setDialogState(() => comp = v);
                        },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: unitsCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Available Units'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: threshCtrl,
                  keyboardType: TextInputType.number,
                  decoration:
                      const InputDecoration(labelText: 'Low-Stock Threshold'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final u = int.tryParse(unitsCtrl.text.trim()) ?? 0;
                final t = int.tryParse(threshCtrl.text.trim()) ?? 4;
                state.upsertInventory(
                  institutionId: user.id,
                  institutionName: user.institutionProfile!.institutionName,
                  bloodGroup: bg,
                  component: comp,
                  unitsAvailable: u < 0 ? 0 : u,
                  lowStockThreshold: t < 1 ? 1 : t,
                );
                Navigator.of(ctx).pop();
                AppFormatters.showSnack(
                  context,
                  'Demo stock updated for ${bg.label} ${comp.label}.',
                  isSuccess: true,
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    final isVerified = user?.institutionProfile?.verificationStatus ==
        VerificationStatus.verified;
    final records = state.inventory.where((i) {
      if (i.institutionId != user?.id) return false;
      if (_componentFilter != null && i.component != _componentFilter) {
        return false;
      }
      return true;
    }).toList();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(
            tabs: [
              Tab(text: 'Component Stock'),
              Tab(text: 'Inventory History'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const SafetyDisclaimerBanner(
                      text:
                          'Demo / Institution-Reported Data Only. Stock release requires authorized screening & cross-matching.',
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                FilterChip(
                                  label: const Text('All'),
                                  selected: _componentFilter == null,
                                  onSelected: (_) =>
                                      setState(() => _componentFilter = null),
                                ),
                                const SizedBox(width: 8),
                                for (final c in BloodComponent.values) ...[
                                  FilterChip(
                                    label: Text(c.label),
                                    selected: _componentFilter == c,
                                    onSelected: (_) => setState(() =>
                                        _componentFilter =
                                            _componentFilter == c ? null : c),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: isVerified
                              ? () => _openEditDialog(context)
                              : null,
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Add'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (records.isEmpty)
                      const EmptyStateView(
                        icon: Icons.inventory_2_outlined,
                        title: 'No inventory records',
                        subtitle:
                            'Add blood group & component stock for your institution.',
                      )
                    else
                      for (final item in records) ...[
                        PranaCard(
                          borderColor: item.isLowStock
                              ? AppColors.warning.withValues(alpha: 0.5)
                              : null,
                          child: Row(
                            children: [
                              BloodGroupBadge(
                                  bloodGroup: item.bloodGroup, size: 44),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item.component.label} • ${item.unitsAvailable} Units',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                    Text(
                                      'Threshold: ${item.lowStockThreshold}u • Updated ${AppFormatters.timeAgo(item.lastUpdated)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const SizedBox(height: 4),
                                    item.isLowStock
                                        ? StatusChip.warning('Low Stock')
                                        : StatusChip.success('Available (Demo)'),
                                  ],
                                ),
                              ),
                              if (isVerified) ...[
                                IconButton(
                                  tooltip: 'Edit units',
                                  icon: const Icon(Icons.edit_outlined),
                                  onPressed: () =>
                                      _openEditDialog(context, existing: item),
                                ),
                                IconButton(
                                  tooltip: 'Delete record',
                                  icon: const Icon(Icons.delete_outline,
                                      color: AppColors.error),
                                  onPressed: () =>
                                      state.deleteInventoryRecord(item.id),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
                ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.inventoryHistory.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final h = state.inventoryHistory[index];
                    return PranaCard(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          BloodGroupBadge(bloodGroup: h.bloodGroup, size: 36),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${h.component.label} (${h.deltaUnits >= 0 ? "+${h.deltaUnits}" : h.deltaUnits} units)',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                Text(h.reason,
                                    style:
                                        Theme.of(context).textTheme.bodySmall),
                              ],
                            ),
                          ),
                          Text(
                            AppFormatters.timeAgo(h.timestamp),
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
