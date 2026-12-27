import 'package:material_ui/material_ui.dart';

import '../../../domain/models/itinerary.dart';
import '../theme/app_theme.dart';

class HubFilterBar extends StatelessWidget {
  const HubFilterBar({
    super.key,
    required this.hubs,
    required this.selectedHubId,
    required this.statusText,
    required this.showReset,
    required this.onSelectHub,
    required this.onReset,
  });

  final List<HubInfo> hubs;
  final String? selectedHubId;
  final String statusText;
  final bool showReset;
  final ValueChanged<String?> onSelectHub;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.canvas,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.filter_list_rounded,
                size: 14,
                color: AppColors.forest,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  statusText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.amber,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (showReset)
                TextButton(
                  onPressed: onReset,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 28),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Reset',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.forest,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All Hubs'),
                  selected: selectedHubId == null,
                  onSelected: (_) => onSelectHub(null),
                ),
                for (final hub in hubs) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(hub.chipLabel),
                    selected: selectedHubId == hub.id,
                    onSelected: (_) => onSelectHub(hub.id),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
