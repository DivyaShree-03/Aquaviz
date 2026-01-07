import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../models/station_model.dart';
import '../../models/water_level_point_model.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/config/app_config.dart';

part 'station_remote_data_source.g.dart';

abstract class StationRemoteDataSource {
  Future<List<StationModel>> getStations(
      {String? state, String? district, String? status});
  Future<StationModel> getStationDetail(String stationId);
  Future<List<WaterLevelPointModel>> getStationTimeSeries(
      String stationId, DateTime from, DateTime to);
}

@riverpod
StationRemoteDataSource stationRemoteDataSource(Ref ref) {
  final dio = ref.watch(dioProvider);
  return StationRemoteDataSourceImpl(dio);
}

class StationRemoteDataSourceImpl implements StationRemoteDataSource {
  final Dio _dio;

  StationRemoteDataSourceImpl(this._dio);

  @override
  Future<List<StationModel>> getStations({
    String? state,
    String? district,
    String? status,
  }) async {
    if (AppConfig.useMockData) {
      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 500));
      return _getMockStations();
    }

    try {
      final queryParams = <String, dynamic>{};
      if (state != null) queryParams['state'] = state;
      if (district != null) queryParams['district'] = district;
      if (status != null) queryParams['status'] = status;

      final response = await _dio.get(
        '/stations',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((json) => StationModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load stations: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  @override
  Future<StationModel> getStationDetail(String stationId) async {
    if (AppConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      return _getMockStationDetail(stationId);
    }
    
    try {
      final response = await _dio.get('/stations/$stationId');

      if (response.statusCode == 200) {
        final data = response.data['data'] ?? response.data;
        return StationModel.fromJson(data);
      } else {
        throw Exception(
            'Failed to load station detail: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  @override
  Future<List<WaterLevelPointModel>> getStationTimeSeries(
      String stationId, DateTime from, DateTime to) async {
    if (AppConfig.useMockData) {
      await Future.delayed(const Duration(milliseconds: 300));
      return _getMockTimeSeries(stationId, from, to);
    }

    try {
      final response = await _dio.get(
        '/stations/$stationId/timeseries',
        queryParameters: {
          'from': from.toIso8601String(),
          'to': to.toIso8601String(),
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'] ?? response.data;
        return data.map((json) => WaterLevelPointModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load time series: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Network error: ${e.message}');
    }
  }

  // Mock Data Helpers

  List<StationModel> _getMockStations() {
    return [
      StationModel(
        id: 'ST001',
        code: 'ST001',
        name: 'Anna Nagar Station',
        state: 'Tamil Nadu',
        district: 'Chennai',
        latitude: 13.0850,
        longitude: 80.2100,
        latestWaterLevel: 12.5,
        status: 'Active',
        lastUpdatedAt: DateTime.now(),
      ),
      StationModel(
        id: 'ST002',
        code: 'ST002',
        name: 'Gurugram Central',
        state: 'Haryana',
        district: 'Gurugram',
        latitude: 28.4595,
        longitude: 77.0266,
        latestWaterLevel: 25.4,
        status: 'Critical',
        lastUpdatedAt: DateTime.now(),
      ),
      StationModel(
        id: 'ST003',
        code: 'ST003',
        name: 'Adyar River Monitor',
        state: 'Tamil Nadu',
        district: 'Chennai',
        latitude: 13.0012,
        longitude: 80.2565,
        latestWaterLevel: 8.2,
        status: 'Active',
        lastUpdatedAt: DateTime.now(),
      ),
       StationModel(
        id: 'ST004',
        code: 'ST004',
        name: 'Faridabad North',
        state: 'Haryana',
        district: 'Faridabad',
        latitude: 28.4089,
        longitude: 77.3178,
        latestWaterLevel: 18.9,
        status: 'Semi-Critical',
        lastUpdatedAt: DateTime.now(),
      ),
      StationModel(
        id: 'ST005',
        code: 'ST005',
        name: 'Coimbatore West',
        state: 'Tamil Nadu',
        district: 'Coimbatore',
        latitude: 11.0168,
        longitude: 76.9558,
        latestWaterLevel: 45.1,
        status: 'Critical',
        lastUpdatedAt: DateTime.now(),
      ),
    ];
  }

  StationModel _getMockStationDetail(String id) {
    return StationModel(
      id: id,
      code: id,
      name: 'Mock Station $id',
      state: 'Tamil Nadu',
      district: 'Chennai',
      latitude: 13.0827,
      longitude: 80.2707,
      latestWaterLevel: 15.0,
      status: 'Active',
      lastUpdatedAt: DateTime.now(),
    );
  }

  List<WaterLevelPointModel> _getMockTimeSeries(String stationId, DateTime from, DateTime to) {
    final points = <WaterLevelPointModel>[];
    final days = to.difference(from).inDays;
    
    // Generate data dependent on date to be consistent
    for (int i = 0; i <= days; i++) {
      final date = from.add(Duration(days: i));
      // Sine wave pattern for realistic looking data
      final value = 15.0 + 2.0 * (date.day % 10) / 10.0; 
      points.add(WaterLevelPointModel(
        stationId: stationId,
        timestamp: date,
        waterLevel: value,
      ));
    }
    return points;
  }
}


