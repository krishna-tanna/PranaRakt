import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/notification_model.dart';
import '../../services/app_state.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  NotificationCategory? _category;

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final list = state.notifications.where((n) {
      if (_category != null && n.category != _category) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Centre'),
        actions: [
          TextButton(
            onPressed: state.markAllNotificationsRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _category == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                const SizedBox(width: 8),
                for (final c in NotificationCategory.values) ...[
                  FilterChip(
                    label: Text(c.label),
                    selected: _category == c,
                    onSelected: (_) => setState(
                      () => _category = _category == c ? null : c,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const EmptyStateView(
                    icon: Icons.notifications_none_rounded,
                    title: 'No notifications in this category',
                    subtitle: 'Alerts, camp reminders, and updates appear here.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final n = list[index];
                      return PranaCard(
                        onTap: () => state.markNotificationRead(n.id),
                        borderColor: n.isRead
                            ? null
                            : AppColors.primaryRed.withValues(alpha: 0.4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: n.isUrgent
                                    ? AppColors.softRed
                                    : AppColors.infoBg,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _iconFor(n.category),
                                size: 20,
                                color: n.isUrgent
                                    ? AppColors.primaryRed
                                    : AppColors.info,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          n.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall,
                                        ),
                                      ),
                                      if (!n.isRead)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: AppColors.primaryRed,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    n.body,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${n.category.label} • ${AppFormatters.timeAgo(n.timestamp)}',
                                    style:
                                        Theme.of(context).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(NotificationCategory c) {
    switch (c) {
      case NotificationCategory.emergency:
        return Icons.emergency_rounded;
      case NotificationCategory.camp:
        return Icons.event_available_rounded;
      case NotificationCategory.donation:
        return Icons.volunteer_activism_rounded;
      case NotificationCategory.followUp:
        return Icons.health_and_safety_outlined;
      case NotificationCategory.system:
        return Icons.info_outline_rounded;
    }
  }
}
