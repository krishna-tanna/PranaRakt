enum NotificationCategory {
  emergency('Emergency'),
  camp('Camp'),
  donation('Donation'),
  followUp('Follow-Up'),
  system('System');

  const NotificationCategory(this.label);
  final String label;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.timestamp,
    this.isRead = false,
    this.isUrgent = false,
    this.targetRoleHint,
  });

  final String id;
  final String title;
  final String body;
  final NotificationCategory category;
  final DateTime timestamp;
  final bool isRead;
  final bool isUrgent;
  final String? targetRoleHint;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      category: category,
      timestamp: timestamp,
      isRead: isRead ?? this.isRead,
      isUrgent: isUrgent,
      targetRoleHint: targetRoleHint,
    );
  }
}
