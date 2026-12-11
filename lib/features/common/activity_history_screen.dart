import 'package:material_ui/material_ui.dart';
import '../../core/widgets/common_widgets.dart';
import '../../services/app_state.dart';

class ActivityHistoryScreen extends StatelessWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final activities = PranaScope.of(context).activityHistory;

    return Scaffold(
      appBar: AppBar(title: const Text('Session Activity History')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: activities.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) => PranaCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.history_toggle_off_rounded, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  activities[index],
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
