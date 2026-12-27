import '../../domain/models/itinerary.dart';
import '../services/itinerary_asset_service.dart';

class ItineraryRepository {
  ItineraryRepository({required this._assetService});

  final ItineraryAssetService _assetService;
  ItineraryData? _cached;

  Future<ItineraryData> getItinerary() async {
    final cached = _cached;
    if (cached != null) return cached;

    final raw = await _assetService.loadRawItinerary();
    final parsed = ItineraryData.fromJson(raw);
    _cached = parsed;
    return parsed;
  }
}
