import 'package:freezed_annotation/freezed_annotation.dart';

part 'critical_state.freezed.dart';
part 'critical_state.g.dart';

@freezed
class CriticalState with _$CriticalState {
  const factory CriticalState({
    required String stateName,
    required int criticalDistrictsCount,
    required double value, // m/yr
  }) = _CriticalState;

  factory CriticalState.fromJson(Map<String, dynamic> json) =>
      _$CriticalStateFromJson(json);
}
