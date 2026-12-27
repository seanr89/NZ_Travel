import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/completion_repository.dart';
import '../../../../data/repositories/itinerary_repository.dart';
import '../../../../data/services/link_launcher_service.dart';
import '../../../../domain/models/activity_type.dart';
import '../../../../domain/models/completion_summary.dart';
import '../../../../domain/models/itinerary.dart';

class TripViewModel extends ChangeNotifier {
  TripViewModel({
    required this._itineraryRepository,
    required this._completionRepository,
    required this._linkLauncherService,
  });

  final ItineraryRepository _itineraryRepository;
  final CompletionRepository _completionRepository;
  final LinkLauncherService _linkLauncherService;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  ItineraryData? _itinerary;
  ItineraryData? get itinerary => _itinerary;

  int _selectedTabIndex = 0;
  int get selectedTabIndex => _selectedTabIndex;

  String? _selectedHubId;
  String? get selectedHubId => _selectedHubId;

  ActivityType? _selectedActivityType;
  ActivityType? get selectedActivityType => _selectedActivityType;

  Set<String> _completedIds = <String>{};
  Set<String> get completedIds => UnmodifiableSetView<String>(_completedIds);

  bool get hasActiveFilter =>
      _selectedHubId != null ||
      (_selectedTabIndex == 2 && _selectedActivityType != null);

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loadedItinerary = await _itineraryRepository.getItinerary();
      final loadedCompleted = await _completionRepository.loadCompletedIds();
      final validIds = loadedItinerary.allTrackableIds;

      _itinerary = loadedItinerary;
      _completedIds = loadedCompleted.where(validIds.contains).toSet();
    } catch (error) {
      _errorMessage = 'Failed to load itinerary data: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void selectHub(String? hubId) {
    if (_selectedHubId == hubId) return;
    _selectedHubId = hubId;
    notifyListeners();
  }

  void selectActivityType(ActivityType? type) {
    if (_selectedActivityType == type) return;
    _selectedActivityType = type;
    notifyListeners();
  }

  void resetFilters() {
    if (_selectedHubId == null && _selectedActivityType == null) return;
    _selectedHubId = null;
    _selectedActivityType = null;
    notifyListeners();
  }

  void jumpToActivitiesForHub(String hubId) {
    _selectedHubId = hubId;
    _selectedActivityType = null;
    _selectedTabIndex = 2;
    notifyListeners();
  }

  bool isCompleted(String id) => _completedIds.contains(id);

  Future<void> toggleCompleted(String id) async {
    final data = _itinerary;
    if (data != null && !data.allTrackableIds.contains(id)) return;

    final updated = Set<String>.from(_completedIds);
    if (updated.contains(id)) {
      updated.remove(id);
    } else {
      updated.add(id);
    }
    _completedIds = updated;
    notifyListeners();

    await _completionRepository.saveCompletedIds(updated);
  }

  Future<void> resetAllProgress() async {
    _completedIds = <String>{};
    notifyListeners();
    await _completionRepository.clearAll();
  }

  Future<bool> openExternalLink(String url) {
    return _linkLauncherService.openUrl(url);
  }

  List<ItineraryDay> get filteredDays {
    final data = _itinerary;
    if (data == null) return const [];
    final hubId = _selectedHubId;
    if (hubId == null) return data.days;
    return data.days
        .where((day) => day.hubIds.contains(hubId))
        .toList(growable: false);
  }

  List<LogisticsAlert> get filteredLogisticsAlerts {
    final data = _itinerary;
    if (data == null) return const [];
    final hubId = _selectedHubId;
    if (hubId == null) return data.logisticsAlerts;
    return data.logisticsAlerts
        .where((alert) => alert.hubIds.contains(hubId))
        .toList(growable: false);
  }

  List<TrailClosure> get filteredTrailClosures {
    final data = _itinerary;
    if (data == null) return const [];
    final hubId = _selectedHubId;
    if (hubId == null) return data.trailClosures;
    return data.trailClosures
        .where((closure) => closure.hubIds.contains(hubId))
        .toList(growable: false);
  }

  List<Stay> get filteredConfirmedStays {
    final data = _itinerary;
    if (data == null) return const [];
    final hubId = _selectedHubId;
    final confirmed = data.confirmedStays;
    if (hubId == null) return confirmed;
    return confirmed
        .where((stay) => stay.hubId == hubId)
        .toList(growable: false);
  }

  List<Stay> get filteredBackupStays {
    final data = _itinerary;
    if (data == null) return const [];
    final hubId = _selectedHubId;
    final backups = data.backupStays;
    if (hubId == null) return backups;
    return backups.where((stay) => stay.hubId == hubId).toList(growable: false);
  }

  List<BenchmarkGroup> get filteredBenchmarkGroups {
    final data = _itinerary;
    if (data == null) return const [];
    final hubId = _selectedHubId;
    if (hubId == null) return data.benchmarkGroups;
    return data.benchmarkGroups
        .where((group) => group.hubId == hubId)
        .toList(growable: false);
  }

  List<ActivityHub> get filteredActivityHubs {
    final data = _itinerary;
    if (data == null) return const [];
    final hubId = _selectedHubId;
    return data.activityHubs
        .where((hub) {
          if (hubId != null && hub.hubId != hubId) return false;
          return activitiesForHub(hub.hubId).isNotEmpty;
        })
        .toList(growable: false);
  }

  List<ActivityItem> activitiesForHub(String hubId) {
    final data = _itinerary;
    if (data == null) return const [];
    final typeFilter = _selectedActivityType;
    return data.activities
        .where((activity) {
          if (activity.hubId != hubId) return false;
          if (typeFilter != null && activity.type != typeFilter) return false;
          return true;
        })
        .toList(growable: false);
  }

  int get visibleActivityCount {
    var count = 0;
    for (final hub in filteredActivityHubs) {
      count += activitiesForHub(hub.hubId).length;
    }
    return count;
  }

  String get filterStatusText {
    final data = _itinerary;
    if (data == null) return '';

    final hubLabel = _selectedHubId == null
        ? 'All 6 hubs'
        : (data.hubById(_selectedHubId!)?.name ?? _selectedHubId!);

    return switch (_selectedTabIndex) {
      0 => () {
        final count = filteredDays.length;
        return '$hubLabel · $count ${count == 1 ? 'day' : 'days'}';
      }(),
      1 => () {
        final confirmedCount = filteredConfirmedStays.length;
        final backupCount = filteredBackupStays.length;
        return '$hubLabel · $confirmedCount confirmed · $backupCount backup';
      }(),
      _ => () {
        final hubsCount = filteredActivityHubs.length;
        final actCount = visibleActivityCount;
        return '$hubLabel · $hubsCount ${hubsCount == 1 ? 'hub' : 'hubs'} · $actCount ${actCount == 1 ? 'activity' : 'activities'}';
      }(),
    };
  }

  CompletionSummary get overallProgress {
    final data = _itinerary;
    if (data == null) return const CompletionSummary(completed: 0, total: 0);
    final ids = data.allTrackableIds;
    final done = ids.where(_completedIds.contains).length;
    return CompletionSummary(completed: done, total: ids.length);
  }

  CompletionSummary get daysProgress {
    final data = _itinerary;
    if (data == null) return const CompletionSummary(completed: 0, total: 0);
    final done = data.days.where((d) => _completedIds.contains(d.id)).length;
    return CompletionSummary(completed: done, total: data.days.length);
  }

  CompletionSummary get remindersProgress {
    final data = _itinerary;
    if (data == null) return const CompletionSummary(completed: 0, total: 0);
    final done = data.logisticsAlerts
        .where((a) => _completedIds.contains(a.id))
        .length;
    return CompletionSummary(
      completed: done,
      total: data.logisticsAlerts.length,
    );
  }

  CompletionSummary get confirmedStaysProgress {
    final data = _itinerary;
    if (data == null) return const CompletionSummary(completed: 0, total: 0);
    final stays = data.confirmedStays;
    final done = stays.where((s) => _completedIds.contains(s.id)).length;
    return CompletionSummary(completed: done, total: stays.length);
  }

  CompletionSummary progressForHubActivities(String hubId) {
    final data = _itinerary;
    if (data == null) return const CompletionSummary(completed: 0, total: 0);
    final hubActivities = data.activities
        .where((a) => a.hubId == hubId)
        .toList(growable: false);
    final done = hubActivities
        .where((a) => _completedIds.contains(a.id))
        .length;
    return CompletionSummary(completed: done, total: hubActivities.length);
  }
}
