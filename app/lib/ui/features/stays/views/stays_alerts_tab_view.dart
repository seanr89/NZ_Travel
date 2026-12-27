import 'package:material_ui/material_ui.dart';

import '../../../../domain/models/itinerary.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/empty_filter_state.dart';
import '../../../core/widgets/progress_banner.dart';
import '../../home/view_models/trip_view_model.dart';

class StaysAlertsTabView extends StatelessWidget {
  const StaysAlertsTabView({super.key, required this.viewModel});

  final TripViewModel viewModel;

  Future<void> _openLink(BuildContext context, String url) async {
    final launched = await viewModel.openExternalLink(url);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open link. Check your connection or browser app.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final itinerary = viewModel.itinerary!;
    final closures = viewModel.filteredTrailClosures;
    final alerts = viewModel.filteredLogisticsAlerts;
    final confirmedStays = viewModel.filteredConfirmedStays;
    final backupStays = viewModel.filteredBackupStays;
    final benchmarkGroups = viewModel.filteredBenchmarkGroups;

    final remindersProgress = viewModel.remindersProgress;
    final staysProgress = viewModel.confirmedStaysProgress;

    final isEmpty =
        closures.isEmpty &&
        alerts.isEmpty &&
        confirmedStays.isEmpty &&
        backupStays.isEmpty &&
        benchmarkGroups.isEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        if (isEmpty)
          EmptyFilterState(
            message: 'No stays or alerts match this hub filter.',
            onReset: viewModel.resetFilters,
          )
        else ...[
          if (closures.isNotEmpty) ...[
            _TrailClosureBanner(closures: closures),
            const SizedBox(height: 20),
          ],
          if (alerts.isNotEmpty) ...[
            SectionHeader(
              eyebrow: 'Logistics & Timing',
              title: 'Flight, Car Hire & Holidays',
              trailing: StatusPill(
                label:
                    '${remindersProgress.completed}/${remindersProgress.total} done',
                backgroundColor: remindersProgress.isComplete
                    ? AppColors.emeraldSoft
                    : AppColors.amberSoft,
                textColor: remindersProgress.isComplete
                    ? AppColors.emerald
                    : AppColors.amber,
                borderColor: remindersProgress.isComplete
                    ? AppColors.emeraldBorder
                    : AppColors.amberBorder,
              ),
            ),
            for (var i = 0; i < alerts.length; i++) ...[
              _LogisticsAlertCard(
                alert: alerts[i],
                isCompleted: viewModel.isCompleted(alerts[i].id),
                onToggle: () => viewModel.toggleCompleted(alerts[i].id),
              ),
              if (i < alerts.length - 1) const SizedBox(height: 10),
            ],
            const SizedBox(height: 22),
          ],
          SectionHeader(
            eyebrow: 'Accommodation',
            title: 'Confirmed Stays',
            trailing: StatusPill(
              label:
                  '${staysProgress.completed}/${staysProgress.total} checked in',
              backgroundColor: staysProgress.isComplete
                  ? AppColors.emeraldSoft
                  : AppColors.forestSoft,
              textColor: staysProgress.isComplete
                  ? AppColors.emerald
                  : AppColors.forest,
              borderColor: staysProgress.isComplete
                  ? AppColors.emeraldBorder
                  : AppColors.forestBorder,
            ),
          ),
          if (confirmedStays.isEmpty)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.amberSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.amberBorder),
              ),
              child: const Text(
                'No confirmed overnight booking for this hub yet. See benchmark stays below.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF78350F),
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            for (var i = 0; i < confirmedStays.length; i++) ...[
              _StayCard(
                stay: confirmedStays[i],
                hubName:
                    itinerary.hubById(confirmedStays[i].hubId)?.name ??
                    confirmedStays[i].hubId,
                isCompleted: viewModel.isCompleted(confirmedStays[i].id),
                onToggle: () => viewModel.toggleCompleted(confirmedStays[i].id),
                onOpenUrl: confirmedStays[i].url == null
                    ? null
                    : () => _openLink(context, confirmedStays[i].url!),
              ),
              if (i < confirmedStays.length - 1) const SizedBox(height: 12),
            ],
          if (backupStays.isNotEmpty) ...[
            const SizedBox(height: 22),
            const SectionHeader(
              eyebrow: 'Shortlist',
              title: 'Saved Backup Listings',
            ),
            for (var i = 0; i < backupStays.length; i++) ...[
              _StayCard(
                stay: backupStays[i],
                hubName:
                    itinerary.hubById(backupStays[i].hubId)?.name ??
                    backupStays[i].hubId,
                isCompleted: false,
                onToggle: null,
                onOpenUrl: backupStays[i].url == null
                    ? null
                    : () => _openLink(context, backupStays[i].url!),
              ),
              if (i < backupStays.length - 1) const SizedBox(height: 12),
            ],
          ],
          if (benchmarkGroups.isNotEmpty) ...[
            const SizedBox(height: 22),
            const SectionHeader(
              eyebrow: 'Price Benchmarks',
              title: '2-Bedroom / 2-Room Benchmarks',
            ),
            for (var i = 0; i < benchmarkGroups.length; i++) ...[
              _BenchmarkGroupCard(group: benchmarkGroups[i]),
              if (i < benchmarkGroups.length - 1) const SizedBox(height: 12),
            ],
          ],
        ],
      ],
    );
  }
}

class _TrailClosureBanner extends StatelessWidget {
  const _TrailClosureBanner({required this.closures});

  final List<TrailClosure> closures;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.amberSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFCD34D), width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.dangerSoft,
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: AppColors.danger,
                ),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Important 2027 Trail Closure Alert',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < closures.length; i++) ...[
            RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.ink,
                  height: 1.4,
                ),
                children: [
                  TextSpan(
                    text: '${closures[i].title}: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                  TextSpan(text: closures[i].description),
                ],
              ),
            ),
            if (i < closures.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}

class _LogisticsAlertCard extends StatelessWidget {
  const _LogisticsAlertCard({
    required this.alert,
    required this.isCompleted,
    required this.onToggle,
  });

  final LogisticsAlert alert;
  final bool isCompleted;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final accentColor = switch (alert.category) {
      'flight' => AppColors.forest,
      'car_hire' => AppColors.amber,
      _ => AppColors.forestMid,
    };

    return Container(
      decoration: BoxDecoration(
        color: isCompleted ? AppColors.forestSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? AppColors.forestBorder : AppColors.border,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 5,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(15),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          value: isCompleted,
                          onChanged: (_) => onToggle(),
                          activeColor: AppColors.forest,
                          visualDensity: VisualDensity.compact,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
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
                                    label: alert.badge,
                                    backgroundColor: accentColor.withValues(
                                      alpha: 0.1,
                                    ),
                                    textColor: accentColor,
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
                              const SizedBox(height: 5),
                              Text(
                                alert.title,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: isCompleted
                                      ? AppColors.muted
                                      : AppColors.ink,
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
                    const SizedBox(height: 6),
                    Text(
                      alert.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.body,
                        height: 1.42,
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

class _StayCard extends StatelessWidget {
  const _StayCard({
    required this.stay,
    required this.hubName,
    required this.isCompleted,
    required this.onToggle,
    required this.onOpenUrl,
  });

  final Stay stay;
  final String hubName;
  final bool isCompleted;
  final VoidCallback? onToggle;
  final VoidCallback? onOpenUrl;

  @override
  Widget build(BuildContext context) {
    final isConfirmed = stay.isConfirmed;
    final borderColor = isCompleted
        ? AppColors.forestBorder
        : (isConfirmed ? AppColors.emeraldBorder : AppColors.border);

    return Container(
      decoration: BoxDecoration(
        color: isCompleted ? AppColors.forestSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: isConfirmed ? 1.4 : 1.0,
        ),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusPill(
                label: isConfirmed ? 'Confirmed' : 'Backup',
                backgroundColor: isConfirmed
                    ? AppColors.emerald
                    : AppColors.chipBg,
                textColor: isConfirmed ? Colors.white : AppColors.body,
                icon: isConfirmed ? Icons.check_circle_rounded : null,
              ),
              StatusPill(
                label: hubName,
                backgroundColor: AppColors.forest,
                textColor: Colors.white,
              ),
              StatusPill(
                label: stay.platform,
                backgroundColor: AppColors.chipBg,
                textColor: AppColors.ink,
              ),
              if (stay.rating != null)
                StatusPill(
                  label: stay.rating!,
                  backgroundColor: AppColors.emeraldSoft,
                  textColor: AppColors.emerald,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (onToggle != null) ...[
                Checkbox(
                  value: isCompleted,
                  onChanged: (_) => onToggle!(),
                  activeColor: AppColors.emerald,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                const SizedBox(width: 4),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stay.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: isCompleted ? AppColors.muted : AppColors.ink,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: 8,
                      runSpacing: 2,
                      children: [
                        Text(
                          stay.roomType,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                        if (stay.price != null)
                          Text(
                            stay.price!,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.forestMid,
                            ),
                          ),
                      ],
                    ),
                    if (isCompleted) ...[
                      const SizedBox(height: 4),
                      const StatusPill(
                        label: 'Checked in / Done',
                        backgroundColor: AppColors.emerald,
                        textColor: Colors.white,
                        icon: Icons.check_rounded,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: isConfirmed ? AppColors.emeraldSoft : AppColors.amberSoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isConfirmed
                    ? AppColors.emeraldBorder
                    : AppColors.amberBorder,
              ),
            ),
            child: Text(
              stay.datesSummary,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isConfirmed
                    ? const Color(0xFF064E3B)
                    : const Color(0xFF78350F),
              ),
            ),
          ),
          if (stay.warningNote != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.amberSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.amberBorder),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppColors.amber,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      stay.warningNote!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF78350F),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          for (var i = 0; i < stay.details.length; i++) ...[
            Text(
              stay.details[i],
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.body,
                height: 1.4,
              ),
            ),
            if (i < stay.details.length - 1) const SizedBox(height: 6),
          ],
          if (stay.footerNote != null || onOpenUrl != null) ...[
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (stay.footerNote != null)
                  Text(
                    stay.footerNote!,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.muted,
                    ),
                  ),
                if (onOpenUrl != null)
                  FilledButton.icon(
                    onPressed: onOpenUrl,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.forest,
                      foregroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    icon: const Icon(Icons.open_in_new_rounded, size: 15),
                    label: Text(
                      'Open ${stay.platform}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BenchmarkGroupCard extends StatelessWidget {
  const _BenchmarkGroupCard({required this.group});

  final BenchmarkGroup group;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  group.subtitle == null
                      ? group.hubTitle
                      : '${group.hubTitle} ${group.subtitle}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                StatusPill(
                  label: group.datesLabel,
                  backgroundColor: AppColors.chipBg,
                  textColor: AppColors.body,
                ),
              ],
            ),
            if (group.confirmedNote != null) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.emeraldSoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.emeraldBorder),
                ),
                child: Text(
                  group.confirmedNote!,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF064E3B),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            for (var i = 0; i < group.options.length; i++) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.options[i].name,
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            group.options[i].description,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.body,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      group.options[i].price,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: AppColors.forest,
                      ),
                    ),
                  ],
                ),
              ),
              if (i < group.options.length - 1) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
