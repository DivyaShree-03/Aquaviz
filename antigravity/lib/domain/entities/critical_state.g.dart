// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'critical_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CriticalStateImpl _$$CriticalStateImplFromJson(Map<String, dynamic> json) =>
    _$CriticalStateImpl(
      stateName: json['stateName'] as String,
      criticalDistrictsCount: (json['criticalDistrictsCount'] as num).toInt(),
      value: (json['value'] as num).toDouble(),
    );

Map<String, dynamic> _$$CriticalStateImplToJson(_$CriticalStateImpl instance) =>
    <String, dynamic>{
      'stateName': instance.stateName,
      'criticalDistrictsCount': instance.criticalDistrictsCount,
      'value': instance.value,
    };
