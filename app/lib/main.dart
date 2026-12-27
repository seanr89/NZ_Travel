import 'package:material_ui/material_ui.dart';

import 'data/repositories/completion_repository.dart';
import 'data/repositories/itinerary_repository.dart';
import 'data/services/completion_storage_service.dart';
import 'data/services/itinerary_asset_service.dart';
import 'data/services/link_launcher_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/home/view_models/trip_view_model.dart';
import 'ui/features/home/views/home_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final viewModel = TripViewModel(
    itineraryRepository: ItineraryRepository(
      assetService: ItineraryAssetService(),
    ),
    completionRepository: CompletionRepository(
      storageService: CompletionStorageService(),
    ),
    linkLauncherService: LinkLauncherService(),
  );
  viewModel.initialize();

  runApp(NzTravelApp(viewModel: viewModel));
}

class NzTravelApp extends StatelessWidget {
  const NzTravelApp({super.key, required this.viewModel});

  final TripViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NZ Road Trip',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: HomeShell(viewModel: viewModel),
    );
  }
}
