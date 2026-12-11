import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common_widgets.dart';
import '../../models/whatsapp_model.dart';
import '../../services/app_state.dart';
import 'whatsapp_conversation_screen.dart';

class WhatsAppCentreScreen extends StatefulWidget {
  const WhatsAppCentreScreen({super.key});

  @override
  State<WhatsAppCentreScreen> createState() => _WhatsAppCentreScreenState();
}

class _WhatsAppCentreScreenState extends State<WhatsAppCentreScreen> {
  WhatsAppMessageCategory? _categoryFilter;
  WhatsAppDeliveryStatus? _statusFilter;

  void _openComposePreviewDialog(BuildContext context) {
    final state = PranaScope.of(context);
    final recipientCtrl = TextEditingController(text: 'Demo Local Donor Group');
    final bodyCtrl = TextEditingController(
      text:
          'PRANARAKT Reminder: Upcoming Blood Donation Camp on Sunday 9:00 AM at Race Course Pavilion, Rajkot with Saurashtra Jeevan Blood Centre.',
    );
    var cat = WhatsAppMessageCategory.campUpdate;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            6,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Simulate WhatsApp Message Dispatch',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                const SafetyDisclaimerBanner(
                  text: AppStrings.whatsappPrivacyRule,
                  isWarning: true,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<WhatsAppMessageCategory>(
                  initialValue: cat,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in WhatsAppMessageCategory.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (v) {
                    if (v != null) setSheetState(() => cat = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: recipientCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Recipient / Target Group (Demo)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Message Body Preview',
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.whatsappGreen,
                  ),
                  onPressed: () {
                    if (bodyCtrl.text.trim().isEmpty) return;
                    state.sendCustomSimulatedWhatsApp(
                      category: cat,
                      recipientName: recipientCtrl.text.trim(),
                      body: bodyCtrl.text.trim(),
                    );
                    Navigator.of(ctx).pop();
                    AppFormatters.showSnack(
                      context,
                      'Simulated WhatsApp message logged in history (demo only).',
                      isSuccess: true,
                    );
                  },
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Dispatch Simulated Message'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final user = state.currentUser;
    final allMsgs = state.whatsAppMessages;
    final filtered = allMsgs.where((m) {
      if (_categoryFilter != null && m.category != _categoryFilter) {
        return false;
      }
      if (_statusFilter != null && m.status != _statusFilter) {
        return false;
      }
      return true;
    }).toList();

    final deliveredCount = allMsgs
        .where((m) =>
            m.status == WhatsAppDeliveryStatus.delivered ||
            m.status == WhatsAppDeliveryStatus.responded)
        .length;
    final failedCount = allMsgs
        .where((m) => m.status == WhatsAppDeliveryStatus.failed)
        .length;
    final respondedCount = allMsgs
        .where((m) => m.status == WhatsAppDeliveryStatus.responded)
        .length;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('WhatsApp Centre (Simulated)'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Message Logs'),
              Tab(text: 'Templates'),
              Tab(text: 'Preferences'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: AppColors.whatsappGreen,
          foregroundColor: AppColors.white,
          onPressed: () => _openComposePreviewDialog(context),
          icon: const Icon(Icons.add_comment_rounded),
          label: const Text('Preview & Send'),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Message History & Delivery Tracking
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
              children: [
                const DemoModeBanner(
                  label: 'SIMULATED WHATSAPP BUSINESS PLATFORM',
                ),
                const SizedBox(height: 10),
                const SafetyDisclaimerBanner(
                  text:
                      'Simulated Frontend Only: No real WhatsApp messages are sent. Sensitive screening results or diagnoses are never included in WhatsApp messages.',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        label: 'Delivered',
                        value: '$deliveredCount',
                        icon: Icons.done_all_rounded,
                        color: AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        label: 'Responded',
                        value: '$respondedCount',
                        icon: Icons.reply_all_rounded,
                        color: AppColors.info,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: StatCard(
                        label: 'Failed',
                        value: '$failedCount',
                        icon: Icons.error_outline_rounded,
                        color: AppColors.error,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All Categories'),
                        selected: _categoryFilter == null,
                        onSelected: (_) =>
                            setState(() => _categoryFilter = null),
                      ),
                      const SizedBox(width: 8),
                      for (final c in WhatsAppMessageCategory.values) ...[
                        FilterChip(
                          label: Text(c.label),
                          selected: _categoryFilter == c,
                          onSelected: (_) => setState(() =>
                              _categoryFilter = _categoryFilter == c ? null : c),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final s in WhatsAppDeliveryStatus.values) ...[
                        ChoiceChip(
                          label: Text(s.label),
                          selected: _statusFilter == s,
                          onSelected: (_) => setState(() =>
                              _statusFilter = _statusFilter == s ? null : s),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (filtered.isEmpty)
                  const EmptyStateView(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: 'No matching simulated messages',
                    subtitle: 'Try clearing category or delivery status filters.',
                  )
                else
                  for (final msg in filtered) ...[
                    _WhatsAppLogCard(
                      message: msg,
                      onOpenPreview: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                WhatsAppConversationScreen(message: msg),
                          ),
                        );
                      },
                      onRetry: () {
                        state.retryWhatsAppMessage(msg.id);
                        AppFormatters.showSnack(
                          context,
                          'Simulated retry succeeded for ${msg.id}.',
                          isSuccess: true,
                        );
                      },
                      onSimReply: (accept) {
                        state.simulateWhatsAppReply(
                          messageId: msg.id,
                          accept: accept,
                        );
                        AppFormatters.showSnack(
                          context,
                          'Simulated inbound ${accept ? "ACCEPT" : "DECLINE"} logged.',
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),

            // Tab 2: Approved Message Templates
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SafetyDisclaimerBanner(
                  text:
                      'Template Preparation: Structured templates ready for future WhatsApp Business Platform / Meta Cloud API approval.',
                ),
                const SizedBox(height: 14),
                for (final tpl in state.whatsAppTemplates) ...[
                  PranaCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                tpl.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                            StatusChip(
                              label: tpl.category.label,
                              color: AppColors.whatsappGreen,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.whatsappBubbleOut,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            tpl.previewBody,
                            style: const TextStyle(
                              color: AppColors.nearBlack,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(
                              Icons.shield_outlined,
                              size: 15,
                              color: AppColors.primaryRed,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                tpl.privacyNote,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),

            // Tab 3: WhatsApp Verification & Consent Preferences
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                PranaCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFFE7FFDB),
                            child: Icon(
                              Icons.verified_outlined,
                              color: AppColors.whatsappGreen,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'WhatsApp Mobile Verification',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  user?.phone ?? '+91 98000 10101',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          user?.whatsappVerified ?? false
                              ? StatusChip.success('Verified (Demo)')
                              : StatusChip.warning('Unverified'),
                        ],
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          state.updatePrivacyAndWhatsApp(
                            whatsappVerified: !(user?.whatsappVerified ?? true),
                          );
                          AppFormatters.showSnack(
                            context,
                            'Simulated WhatsApp verification status toggled.',
                          );
                        },
                        icon: const Icon(Icons.qr_code_2_rounded),
                        label: Text(
                          (user?.whatsappVerified ?? true)
                              ? 'Re-verify WhatsApp Number (Demo)'
                              : 'Verify WhatsApp Number Now (Demo)',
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
                        title: const Text('Enable WhatsApp Notifications'),
                        subtitle: const Text(
                          'Receive emergency requests, camp reminders & secure portal alerts',
                        ),
                        value: user?.whatsappOptIn ?? true,
                        onChanged: (v) => state.updatePrivacyAndWhatsApp(
                          whatsappOptIn: v,
                        ),
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Contact Sharing Consent'),
                        subtitle: const Text(
                          'Share phone number only after explicit Accept response',
                        ),
                        value: user?.contactConsent ?? true,
                        onChanged: (v) => state.updatePrivacyAndWhatsApp(
                          contactConsent: v,
                        ),
                      ),
                      const Divider(),
                      SwitchListTile(
                        title: const Text('Approximate Area Matching Consent'),
                        subtitle: const Text(
                          'Used to filter 5–7 km emergency alerts without sharing exact address',
                        ),
                        value: user?.locationConsent ?? true,
                        onChanged: (v) => state.updatePrivacyAndWhatsApp(
                          locationConsent: v,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _WhatsAppLogCard extends StatelessWidget {
  const _WhatsAppLogCard({
    required this.message,
    required this.onOpenPreview,
    required this.onRetry,
    required this.onSimReply,
  });

  final WhatsAppMessage message;
  final VoidCallback onOpenPreview;
  final VoidCallback onRetry;
  final ValueChanged<bool> onSimReply;

  @override
  Widget build(BuildContext context) {
    final StatusChip statusChip;
    switch (message.status) {
      case WhatsAppDeliveryStatus.sent:
        statusChip = StatusChip.neutral('Sent');
      case WhatsAppDeliveryStatus.delivered:
        statusChip = StatusChip.success('Delivered', icon: Icons.done_all);
      case WhatsAppDeliveryStatus.failed:
        statusChip = StatusChip.danger('Failed', icon: Icons.error_outline);
      case WhatsAppDeliveryStatus.responded:
        statusChip = const StatusChip(
          label: 'Response Received',
          color: AppColors.info,
          backgroundColor: AppColors.infoBg,
          icon: Icons.reply_rounded,
        );
    }

    return PranaCard(
      onTap: onOpenPreview,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${message.recipientName} • ${message.recipientRoleLabel}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              statusChip,
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${message.category.label} • ${message.recipientPhoneMasked} • ${AppFormatters.timeAgo(message.timestamp)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.whatsappBubbleOutDark
                  : AppColors.whatsappBubbleOut,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              message.body,
              style: const TextStyle(fontSize: 12.5, height: 1.38),
            ),
          ),
          if (message.simulatedResponse != null) ...[
            const SizedBox(height: 8),
            Text(
              'Simulated Reply: ${message.simulatedResponse}',
              style: const TextStyle(
                color: AppColors.info,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
          if (message.failureReason != null) ...[
            const SizedBox(height: 6),
            Text(
              'Failure: ${message.failureReason}',
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ],
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              TextButton.icon(
                onPressed: onOpenPreview,
                icon: const Icon(Icons.chat_outlined, size: 16),
                label: const Text('Chat Preview'),
              ),
              if (message.status == WhatsAppDeliveryStatus.failed)
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Retry Send'),
                ),
              if (message.category == WhatsAppMessageCategory.emergencyAlert &&
                  message.status == WhatsAppDeliveryStatus.delivered) ...[
                TextButton(
                  onPressed: () => onSimReply(true),
                  child: const Text('Sim ACCEPT'),
                ),
                TextButton(
                  onPressed: () => onSimReply(false),
                  child: const Text('Sim DECLINE'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
