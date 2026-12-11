import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/blood_constants.dart';
import '../../core/utils/formatters.dart';
import '../../models/whatsapp_model.dart';
import '../../services/app_state.dart';

class WhatsAppConversationScreen extends StatefulWidget {
  const WhatsAppConversationScreen({super.key, required this.message});

  final WhatsAppMessage message;

  @override
  State<WhatsAppConversationScreen> createState() =>
      _WhatsAppConversationScreenState();
}

class _WhatsAppConversationScreenState
    extends State<WhatsAppConversationScreen> {
  late WhatsAppMessage _msg;

  @override
  void initState() {
    super.initState();
    _msg = widget.message;
  }

  @override
  Widget build(BuildContext context) {
    final state = PranaScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.whatsappGreen,
        foregroundColor: AppColors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _msg.recipientName,
              style: const TextStyle(fontSize: 15.5, color: Colors.white),
            ),
            const Text(
              'PRANARAKT Verified Demo Business Account',
              style: TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: Container(
        color: isDark ? AppColors.whatsappChatBgDark : AppColors.whatsappChatBg,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              color: AppColors.nearBlack.withValues(alpha: 0.85),
              child: const Text(
                'SIMULATED WHATSAPP CONVERSATION PREVIEW — Frontend mock only. Sensitive screening results are never shown here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 310),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.whatsappBubbleOutDark
                              : AppColors.whatsappBubbleOut,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _msg.body,
                              style: const TextStyle(fontSize: 13.5, height: 1.4),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  AppFormatters.formatTime(_msg.timestamp),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(width: 6),
                                Icon(
                                  _msg.status == WhatsAppDeliveryStatus.failed
                                      ? Icons.error_outline
                                      : Icons.done_all_rounded,
                                  size: 15,
                                  color: _msg.status ==
                                          WhatsAppDeliveryStatus.failed
                                      ? AppColors.error
                                      : AppColors.info,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_msg.simulatedResponse != null) ...[
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 280),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurfaceElevated
                                : AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _msg.simulatedResponse!,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Note: Acceptance confirms willingness to be contacted only.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (_msg.simulatedResponse == null)
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  color: isDark ? AppColors.darkSurface : AppColors.white,
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            state.simulateWhatsAppReply(
                              messageId: _msg.id,
                              accept: false,
                            );
                            setState(() {
                              _msg = _msg.copyWith(
                                status: WhatsAppDeliveryStatus.responded,
                                simulatedResponse:
                                    'DECLINE — Unable to donate right now',
                              );
                            });
                          },
                          child: const Text('Simulate DECLINE'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.whatsappGreen,
                          ),
                          onPressed: () {
                            state.simulateWhatsAppReply(
                              messageId: _msg.id,
                              accept: true,
                            );
                            setState(() {
                              _msg = _msg.copyWith(
                                status: WhatsAppDeliveryStatus.responded,
                                simulatedResponse:
                                    'ACCEPT — Willing to be contacted',
                              );
                            });
                          },
                          child: const Text('Simulate ACCEPT'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
