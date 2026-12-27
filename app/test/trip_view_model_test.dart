import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nz_travel_app/data/repositories/completion_repository.dart';
import 'package:nz_travel_app/data/repositories/itinerary_repository.dart';
import 'package:nz_travel_app/data/services/completion_storage_service.dart';
import 'package:nz_travel_app/data/services/itinerary_asset_service.dart';
import 'package:nz_travel_app/data/services/link_launcher_service.dart';
import 'package:nz_travel_app/domain/models/activity_type.dart';
import 'package:nz_travel_app/ui/features/home/view_models/trip_view_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FileAssetService extends ItineraryAssetService {
  @override
  Future<Map<String, dynamic>> loadRawItinerary() async {
    final text = File('assets/data/itinerary.json').readAsStringSync();
    return jsonDecode(text) as Map<String, dynamic>;
  }
}

class _FakeLinkLauncher extends LinkLauncherService {
  String? lastOpenedUrl;

  @override
  Future<bool> openUrl(String url) async {
    lastOpenedUrl = url;
    return true;
  }
}

TripViewModel _createViewModel({_FakeLinkLauncher? launcher}) {
  return TripViewModel(
    itineraryRepository: ItineraryRepository(assetService: _FileAssetService()),
    completionRepository: CompletionRepository(
      storageService: CompletionStorageService(),
    ),
    linkLauncherService: launcher ?? _FakeLinkLauncher(),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('filters days, stays, alerts, and activities by hub', () async {
    final vm = _createViewModel();
    await vm.initialize();

    expect(vm.filteredDays, hasLength(8));
    expect(vm.filteredConfirmedStays, hasLength(4));
    expect(vm.filteredActivityHubs, hasLength(6));

    // Day 4 spans both tauranga and rotorua.
    vm.selectHub('tauranga');
    expect(vm.filteredDays.map((d) => d.dayNumber), equals([4]));
    expect(vm.filteredConfirmedStays, isEmpty);
    expect(vm.filteredTrailClosures.map((c) => c.id), ['closure_mauao']);
    expect(vm.filteredActivityHubs.map((h) => h.hubId), ['tauranga']);
    expect(vm.activitiesForHub('tauranga'), hasLength(3));

    vm.selectHub('rotorua');
    expect(vm.filteredDays.map((d) => d.dayNumber), equals([4, 5]));
    expect(vm.filteredConfirmedStays.map((s) => s.id), [
      'stay_redwood_apartments',
    ]);
  });

  test(
    'supports conjunctive hub + activity type filtering and reset',
    () async {
      final vm = _createViewModel();
      await vm.initialize();

      vm.selectTab(2);
      vm.selectHub('auckland');
      vm.selectActivityType(ActivityType.winery);

      expect(vm.filteredActivityHubs, isEmpty);
      expect(vm.visibleActivityCount, 0);
      expect(vm.hasActiveFilter, isTrue);

      vm.selectActivityType(ActivityType.hike);
      expect(vm.filteredActivityHubs.map((h) => h.hubId), ['auckland']);
      expect(vm.visibleActivityCount, 2);

      vm.resetFilters();
      expect(vm.selectedHubId, isNull);
      expect(vm.selectedActivityType, isNull);
      expect(vm.visibleActivityCount, 25);
    },
  );

  test(
    'jumpToActivitiesForHub switches tab, sets hub, and clears type filter',
    () async {
      final vm = _createViewModel();
      await vm.initialize();

      vm.selectActivityType(ActivityType.brewery);
      vm.jumpToActivitiesForHub('rotorua');

      expect(vm.selectedTabIndex, 2);
      expect(vm.selectedHubId, 'rotorua');
      expect(vm.selectedActivityType, isNull);
      expect(vm.visibleActivityCount, 6);
    },
  );

  test(
    'persists completed checkmarks across TripViewModel restarts and resets cleanly',
    () async {
      final vm1 = _createViewModel();
      await vm1.initialize();

      expect(vm1.overallProgress.completed, 0);
      expect(vm1.overallProgress.total, 40);

      await vm1.toggleCompleted('day_1');
      await vm1.toggleCompleted('act_north_head');
      await vm1.toggleCompleted('stay_grand_millennium');

      expect(vm1.overallProgress.completed, 3);
      expect(vm1.daysProgress.completed, 1);
      expect(vm1.confirmedStaysProgress.completed, 1);
      expect(vm1.progressForHubActivities('auckland').completed, 1);
      expect(vm1.progressForHubActivities('auckland').total, 3);

      // Fresh ViewModel simulates app restart reading from SharedPreferences.
      final vm2 = _createViewModel();
      await vm2.initialize();

      expect(vm2.overallProgress.completed, 3);
      expect(vm2.isCompleted('day_1'), isTrue);
      expect(vm2.isCompleted('act_north_head'), isTrue);
      expect(vm2.isCompleted('stay_grand_millennium'), isTrue);

      await vm2.resetAllProgress();
      expect(vm2.overallProgress.completed, 0);

      final vm3 = _createViewModel();
      await vm3.initialize();
      expect(vm3.overallProgress.completed, 0);
    },
  );

  test('delegates external links to LinkLauncherService', () async {
    final launcher = _FakeLinkLauncher();
    final vm = _createViewModel(launcher: launcher);
    await vm.initialize();

    final ok = await vm.openExternalLink(
      'https://www.booking.com/hotel/nz/seaview-on-sealy-apartment.html',
    );
    expect(ok, isTrue);
    expect(
      launcher.lastOpenedUrl,
      'https://www.booking.com/hotel/nz/seaview-on-sealy-apartment.html',
    );
  });
}
