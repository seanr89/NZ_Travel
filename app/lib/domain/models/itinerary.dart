import 'activity_type.dart';

class TripInfo {
  const TripInfo({
    required this.title,
    required this.routeSummary,
    required this.dateRange,
    required this.duration,
    required this.distance,
    required this.distanceNote,
    required this.accommodationSummary,
    required this.accommodationNote,
    required this.explorationSummary,
    required this.explorationNote,
  });

  final String title;
  final String routeSummary;
  final String dateRange;
  final String duration;
  final String distance;
  final String distanceNote;
  final String accommodationSummary;
  final String accommodationNote;
  final String explorationSummary;
  final String explorationNote;

  factory TripInfo.fromJson(Map<String, dynamic> json) {
    return TripInfo(
      title: json['title'] as String,
      routeSummary: json['routeSummary'] as String,
      dateRange: json['dateRange'] as String,
      duration: json['duration'] as String,
      distance: json['distance'] as String,
      distanceNote: json['distanceNote'] as String,
      accommodationSummary: json['accommodationSummary'] as String,
      accommodationNote: json['accommodationNote'] as String,
      explorationSummary: json['explorationSummary'] as String,
      explorationNote: json['explorationNote'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'routeSummary': routeSummary,
    'dateRange': dateRange,
    'duration': duration,
    'distance': distance,
    'distanceNote': distanceNote,
    'accommodationSummary': accommodationSummary,
    'accommodationNote': accommodationNote,
    'explorationSummary': explorationSummary,
    'explorationNote': explorationNote,
  };
}

class HubInfo {
  const HubInfo({
    required this.id,
    required this.name,
    required this.datesLabel,
    required this.confirmed,
    required this.chipLabel,
  });

  final String id;
  final String name;
  final String datesLabel;
  final bool confirmed;
  final String chipLabel;

  factory HubInfo.fromJson(Map<String, dynamic> json) {
    return HubInfo(
      id: json['id'] as String,
      name: json['name'] as String,
      datesLabel: json['datesLabel'] as String,
      confirmed: json['confirmed'] as bool,
      chipLabel: json['chipLabel'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'datesLabel': datesLabel,
    'confirmed': confirmed,
    'chipLabel': chipLabel,
  };
}

class LogisticsAlert {
  const LogisticsAlert({
    required this.id,
    required this.badge,
    required this.title,
    required this.description,
    required this.category,
    required this.hubIds,
  });

  final String id;
  final String badge;
  final String title;
  final String description;
  final String category;
  final List<String> hubIds;

  factory LogisticsAlert.fromJson(Map<String, dynamic> json) {
    return LogisticsAlert(
      id: json['id'] as String,
      badge: json['badge'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      category: json['category'] as String,
      hubIds: _stringList(json['hubIds']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'badge': badge,
    'title': title,
    'description': description,
    'category': category,
    'hubIds': hubIds,
  };
}

class TrailClosure {
  const TrailClosure({
    required this.id,
    required this.title,
    required this.description,
    required this.hubIds,
  });

  final String id;
  final String title;
  final String description;
  final List<String> hubIds;

  factory TrailClosure.fromJson(Map<String, dynamic> json) {
    return TrailClosure(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      hubIds: _stringList(json['hubIds']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'hubIds': hubIds,
  };
}

class ItineraryDay {
  const ItineraryDay({
    required this.id,
    required this.dayNumber,
    required this.dateLabel,
    required this.title,
    required this.hubIds,
    required this.stayBadge,
    required this.confirmedStay,
    required this.routeLeg,
    required this.distance,
    required this.baseDrive,
    required this.bufferedTime,
    required this.windowNotes,
    required this.subtitle,
    required this.description,
  });

  final String id;
  final int dayNumber;
  final String dateLabel;
  final String title;
  final List<String> hubIds;
  final String stayBadge;
  final String? confirmedStay;
  final String routeLeg;
  final String distance;
  final String baseDrive;
  final String bufferedTime;
  final String windowNotes;
  final String subtitle;
  final String description;

  factory ItineraryDay.fromJson(Map<String, dynamic> json) {
    return ItineraryDay(
      id: json['id'] as String,
      dayNumber: json['dayNumber'] as int,
      dateLabel: json['dateLabel'] as String,
      title: json['title'] as String,
      hubIds: _stringList(json['hubIds']),
      stayBadge: json['stayBadge'] as String,
      confirmedStay: json['confirmedStay'] as String?,
      routeLeg: json['routeLeg'] as String,
      distance: json['distance'] as String,
      baseDrive: json['baseDrive'] as String,
      bufferedTime: json['bufferedTime'] as String,
      windowNotes: json['windowNotes'] as String,
      subtitle: json['subtitle'] as String,
      description: json['description'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'dayNumber': dayNumber,
    'dateLabel': dateLabel,
    'title': title,
    'hubIds': hubIds,
    'stayBadge': stayBadge,
    'confirmedStay': confirmedStay,
    'routeLeg': routeLeg,
    'distance': distance,
    'baseDrive': baseDrive,
    'bufferedTime': bufferedTime,
    'windowNotes': windowNotes,
    'subtitle': subtitle,
    'description': description,
  };
}

class Stay {
  const Stay({
    required this.id,
    required this.hubId,
    required this.name,
    required this.status,
    required this.platform,
    required this.roomType,
    required this.rating,
    required this.price,
    required this.datesSummary,
    required this.warningNote,
    required this.details,
    required this.footerNote,
    required this.url,
  });

  final String id;
  final String hubId;
  final String name;
  final String status;
  final String platform;
  final String roomType;
  final String? rating;
  final String? price;
  final String datesSummary;
  final String? warningNote;
  final List<String> details;
  final String? footerNote;
  final String? url;

  bool get isConfirmed => status == 'confirmed';

  factory Stay.fromJson(Map<String, dynamic> json) {
    return Stay(
      id: json['id'] as String,
      hubId: json['hubId'] as String,
      name: json['name'] as String,
      status: json['status'] as String,
      platform: json['platform'] as String,
      roomType: json['roomType'] as String,
      rating: json['rating'] as String?,
      price: json['price'] as String?,
      datesSummary: json['datesSummary'] as String,
      warningNote: json['warningNote'] as String?,
      details: _stringList(json['details']),
      footerNote: json['footerNote'] as String?,
      url: json['url'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'hubId': hubId,
    'name': name,
    'status': status,
    'platform': platform,
    'roomType': roomType,
    'rating': rating,
    'price': price,
    'datesSummary': datesSummary,
    'warningNote': warningNote,
    'details': details,
    'footerNote': footerNote,
    'url': url,
  };
}

class BenchmarkOption {
  const BenchmarkOption({
    required this.name,
    required this.description,
    required this.price,
  });

  final String name;
  final String description;
  final String price;

  factory BenchmarkOption.fromJson(Map<String, dynamic> json) {
    return BenchmarkOption(
      name: json['name'] as String,
      description: json['description'] as String,
      price: json['price'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'price': price,
  };
}

class BenchmarkGroup {
  const BenchmarkGroup({
    required this.hubId,
    required this.hubTitle,
    required this.subtitle,
    required this.datesLabel,
    required this.confirmedNote,
    required this.options,
  });

  final String hubId;
  final String hubTitle;
  final String? subtitle;
  final String datesLabel;
  final String? confirmedNote;
  final List<BenchmarkOption> options;

  factory BenchmarkGroup.fromJson(Map<String, dynamic> json) {
    return BenchmarkGroup(
      hubId: json['hubId'] as String,
      hubTitle: json['hubTitle'] as String,
      subtitle: json['subtitle'] as String?,
      datesLabel: json['datesLabel'] as String,
      confirmedNote: json['confirmedNote'] as String?,
      options: (json['options'] as List<dynamic>)
          .map((e) => BenchmarkOption.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'hubId': hubId,
    'hubTitle': hubTitle,
    'subtitle': subtitle,
    'datesLabel': datesLabel,
    'confirmedNote': confirmedNote,
    'options': options.map((e) => e.toJson()).toList(growable: false),
  };
}

class ActivityHub {
  const ActivityHub({
    required this.hubId,
    required this.stepNumber,
    required this.dateRange,
    required this.window,
    required this.title,
    required this.intro,
    required this.quickAttractions,
    required this.quickDrinks,
  });

  final String hubId;
  final int stepNumber;
  final String dateRange;
  final String window;
  final String title;
  final String? intro;
  final String quickAttractions;
  final String quickDrinks;

  factory ActivityHub.fromJson(Map<String, dynamic> json) {
    return ActivityHub(
      hubId: json['hubId'] as String,
      stepNumber: json['stepNumber'] as int,
      dateRange: json['dateRange'] as String,
      window: json['window'] as String,
      title: json['title'] as String,
      intro: json['intro'] as String?,
      quickAttractions: json['quickAttractions'] as String,
      quickDrinks: json['quickDrinks'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'hubId': hubId,
    'stepNumber': stepNumber,
    'dateRange': dateRange,
    'window': window,
    'title': title,
    'intro': intro,
    'quickAttractions': quickAttractions,
    'quickDrinks': quickDrinks,
  };
}

class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.hubId,
    required this.type,
    required this.typeLabel,
    required this.meta,
    required this.highlightBadge,
    required this.title,
    required this.description,
    required this.cautionNote,
  });

  final String id;
  final String hubId;
  final ActivityType type;
  final String typeLabel;
  final String meta;
  final String? highlightBadge;
  final String title;
  final String description;
  final String? cautionNote;

  factory ActivityItem.fromJson(Map<String, dynamic> json) {
    return ActivityItem(
      id: json['id'] as String,
      hubId: json['hubId'] as String,
      type: ActivityType.fromJson(json['type'] as String),
      typeLabel: json['typeLabel'] as String,
      meta: json['meta'] as String,
      highlightBadge: json['highlightBadge'] as String?,
      title: json['title'] as String,
      description: json['description'] as String,
      cautionNote: json['cautionNote'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'hubId': hubId,
    'type': type.toJson(),
    'typeLabel': typeLabel,
    'meta': meta,
    'highlightBadge': highlightBadge,
    'title': title,
    'description': description,
    'cautionNote': cautionNote,
  };
}

class ItineraryData {
  const ItineraryData({
    required this.trip,
    required this.hubs,
    required this.logisticsAlerts,
    required this.trailClosures,
    required this.days,
    required this.stays,
    required this.benchmarkGroups,
    required this.activityHubs,
    required this.activities,
  });

  final TripInfo trip;
  final List<HubInfo> hubs;
  final List<LogisticsAlert> logisticsAlerts;
  final List<TrailClosure> trailClosures;
  final List<ItineraryDay> days;
  final List<Stay> stays;
  final List<BenchmarkGroup> benchmarkGroups;
  final List<ActivityHub> activityHubs;
  final List<ActivityItem> activities;

  List<Stay> get confirmedStays =>
      stays.where((stay) => stay.isConfirmed).toList(growable: false);

  List<Stay> get backupStays =>
      stays.where((stay) => !stay.isConfirmed).toList(growable: false);

  Set<String> get allTrackableIds => {
    for (final alert in logisticsAlerts) alert.id,
    for (final day in days) day.id,
    for (final stay in confirmedStays) stay.id,
    for (final activity in activities) activity.id,
  };

  HubInfo? hubById(String id) {
    for (final hub in hubs) {
      if (hub.id == id) return hub;
    }
    return null;
  }

  factory ItineraryData.fromJson(Map<String, dynamic> json) {
    return ItineraryData(
      trip: TripInfo.fromJson(json['trip'] as Map<String, dynamic>),
      hubs: (json['hubs'] as List<dynamic>)
          .map((e) => HubInfo.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      logisticsAlerts: (json['logisticsAlerts'] as List<dynamic>)
          .map((e) => LogisticsAlert.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      trailClosures: (json['trailClosures'] as List<dynamic>)
          .map((e) => TrailClosure.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      days: (json['days'] as List<dynamic>)
          .map((e) => ItineraryDay.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      stays: (json['stays'] as List<dynamic>)
          .map((e) => Stay.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      benchmarkGroups: (json['benchmarkGroups'] as List<dynamic>)
          .map((e) => BenchmarkGroup.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      activityHubs: (json['activityHubs'] as List<dynamic>)
          .map((e) => ActivityHub.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
      activities: (json['activities'] as List<dynamic>)
          .map((e) => ActivityItem.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  Map<String, dynamic> toJson() => {
    'trip': trip.toJson(),
    'hubs': hubs.map((e) => e.toJson()).toList(growable: false),
    'logisticsAlerts': logisticsAlerts
        .map((e) => e.toJson())
        .toList(growable: false),
    'trailClosures': trailClosures
        .map((e) => e.toJson())
        .toList(growable: false),
    'days': days.map((e) => e.toJson()).toList(growable: false),
    'stays': stays.map((e) => e.toJson()).toList(growable: false),
    'benchmarkGroups': benchmarkGroups
        .map((e) => e.toJson())
        .toList(growable: false),
    'activityHubs': activityHubs.map((e) => e.toJson()).toList(growable: false),
    'activities': activities.map((e) => e.toJson()).toList(growable: false),
  };
}

List<String> _stringList(dynamic value) {
  return (value as List<dynamic>)
      .map((item) => item as String)
      .toList(growable: false);
}
