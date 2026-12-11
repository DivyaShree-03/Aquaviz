import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nova/core/layout/breakpoints.dart';
import 'package:nova/core/layout/content_frame.dart';
import 'package:nova/domain/entities/critical_state.dart';
import 'package:nova/domain/entities/region_summary.dart';
import 'package:nova/presentation/community/community_page.dart';
import 'package:nova/presentation/home/home_controller.dart';
import 'package:nova/presentation/home/home_screen.dart';
import 'package:nova/presentation/settings/settings_screen.dart';

class _FakeHomeController extends HomeController {
  @override
  Future<RegionSummary> build() async {
    return const RegionSummary(
      regionType: 'National',
      regionName: 'India',
      stationCount: 5260,
      stationsOnline: 5100,
      percentageCritical: 12.0,
      percentageWarning: 18.0,
      percentageNormal: 70.0,
      overallTrend: 'stable',
      averageGWLevel: -12.5,
      criticalDistrictsCount: 38,
      topCriticalStates: [
        CriticalState(
          stateName: 'Tamil Nadu',
          criticalDistrictsCount: 18,
          value: -1.8,
        ),
        CriticalState(
          stateName: 'Haryana',
          criticalDistrictsCount: 12,
          value: -1.5,
        ),
      ],
      narrativeSummary: 'National summary.',
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => '.',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/shared_preferences'),
      (call) async {
        if (call.method == 'getAll') return <String, Object>{};
        return true;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      null,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/shared_preferences'),
      null,
    );
  });

  test('WindowSizeClass.fromWidth matches Material 3 breakpoints', () {
    expect(WindowSizeClass.fromWidth(400), WindowSizeClass.compact);
    expect(WindowSizeClass.fromWidth(599), WindowSizeClass.compact);
    expect(WindowSizeClass.fromWidth(600), WindowSizeClass.medium);
    expect(WindowSizeClass.fromWidth(700), WindowSizeClass.medium);
    expect(WindowSizeClass.fromWidth(839), WindowSizeClass.medium);
    expect(WindowSizeClass.fromWidth(840), WindowSizeClass.expanded);
    expect(WindowSizeClass.fromWidth(1000), WindowSizeClass.expanded);
    expect(WindowSizeClass.fromWidth(1199), WindowSizeClass.expanded);
    expect(WindowSizeClass.fromWidth(1200), WindowSizeClass.large);
    expect(WindowSizeClass.fromWidth(1400), WindowSizeClass.large);
    expect(WindowSizeClass.fromWidth(1599), WindowSizeClass.large);
    expect(WindowSizeClass.fromWidth(1600), WindowSizeClass.extraLarge);
    expect(WindowSizeClass.fromWidth(1800), WindowSizeClass.extraLarge);
  });

  for (final width in [400.0, 700.0, 1000.0, 1400.0, 1800.0]) {
    testWidgets('HomeScreen responsive layout at ${width.toInt()}dp wide',
        (tester) async {
      tester.view.physicalSize = Size(width, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeControllerProvider.overrideWith(_FakeHomeController.new),
          ],
          child: const MaterialApp(home: HomeScreen()),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));

      final sizeClass = WindowSizeClass.fromWidth(width);

      if (sizeClass == WindowSizeClass.compact) {
        expect(find.byType(BottomNavigationBar), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
      } else {
        expect(find.byType(BottomNavigationBar), findsNothing);
        expect(find.byType(NavigationRail), findsOneWidget);
        final rail =
            tester.widget<NavigationRail>(find.byType(NavigationRail));
        expect(rail.destinations.length, 6);
        expect(
          rail.labelType,
          sizeClass.isExpandedOrLarger
              ? NavigationRailLabelType.all
              : NavigationRailLabelType.none,
        );
      }

      // Verify both grids in DashboardTab use breakpoint column counts and non-tall aspect ratio.
      final grids = tester.widgetList<GridView>(find.byType(GridView)).toList();
      expect(grids.length, 2);
      for (final grid in grids) {
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, sizeClass.gridColumns);
        expect(delegate.childAspectRatio, greaterThanOrEqualTo(1.0));
      }

      // Verify ContentFrame maxWidth cap (1200) on wide screens.
      final contentFrame = find.byType(ContentFrame).first;
      expect(tester.getRect(contentFrame).width, lessThanOrEqualTo(width));

      final cardColumn = find.text('Dynamic Groundwater Analytics');
      expect(cardColumn, findsOneWidget);
    });
  }

  testWidgets(
      'CommunityPage grid uses breakpoint columns and SettingsScreen caps at 840',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await HttpOverrides.runZoned(
      () async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(home: CommunityPage()),
          ),
        );
        await tester.pump();

        final grid = tester.widget<GridView>(find.byType(GridView));
        final delegate =
            grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
        expect(delegate.crossAxisCount, 5);
        expect(delegate.childAspectRatio, greaterThanOrEqualTo(1.15));
      },
      createHttpClient: (_) => _MockHttpClient(),
    );

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pump();

    final settingsFrame = tester.widget<ContentFrame>(find.byType(ContentFrame));
    expect(settingsFrame.maxWidth, 840);
  });
}

class _MockHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _MockHttpClientRequest();
}

class _MockHttpClientRequest implements HttpClientRequest {
  @override
  final HttpHeaders headers = _MockHttpHeaders();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);

  @override
  Future<HttpClientResponse> close() async => _MockHttpClientResponse();
}

class _MockHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MockHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  static final List<int> _transparentPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
  );

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _transparentPng.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.fromIterable([_transparentPng]).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
