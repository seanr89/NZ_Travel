import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/activity_type.dart';
import '../../../../domain/models/itinerary.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_filter_state.dart';
import '../../../core/widgets/progress_banner.dart';
import '../../home/view_models/trip_view_model.dart';

class ActivitiesTabView extends StatelessWidget {
  const ActivitiesTabView({super.key, required this.viewModel});

  final TripViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final activityHubs = viewModel.filteredActivityHubs;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        const SectionHeader(
          eyebrow: 'Explore by Hub & Type',
          title: 'Hikes, Wineries & Breweries',
        ),
        _ActivityTypeFilterBar(
          selectedType: viewModel.selectedActivityType,
          onSelectType: viewModel.selectActivityType,
        ),
        const SizedBox(height: 14),
        if (activityHubs.isNotEmpty) ...[
          _QuickOverviewCard(hubs: activityHubs),
          const SizedBox(height: 18),
        ],
        if (activityHubs.isEmpty)
          EmptyFilterState(
            message:
                'No activities match the current Hub and Activity Type filters.',
            onReset: viewModel.resetFilters,
          )
        else
          for (var i = 0; i < activityHubs.length; i++) ...[
            _ActivityHubSection(
              hub: activityHubs[i],
              activities: viewModel.activitiesForHub(activityHubs[i].hubId),
              viewModel: viewModel,
            ),
            if (i < activityHubs.length - 1) const SizedBox(height: 18),
          ],
      ],
    );
  }
}

class _ActivityTypeFilterBar extends StatelessWidget {
  const _ActivityTypeFilterBar({
    required this.selectedType,
    required this.onSelectType,
  });

  final ActivityType? selectedType;
  final ValueChanged<ActivityType?> onSelectType;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ACTIVITY TYPE',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              color: AppColors.muted,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: const Text('All Types'),
                selected: selectedType == null,
                selectedColor: AppColors.ink,
                onSelected: (_) => onSelectType(null),
              ),
              for (final type in ActivityType.values)
                ChoiceChip(
                  label: Text(type.shortLabel),
                  selected: selectedType == type,
                  selectedColor: _typeBadgeColors(type).$2,
                  onSelected: (_) => onSelectType(type),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickOverviewCard extends StatelessWidget {
  const _QuickOverviewCard({required this.hubs});

  final List<ActivityHub> hubs;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        leading: const Icon(Icons.list_alt_rounded, color: AppColors.forest),
        title: const Text(
          'Quick-Reference Overview',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        subtitle: Text(
          '${hubs.length} ${hubs.length == 1 ? 'hub' : 'hubs'} at a glance',
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
        children: [
          for (var i = 0; i < hubs.length; i++) ...[
            if (i > 0) const Divider(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${hubs[i].title} (${hubs[i].dateRange})',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.forest,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Hikes / Sights: ${hubs[i].quickAttractions}',
                  style: const TextStyle(fontSize: 12, color: AppColors.body),
                ),
                const SizedBox(height: 2),
                Text(
                  'Wineries / Breweries: ${hubs[i].quickDrinks}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _ActivityHubSection extends StatelessWidget {
  const _ActivityHubSection({
    required this.hub,
    required this.activities,
    required this.viewModel,
  });

  final ActivityHub hub;
  final List<ActivityItem> activities;
  final TripViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final progress = viewModel.progressForHubActivities(hub.hubId);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'STEP ${hub.stepNumber} · ${hub.dateRange.toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                    color: AppColors.forestMid,
                  ),
                ),
                StatusPill(
                  label: '${progress.completed}/${progress.total} done',
                  backgroundColor: progress.isComplete
                      ? AppColors.emeraldSoft
                      : AppColors.forestSoft,
                  textColor: progress.isComplete
                      ? AppColors.emerald
                      : AppColors.forest,
                  borderColor: progress.isComplete
                      ? AppColors.emeraldBorder
                      : AppColors.forestBorder,
                  icon: progress.isComplete ? Icons.check_circle_rounded : null,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              hub.title,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            StatusPill(
              label: hub.window,
              backgroundColor: AppColors.chipBg,
              textColor: AppColors.body,
              icon: Icons.schedule_rounded,
            ),
            if (hub.intro != null) ...[
              const SizedBox(height: 8),
              Text(
                hub.intro!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.body,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 12),
            for (var i = 0; i < activities.length; i++) ...[
              _ActivityCard(
                activity: activities[i],
                isCompleted: viewModel.isCompleted(activities[i].id),
                onToggle: () => viewModel.toggleCompleted(activities[i].id),
              ),
              if (i < activities.length - 1) const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.activity,
    required this.isCompleted,
    required this.onToggle,
  });

  final ActivityItem activity;
  final bool isCompleted;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final (badgeBg, badgeFg) = _typeBadgeColors(activity.type);

    return Material(
      color: isCompleted ? AppColors.forestSoft : AppColors.canvas,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isCompleted ? AppColors.forestBorder : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: isCompleted,
                onChanged: (_) => onToggle(),
                activeColor: AppColors.forest,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        StatusPill(
                          label: activity.typeLabel,
                          backgroundColor: badgeBg,
                          textColor: badgeFg,
                        ),
                        StatusPill(
                          label: activity.meta,
                          backgroundColor: const Color(0xFFE2E8F0),
                          textColor: AppColors.body,
                        ),
                        if (activity.highlightBadge != null)
                          StatusPill(
                            label: activity.highlightBadge!,
                            backgroundColor: AppColors.dangerSoft,
                            textColor: AppColors.danger,
                            borderColor: AppColors.dangerBorder,
                          ),
                        if (isCompleted)
                          const StatusPill(
                            label: 'Done',
                            backgroundColor: AppColors.emerald,
                            textColor: Colors.white,
                            icon: Icons.check_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      activity.title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: isCompleted ? AppColors.muted : AppColors.ink,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      activity.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.body,
                        height: 1.4,
                      ),
                    ),
                    if (activity.cautionNote != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amberSoft,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.amberBorder),
                        ),
                        child: Text(
                          activity.cautionNote!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF78350F),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

(Color, Color) _typeBadgeColors(ActivityType type) {
  return switch (type) {
    ActivityType.hike => (const Color(0xFFD1FAE5), const Color(0xFF065F46)),
    ActivityType.winery => (const Color(0xFFF3E8FF), const Color(0xFF6B21A8)),
    ActivityType.brewery => (const Color(0xFFFEF3C7), const Color(0xFF92400E)),
    ActivityType.attraction => (
      const Color(0xFFE0F2FE),
      const Color(0xFF075985),
    ),
  };
}
