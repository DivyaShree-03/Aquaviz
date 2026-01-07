import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/region_summary.dart';
import '../../domain/usecases/get_region_summary.dart';
import '../../core/services/notification_service.dart';

part 'home_controller.g.dart';

@riverpod
class HomeController extends _$HomeController {
  @override
  FutureOr<RegionSummary> build() {
    return _fetchSummary();
  }

  Future<RegionSummary> _fetchSummary() async {
    final useCase = ref.watch(getRegionSummaryProvider);
    final result = await useCase(regionType: 'National', regionName: 'India');
    
    return result.fold(
      (failure) => throw failure,
      (summary) {
        if (summary.percentageCritical > 20) {
           ref.read(notificationServiceProvider).showCriticalAlert(
            title: 'Critical Groundwater Levels',
            body: 'Critical regions have exceeded 20%. Immediate attention required.',
          );
        }
        return summary;
      },
    );
  }

  Future<void> refresh() async {
    // Set loading state without destroying current data if possible
    // For now, we'll just reload
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _fetchSummary());
  }
}
