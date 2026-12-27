import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nz_travel_app/data/repositories/completion_repository.dart';
import 'package:nz_travel_app/data/repositories/itinerary_repository.dart';
import 'package:nz_travel_app/data/services/completion_storage_service.dart';
import 'package:nz_travel_app/data/services/itinerary_asset_service.dart';
import 'package:nz_travel_app/data/services/link_launcher_service.dart';
import 'package:nz_travel_app/main.dart';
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
  @override
  Future<bool> openUrl(String url) async => true;
}

Future<TripViewModel> _buildInitializedViewModel() async {
  final vm = TripViewModel(
    itineraryRepository: ItineraryRepository(assetService: _FileAssetService()),
    completionRepository: CompletionRepository(
      storageService: CompletionStorageService(),
    ),
    linkLauncherService: _FakeLinkLauncher(),
  );
  await vm.initialize();
  return vm;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'renders all 3 tabs, filters by hub & activity type, and persists checkmarks',
    (WidgetTester tester) async {
      // Use a realistic phone viewport to catch narrow-screen overflows.
      tester.view.physicalSize = const Size(390 * 2, 844 * 2);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final vm = await _buildInitializedViewModel();
      await tester.pumpWidget(NzTravelApp(viewModel: vm));
      await tester.pumpAndSettle();

      // Route tab renders initial summary and Day 1 (scroll down past KPI card).
      expect(find.text('NZ North Island Trip'), findsOneWidget);
      expect(find.text('0 / 40 items completed'), findsOneWidget);
      expect(find.text('Route & Driving Days'), findsOneWidget);
      final day1Title = find.text('Fly ZQN → AKL & Devonport');
      // Scroll down to Day 1 checkbox and tap it.
      final firstCheckbox = find.byType(Checkbox).first;
      await tester.scrollUntilVisible(
        day1Title,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(day1Title, findsOneWidget);

      await tester.scrollUntilVisible(
        firstCheckbox,
        -100,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(firstCheckbox);
      await tester.pumpAndSettle();
      // Drag slightly down if the checkbox sits close to the top header edge.
      final checkboxCenter = tester.getCenter(firstCheckbox);
      if (checkboxCenter.dy < 260) {
        await tester.drag(find.byType(Scrollable).last, const Offset(0, 120));
        await tester.pumpAndSettle();
      }
      await tester.tap(firstCheckbox);
      await tester.pumpAndSettle();
      expect(find.text('1 / 40 items completed'), findsOneWidget);
      expect(find.text('Done'), findsOneWidget);

      // Switch to Stays & Alerts tab.
      await tester.tap(find.text('Stays & Alerts'));
      await tester.pumpAndSettle();
      expect(find.text('Important 2027 Trail Closure Alert'), findsOneWidget);
      final grandMillennium = find.text('Grand Millennium Auckland');
      await tester.scrollUntilVisible(
        grandMillennium,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(grandMillennium, findsOneWidget);

      // Switch to Activities tab and filter by hub + type.
      await tester.tap(find.text('Activities'));
      await tester.pumpAndSettle();
      expect(find.text('Hikes, Wineries & Breweries'), findsOneWidget);

      await tester.tap(find.text('Auckland (Sun 24)'));
      await tester.pumpAndSettle();
      final northHead = find.text('Maungauika / North Head Historic Reserve');
      await tester.scrollUntilVisible(
        northHead,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(northHead, findsOneWidget);

      final breweriesChip = find.text('Breweries');
      await tester.scrollUntilVisible(
        breweriesChip,
        -200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      await tester.tap(breweriesChip);
      await tester.pumpAndSettle();
      final tinyTriumphs = find.text('Tiny Triumphs & The Patriot');
      await tester.scrollUntilVisible(
        tinyTriumphs,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      expect(tinyTriumphs, findsOneWidget);
      expect(
        find.text('Maungauika / North Head Historic Reserve'),
        findsNothing,
      );

      // Rebuild app with a fresh ViewModel to verify persisted checkmark survives restart.
      final restartedVm = await _buildInitializedViewModel();
      await tester.pumpWidget(NzTravelApp(viewModel: restartedVm));
      await tester.pumpAndSettle();
      expect(find.text('1 / 40 items completed'), findsOneWidget);
      expect(restartedVm.isCompleted('day_1'), isTrue);
    },
  );
}
