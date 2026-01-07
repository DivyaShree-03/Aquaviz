// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'region_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RegionSummaryImpl _$$RegionSummaryImplFromJson(Map<String, dynamic> json) =>
    _$RegionSummaryImpl(
      regionType: json['regionType'] as String,
      regionName: json['regionName'] as String,
      stationCount: (json['stationCount'] as num).toInt(),
      stationsOnline: (json['stationsOnline'] as num).toInt(),
      percentageCritical: (json['percentageCritical'] as num).toDouble(),
      percentageWarning: (json['percentageWarning'] as num).toDouble(),
      percentageNormal: (json['percentageNormal'] as num).toDouble(),
      overallTrend: json['overallTrend'] as String,
      averageGWLevel: (json['averageGWLevel'] as num).toDouble(),
      criticalDistrictsCount: (json['criticalDistrictsCount'] as num).toInt(),
      topCriticalStates: (json['topCriticalStates'] as List<dynamic>)
          .map((e) => CriticalState.fromJson(e as Map<String, dynamic>))
          .toList(),
      narrativeSummary: json['narrativeSummary'] as String,
    );

Map<String, dynamic> _$$RegionSummaryImplToJson(_$RegionSummaryImpl instance) =>
    <String, dynamic>{
      'regionType': instance.regionType,
      'regionName': instance.regionName,
      'stationCount': instance.stationCount,
      'stationsOnline': instance.stationsOnline,
      'percentageCritical': instance.percentageCritical,
      'percentageWarning': instance.percentageWarning,
      'percentageNormal': instance.percentageNormal,
      'overallTrend': instance.overallTrend,
      'averageGWLevel': instance.averageGWLevel,
      'criticalDistrictsCount': instance.criticalDistrictsCount,
      'topCriticalStates': instance.topCriticalStates,
      'narrativeSummary': instance.narrativeSummary,
    };
