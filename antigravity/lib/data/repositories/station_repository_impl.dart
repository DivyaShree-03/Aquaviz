import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/station.dart';
import '../../domain/entities/water_level_point.dart';
import '../../domain/repositories/station_repository.dart';
import '../datasources/groundwater_remote_data_source.dart';
import '../models/station_model.dart';

part 'station_repository_impl.g.dart';

@riverpod
StationRepository stationRepository(Ref ref) {
  final remoteDataSource = ref.watch(groundwaterRemoteDataSourceProvider);
  return StationRepositoryImpl(remoteDataSource);
}

class StationRepositoryImpl implements StationRepository {
  final GroundwaterRemoteDataSource _remoteDataSource;

  StationRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<AppFailure, List<Station>>> getStations({
    String? state,
    String? district,
    String? status,
  }) async {
    try {
      // Fetch all stations
      List<StationModel> models = await _remoteDataSource.getStations();
      
      // Filter in memory (as the API returns all)
      if (state != null) {
        models = models.where((s) => s.state.toLowerCase() == state.toLowerCase()).toList();
      }
      if (district != null) {
        models = models.where((s) => s.district.toLowerCase() == district.toLowerCase()).toList();
      }
      if (status != null) {
        models = models.where((s) => s.status.toLowerCase() == status.toLowerCase()).toList();
      }

      return right(models.map((e) => e.toEntity()).toList());
    } catch (e) {
      return left(AppFailure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<AppFailure, Station>> getStationDetail(String stationId) async {
    try {
       // Since API returns all, we might need to find within 'all', or fetch again if cache is robust.
       // For now, let's fetch all and find the one.
       final models = await _remoteDataSource.getStations();
       final model = models.firstWhere((element) => element.id == stationId, 
          orElse: () => throw Exception('Station not found'));
       return right(model.toEntity());
    } catch (e) {
      return left(AppFailure.serverError(e.toString()));
    }
  }

  @override
  Future<Either<AppFailure, List<WaterLevelPoint>>> getStationTimeSeries(
    String stationId,
    DateTime from,
    DateTime to,
  ) async {
    // This API doesn't seem to support timeseries yet based on 'all' endpoint description.
    // Returning empty or mock for now to prevent crash if called.
    return right([]);
  }
}
