import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _searchCtrl = TextEditingController();
  UserRole? _roleFilter;
  bool _onlyFlagged = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final q = _searchCtrl.text.trim().toLowerCase();

    final users = state.users.where((u) {
      if (_roleFilter != null && u.role != _roleFilter) return false;
      if (_onlyFlagged && !u.isFlagged && !u.isSuspended) return false;
      if (q.isNotEmpty) {
        return u.name.toLowerCase().contains(q) ||
            u.city.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Search users by name, city, or email...',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const Text('All Roles'),
                selected: _roleFilter == null,
                onSelected: (_) => setState(() => _roleFilter = null),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Flagged / Suspended'),
                selected: _onlyFlagged,
                onSelected: (v) => setState(() => _onlyFlagged = v),
              ),
              const SizedBox(width: 8),
              for (final r in UserRole.values) ...[
                ChoiceChip(
                  label: Text(r.shortLabel),
                  selected: _roleFilter == r,
                  onSelected: (_) => setState(
                    () => _roleFilter = _roleFilter == r ? null : r,
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        for (final u in users) ...[
          PranaCard(
            borderColor: u.isFlagged || u.isSuspended
                ? AppColors.error.withValues(alpha: 0.4)
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: AppColors.softRed,
                      child: Text(
                        u.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primaryRed,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(u.name,
                              style: Theme.of(context).textTheme.titleSmall),
                          Text(
                            '${u.role.label} • ${u.area}, ${u.city}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (u.donorProfile != null)
                      BloodGroupBadge(
                          bloodGroup: u.donorProfile!.bloodGroup, size: 36),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    u.isVerified
                        ? StatusChip.success('Verified')
                        : StatusChip.warning('Pending'),
                    if (u.isSuspended) StatusChip.danger('Suspended'),
                    if (u.isFlagged) StatusChip.danger('Flagged'),
                    if (!u.isActive) StatusChip.neutral('Deactivated'),
                  ],
                ),
                if (u.flagReason != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Report Note: ${u.flagReason}',
                    style: const TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ],
                if (u.role != UserRole.admin) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          state.toggleUserFlag(u.id);
                          AppFormatters.showSnack(
                            context,
                            'Updated user review flag.',
                          );
                        },
                        child: Text(u.isFlagged ? 'Clear Flag' : 'Flag User'),
                      ),
                      TextButton(
                        onPressed: () {
                          state.toggleUserSuspension(u.id);
                          AppFormatters.showSnack(
                            context,
                            u.isSuspended
                                ? 'User reinstated.'
                                : 'User suspended in local state.',
                          );
                        },
                        child: Text(
                          u.isSuspended ? 'Reinstate' : 'Suspend',
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
