import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/hub_filter_bar.dart';
import '../../../core/widgets/progress_banner.dart';
import '../../activities/views/activities_tab_view.dart';
import '../../route/views/route_tab_view.dart';
import '../../stays/views/stays_alerts_tab_view.dart';
import '../view_models/trip_view_model.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.viewModel});

  final TripViewModel viewModel;

  Future<void> _confirmResetProgress(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset checkmarks?'),
        content: const Text(
          'This will clear all completed days, stays, reminders, and activities stored on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await viewModel.resetAllProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        if (viewModel.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.forest),
            ),
          );
        }

        final itinerary = viewModel.itinerary;
        if (viewModel.errorMessage != null || itinerary == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('NZ North Island Trip')),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 40,
                      color: AppColors.danger,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      viewModel.errorMessage ?? 'Unable to load itinerary.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.body),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: viewModel.initialize,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final body = switch (viewModel.selectedTabIndex) {
          0 => RouteTabView(viewModel: viewModel),
          1 => StaysAlertsTabView(viewModel: viewModel),
          _ => ActivitiesTabView(viewModel: viewModel),
        };

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NZ North Island Trip',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                Text(
                  '24–31 Jan 2027 · Offline Guide',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFCCFBF1),
                  ),
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                tooltip: 'More options',
                onSelected: (value) {
                  if (value == 'reset_progress') {
                    _confirmResetProgress(context);
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem<String>(
                    value: 'reset_progress',
                    child: Row(
                      children: [
                        Icon(
                          Icons.restart_alt_rounded,
                          size: 18,
                          color: AppColors.danger,
                        ),
                        SizedBox(width: 8),
                        Text('Reset checkmarks'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              ProgressBanner(summary: viewModel.overallProgress),
              HubFilterBar(
                hubs: itinerary.hubs,
                selectedHubId: viewModel.selectedHubId,
                statusText: viewModel.filterStatusText,
                showReset: viewModel.hasActiveFilter,
                onSelectHub: viewModel.selectHub,
                onReset: viewModel.resetFilters,
              ),
              Expanded(child: body),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: viewModel.selectedTabIndex,
            onDestinationSelected: viewModel.selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.route_outlined),
                selectedIcon: Icon(Icons.route_rounded),
                label: 'Route',
              ),
              NavigationDestination(
                icon: Icon(Icons.hotel_outlined),
                selectedIcon: Icon(Icons.hotel_rounded),
                label: 'Stays & Alerts',
              ),
              NavigationDestination(
                icon: Icon(Icons.hiking_outlined),
                selectedIcon: Icon(Icons.hiking_rounded),
                label: 'Activities',
              ),
            ],
          ),
        );
      },
    );
  }
}
