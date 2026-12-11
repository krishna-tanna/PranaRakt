import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final cfg = state.config;

    final totalReqs = state.requests.length;
    final completed = state.requests
        .where((r) => r.status == RequestStatus.completed)
        .length;
    final suspicious = state.requests.where((r) => r.isSuspicious).toList();
    final totalMatched =
        state.requests.fold<int>(0, (s, r) => s + r.matches.length);
    final acceptedMatched =
        state.requests.fold<int>(0, (s, r) => s + r.acceptedCount);
    final responseRate =
        totalMatched == 0 ? 0.0 : (acceptedMatched / totalMatched) * 100;
    final waSuccess = state.whatsAppMessages
        .where((m) => m.status != WhatsAppDeliveryStatus.failed)
        .length;
    final waTotal = state.whatsAppMessages.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Platform Analytics & Demand Summary',
          subtitle: 'Gujarat demo metrics across requests, camps & WhatsApp',
        ),
        const SizedBox(height: 10),
        PranaCard(
          child: Column(
            children: [
              _metricBar(
                context,
                'Request Completion Rate',
                '$completed / $totalReqs',
                totalReqs == 0 ? 0 : completed / totalReqs,
                AppColors.success,
              ),
              const SizedBox(height: 12),
              _metricBar(
                context,
                'Donor Willing-to-Contact Rate',
                '${responseRate.toStringAsFixed(0)}%',
                totalMatched == 0 ? 0 : acceptedMatched / totalMatched,
                AppColors.info,
              ),
              const SizedBox(height: 12),
              _metricBar(
                context,
                'Simulated WhatsApp Delivery Success',
                '$waSuccess / $waTotal',
                waTotal == 0 ? 0 : waSuccess / waTotal,
                AppColors.whatsappGreen,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(
          title: 'Duplicate / Suspicious Request Flags',
        ),
        const SizedBox(height: 8),
        if (suspicious.isEmpty)
          const PranaCard(child: Text('No suspicious requests flagged.'))
        else
          for (final r in suspicious) ...[
            PranaCard(
              borderColor: AppColors.error.withValues(alpha: 0.4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${r.id} • ${r.hospitalName}',
                            style: Theme.of(context).textTheme.titleSmall),
                        Text(
                          '${r.requesterName} (${r.city}) • ${r.isDuplicateWarning ? "Duplicate warning" : "Flagged"}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => state.flagRequestSuspicious(r.id, false),
                    child: const Text('Resolve'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        const SizedBox(height: 14),
        const SectionHeader(
          title: 'Platform Demo Configuration',
          subtitle: 'Adjust matching radius, expiry window, and WhatsApp alerts',
        ),
        const SizedBox(height: 8),
        PranaCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Default Matching Radius: ${cfg.defaultMatchingRadiusKm.toStringAsFixed(0)} km',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Slider(
                value: cfg.defaultMatchingRadiusKm,
                min: 5,
                max: 10,
                divisions: 5,
                label: '${cfg.defaultMatchingRadiusKm.toInt()} km',
                onChanged: (v) => state.updatePlatformConfig(
                  cfg.copyWith(defaultMatchingRadiusKm: v),
                ),
              ),
              Text(
                'Request Expiry Window: ${cfg.requestExpiryHours} hours',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              Slider(
                value: cfg.requestExpiryHours.toDouble(),
                min: 6,
                max: 48,
                divisions: 7,
                label: '${cfg.requestExpiryHours}h',
                onChanged: (v) => state.updatePlatformConfig(
                  cfg.copyWith(requestExpiryHours: v.toInt()),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Simulated WhatsApp Dispatch Enabled'),
                value: cfg.whatsappAlertsEnabled,
                onChanged: (v) => state.updatePlatformConfig(
                  cfg.copyWith(whatsappAlertsEnabled: v),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        const SectionHeader(title: 'Simulated WhatsApp Webhook Logs'),
        const SizedBox(height: 8),
        for (final w in state.webhookLogs.take(5)) ...[
          PranaCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  w.success ? Icons.check_circle_outline : Icons.error_outline,
                  color: w.success ? AppColors.success : AppColors.error,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(w.eventType,
                          style: Theme.of(context).textTheme.titleSmall),
                      Text(w.payloadSummary,
                          style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Text(
                  AppFormatters.timeAgo(w.timestamp),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        const SizedBox(height: 14),
        const SectionHeader(title: 'Administrative Audit Logs'),
        const SizedBox(height: 8),
        for (final log in state.auditLogs) ...[
          PranaCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(log.action, style: Theme.of(context).textTheme.titleSmall),
                Text(
                  '${log.target} • ${log.actorName} • ${AppFormatters.formatDateTime(log.timestamp)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _metricBar(
    BuildContext context,
    String title,
    String value,
    double ratio,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child:
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
            ),
            Text(
              value,
              style: TextStyle(fontWeight: FontWeight.w700, color: color),
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: ratio.clamp(0.0, 1.0),
          minHeight: 8,
          backgroundColor: color.withValues(alpha: 0.14),
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
      ],
    );
  }
}
