import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'aquaviz_app.dart';
import 'domain/repositories/station_repository.dart';
import 'domain/repositories/region_repository.dart';
import 'data/repositories/station_repository_impl.dart' as station_impl;
import 'data/repositories/region_repository_impl.dart' as region_impl;
import 'core/services/notification_service.dart';
import 'presentation/auth/login_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer(
    overrides: [
      stationRepositoryProvider.overrideWith(
          (ref) => ref.watch(station_impl.stationRepositoryProvider)),
      regionRepositoryProvider.overrideWith(
          (ref) => ref.watch(region_impl.regionRepositoryProvider)),
    ],
  );

  // Initialize Notification Service
  await container.read(notificationServiceProvider).init();

  // Initialize Login Controller (Load User Data)
  await container.read(loginControllerProvider.notifier).checkAuthStatus();

  runApp(UncontrolledProviderScope(
    container: container,
    child: const AquaVizApp(),
  ));
}
