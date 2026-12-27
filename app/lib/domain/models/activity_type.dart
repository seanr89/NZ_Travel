enum ActivityType {
  hike,
  winery,
  brewery,
  attraction;

  static ActivityType fromJson(String value) {
    return switch (value) {
      'hike' => ActivityType.hike,
      'winery' => ActivityType.winery,
      'brewery' => ActivityType.brewery,
      'attraction' => ActivityType.attraction,
      _ => throw FormatException('Unknown activity type: $value'),
    };
  }

  String toJson() => name;

  String get label => switch (this) {
    ActivityType.hike => 'Hikes & Trails',
    ActivityType.winery => 'Wineries & Cellar Doors',
    ActivityType.brewery => 'Breweries & Pubs',
    ActivityType.attraction => 'Key Attractions',
  };

  String get shortLabel => switch (this) {
    ActivityType.hike => 'Hikes',
    ActivityType.winery => 'Wineries',
    ActivityType.brewery => 'Breweries',
    ActivityType.attraction => 'Attractions',
  };
}
