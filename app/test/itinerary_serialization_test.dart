import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nz_travel_app/domain/models/activity_type.dart';
import 'package:nz_travel_app/domain/models/itinerary.dart';

void main() {
  late Map<String, dynamic> rawJson;
  late ItineraryData itinerary;

  setUpAll(() {
    final jsonText = File('assets/data/itinerary.json').readAsStringSync();
    rawJson = jsonDecode(jsonText) as Map<String, dynamic>;
    itinerary = ItineraryData.fromJson(rawJson);
  });

  test('loads expected counts for every itinerary section', () {
    expect(itinerary.hubs, hasLength(6));
    expect(itinerary.logisticsAlerts, hasLength(3));
    expect(itinerary.trailClosures, hasLength(2));
    expect(itinerary.days, hasLength(8));
    expect(itinerary.stays, hasLength(9));
    expect(itinerary.confirmedStays, hasLength(4));
    expect(itinerary.backupStays, hasLength(5));
    expect(itinerary.benchmarkGroups, hasLength(6));
    expect(itinerary.activityHubs, hasLength(6));
    expect(itinerary.activities, hasLength(25));
  });

  test('preserves all 7 external HTTPS booking URLs', () {
    final urls = itinerary.stays
        .map((stay) => stay.url)
        .whereType<String>()
        .toList();
    expect(urls, hasLength(7));
    for (final url in urls) {
      final uri = Uri.parse(url);
      expect(uri.scheme, equals('https'));
      expect(uri.host, isNotEmpty);
    }
  });

  test('all trackable IDs are unique and total 40 items', () {
    final allIds = <String>[
      for (final alert in itinerary.logisticsAlerts) alert.id,
      for (final day in itinerary.days) day.id,
      for (final stay in itinerary.confirmedStays) stay.id,
      for (final activity in itinerary.activities) activity.id,
    ];
    expect(allIds, hasLength(40));
    expect(itinerary.allTrackableIds, hasLength(40));
  });

  test('Day 4 spans both tauranga and rotorua hubs', () {
    final day4 = itinerary.days.firstWhere((d) => d.dayNumber == 4);
    expect(day4.hubIds, containsAll(['tauranga', 'rotorua']));
  });

  test('every activity uses a valid hub and ActivityType', () {
    final validHubIds = itinerary.hubs.map((h) => h.id).toSet();
    for (final activity in itinerary.activities) {
      expect(validHubIds, contains(activity.hubId));
      expect(ActivityType.values, contains(activity.type));
    }
  });

  test('round-trips toJson -> fromJson without losing data', () {
    final encoded = itinerary.toJson();
    final reparsed = ItineraryData.fromJson(encoded);

    expect(reparsed.trip.title, equals(itinerary.trip.title));
    expect(reparsed.hubs.length, equals(itinerary.hubs.length));
    expect(reparsed.days.length, equals(itinerary.days.length));
    expect(reparsed.stays.length, equals(itinerary.stays.length));
    expect(reparsed.activities.length, equals(itinerary.activities.length));
    expect(reparsed.allTrackableIds, equals(itinerary.allTrackableIds));
  });
}
