import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../models/region_model.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/config/app_config.dart';
import '../../../domain/entities/critical_state.dart';

part 'region_remote_data_source.g.dart';

abstract class RegionRemoteDataSource {
  Future<RegionModel> getRegionSummary(
      {required String regionType, required String regionName});
  Future<List<String>> getAvailableRegions(String regionType);
}

@riverpod
RegionRemoteDataSource regionRemoteDataSource(Ref ref) {
  final dio = ref.watch(dioProvider);
  return RegionRemoteDataSourceImpl(dio);
}

class RegionRemoteDataSourceImpl implements RegionRemoteDataSource {
  final Dio _dio;

  RegionRemoteDataSourceImpl(this._dio);

  @override
  Future<RegionModel> getRegionSummary({
    required String regionType,
    required String regionName,
  }) async {
    if (AppConfig.useMockData) {
      // Return enhanced mock data
      return RegionModel(
        regionType: regionType,
        regionName: regionName,
        stationCount: 1240, // Static constant
        stationsOnline: 5, // Fixed override
        percentageCritical: 15.5,
        percentageWarning: 22.0,
        percentageNormal: 62.5,
        overallTrend: 'stable',
        averageGWLevel: 12.5, // Fetched/Mocked
        criticalDistrictsCount: 42, // Fetched/Mocked
        topCriticalStates: [
          const CriticalState(
              stateName: 'Punjab', criticalDistrictsCount: 12, value: -1.2),
          const CriticalState(
              stateName: 'Haryana', criticalDistrictsCount: 8, value: -0.8),
          const CriticalState(
              stateName: 'Tamil Nadu', criticalDistrictsCount: 5, value: -0.5),
        ],
        narrativeSummary:
            'Groundwater levels are stable across most regions, with critical declines observed in northern states.',
      );
    }

    try {
      final response = await _dio.get(
        '/regions/summary',
        queryParameters: {
          'type': regionType,
          'name': regionName,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        return RegionModel.fromJson(data);
      } else {
        throw Exception(
            'Failed to load region summary: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  @override
  Future<List<String>> getAvailableRegions(String regionType) async {
    try {
      final response = await _dio.get(
        '/regions',
        queryParameters: {'type': regionType},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((item) => item.toString()).toList();
      } else {
        throw Exception(
            'Failed to load available regions: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }
}
