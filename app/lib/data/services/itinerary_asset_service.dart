import 'dart:convert';

import 'package:flutter/services.dart';

class ItineraryAssetService {
  ItineraryAssetService({AssetBundle? assetBundle, String? assetPath})
    : _assetBundle = assetBundle ?? rootBundle,
      _assetPath = assetPath ?? defaultAssetPath;

  static const String defaultAssetPath = 'assets/data/itinerary.json';

  final AssetBundle _assetBundle;
  final String _assetPath;

  Future<Map<String, dynamic>> loadRawItinerary() async {
    final jsonString = await _assetBundle.loadString(_assetPath);
    final decoded = jsonDecode(jsonString);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Itinerary JSON root must be an object.');
    }
    return decoded;
  }
}
