import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/itinerary.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_filter_state.dart';
import '../../../core/widgets/progress_banner.dart';
import '../../home/view_models/trip_view_model.dart';

class RouteTabView extends StatelessWidget {
  const RouteTabView({super.key, required this.viewModel});

  final TripViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final itinerary = viewModel.itinerary!;
    final days = viewModel.filteredDays;
    final daysProgress = viewModel.daysProgress;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        if (viewModel.selectedHubId == null) ...[
          _TripSummaryCard(trip: itinerary.trip),
          const SizedBox(height: 20),
        ],
        SectionHeader(
          eyebrow: 'Schedule & Daily Plan',
          title: 'Route & Driving Days',
          trailing: StatusPill(
            label: '${daysProgress.completed}/${daysProgress.total} done',
            backgroundColor: daysProgress.isComplete
                ? AppColors.emeraldSoft
                : AppColors.forestSoft,
            textColor: daysProgress.isComplete
                ? AppColors.emerald
                : AppColors.forest,
            borderColor: daysProgress.isComplete
                ? AppColors.emeraldBorder
                : AppColors.forestBorder,
            icon: daysProgress.isComplete ? Icons.check_circle_rounded : null,
          ),
        ),
        if (days.isEmpty)
          EmptyFilterState(
            message: 'No itinerary days match this hub filter.',
            onReset: viewModel.resetFilters,
          )
        else
          for (var i = 0; i < days.length; i++) ...[
            _DayItineraryCard(
              day: days[i],
              isCompleted: viewModel.isCompleted(days[i].id),
              onToggleCompleted: () => viewModel.toggleCompleted(days[i].id),
              onOpenHubActivities: viewModel.jumpToActivitiesForHub,
              hubNameLookup: (id) => itinerary.hubById(id)?.name ?? id,
            ),
            if (i < days.length - 1) const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _TripSummaryCard extends StatelessWidget {
  const _TripSummaryCard({required this.trip});

  final TripInfo trip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F172A), Color(0xFF113D3A), AppColors.forest],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            trip.dateRange.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.9,
              color: Color(0xFFFDE68A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            trip.routeSummary,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = (constraints.maxWidth - 10) / 2;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _KpiTile(
                    width: tileWidth,
                    label: 'DURATION',
                    value: trip.duration,
                    note: trip.dateRange,
                  ),
                  _KpiTile(
                    width: tileWidth,
                    label: 'DISTANCE',
                    value: trip.distance,
                    note: trip.distanceNote,
                  ),
                  _KpiTile(
                    width: tileWidth,
                    label: 'ACCOMMODATION',
                    value: trip.accommodationSummary,
                    note: trip.accommodationNote,
                  ),
                  _KpiTile(
                    width: tileWidth,
                    label: 'EXPLORATION',
                    value: trip.explorationSummary,
                    note: trip.explorationNote,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.width,
    required this.label,
    required this.value,
    required this.note,
  });

  final double width;
  final String label;
  final String value;
  final String note;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
              color: Color(0xFFFDE68A),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            note,
            style: TextStyle(
              fontSize: 10.5,
              color: Colors.teal.shade50.withValues(alpha: 0.9),
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayItineraryCard extends StatelessWidget {
  const _DayItineraryCard({
    required this.day,
    required this.isCompleted,
    required this.onToggleCompleted,
    required this.onOpenHubActivities,
    required this.hubNameLookup,
  });

  final ItineraryDay day;
  final bool isCompleted;
  final VoidCallback onToggleCompleted;
  final ValueChanged<String> onOpenHubActivities;
  final String Function(String hubId) hubNameLookup;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isCompleted ? AppColors.forestSoft : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isCompleted ? AppColors.forestBorder : AppColors.border,
          width: isCompleted ? 1.3 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  value: isCompleted,
                  onChanged: (_) => onToggleCompleted(),
                  activeColor: AppColors.forest,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'DAY ${day.dayNumber} · ${day.dateLabel.toUpperCase()}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: day.dayNumber == 1
                                  ? AppColors.amber
                                  : AppColors.forest,
                            ),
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
                      const SizedBox(height: 3),
                      Text(
                        day.title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: isCompleted ? AppColors.muted : AppColors.ink,
                          decoration: isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                StatusPill(
                  label: day.stayBadge,
                  backgroundColor: const Color(0xFFEEF2FF),
                  textColor: const Color(0xFF312E81),
                ),
                if (day.confirmedStay != null)
                  StatusPill(
                    label: 'Confirmed: ${day.confirmedStay}',
                    backgroundColor: AppColors.emeraldSoft,
                    textColor: AppColors.emerald,
                    borderColor: AppColors.emeraldBorder,
                    icon: Icons.check_circle_outline_rounded,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isCompleted
                    ? Colors.white.withValues(alpha: 0.75)
                    : AppColors.canvas,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      _MetricItem(label: 'Distance', value: day.distance),
                      _MetricItem(label: 'Base drive', value: day.baseDrive),
                      _MetricItem(label: 'Buffered', value: day.bufferedTime),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    day.windowNotes,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Text(
              day.description,
              style: const TextStyle(
                fontSize: 13.5,
                color: AppColors.body,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final hubId in day.hubIds)
                  TextButton.icon(
                    onPressed: () => onOpenHubActivities(hubId),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      foregroundColor: AppColors.forest,
                    ),
                    icon: const Icon(Icons.hiking_rounded, size: 15),
                    label: Text(
                      day.hubIds.length > 1
                          ? '${hubNameLookup(hubId)} Activities →'
                          : 'View Hub Activities →',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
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

class _MetricItem extends StatelessWidget {
  const _MetricItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: const TextStyle(fontSize: 11.5),
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          TextSpan(
            text: value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.forest,
            ),
          ),
        ],
      ),
    );
  }
}
