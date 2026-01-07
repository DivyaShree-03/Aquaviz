// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'region_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

RegionModel _$RegionModelFromJson(Map<String, dynamic> json) {
  return _RegionModel.fromJson(json);
}

/// @nodoc
mixin _$RegionModel {
  String get regionType => throw _privateConstructorUsedError;
  String get regionName => throw _privateConstructorUsedError;
  int get stationCount => throw _privateConstructorUsedError;
  int get stationsOnline => throw _privateConstructorUsedError;
  double get percentageCritical => throw _privateConstructorUsedError;
  double get percentageWarning => throw _privateConstructorUsedError;
  double get percentageNormal => throw _privateConstructorUsedError;
  String get overallTrend => throw _privateConstructorUsedError;
  double get averageGWLevel => throw _privateConstructorUsedError;
  int get criticalDistrictsCount => throw _privateConstructorUsedError;
  List<CriticalState> get topCriticalStates =>
      throw _privateConstructorUsedError;
  String get narrativeSummary => throw _privateConstructorUsedError;

  /// Serializes this RegionModel to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RegionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RegionModelCopyWith<RegionModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RegionModelCopyWith<$Res> {
  factory $RegionModelCopyWith(
          RegionModel value, $Res Function(RegionModel) then) =
      _$RegionModelCopyWithImpl<$Res, RegionModel>;
  @useResult
  $Res call(
      {String regionType,
      String regionName,
      int stationCount,
      int stationsOnline,
      double percentageCritical,
      double percentageWarning,
      double percentageNormal,
      String overallTrend,
      double averageGWLevel,
      int criticalDistrictsCount,
      List<CriticalState> topCriticalStates,
      String narrativeSummary});
}

/// @nodoc
class _$RegionModelCopyWithImpl<$Res, $Val extends RegionModel>
    implements $RegionModelCopyWith<$Res> {
  _$RegionModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RegionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? regionType = null,
    Object? regionName = null,
    Object? stationCount = null,
    Object? stationsOnline = null,
    Object? percentageCritical = null,
    Object? percentageWarning = null,
    Object? percentageNormal = null,
    Object? overallTrend = null,
    Object? averageGWLevel = null,
    Object? criticalDistrictsCount = null,
    Object? topCriticalStates = null,
    Object? narrativeSummary = null,
  }) {
    return _then(_value.copyWith(
      regionType: null == regionType
          ? _value.regionType
          : regionType // ignore: cast_nullable_to_non_nullable
              as String,
      regionName: null == regionName
          ? _value.regionName
          : regionName // ignore: cast_nullable_to_non_nullable
              as String,
      stationCount: null == stationCount
          ? _value.stationCount
          : stationCount // ignore: cast_nullable_to_non_nullable
              as int,
      stationsOnline: null == stationsOnline
          ? _value.stationsOnline
          : stationsOnline // ignore: cast_nullable_to_non_nullable
              as int,
      percentageCritical: null == percentageCritical
          ? _value.percentageCritical
          : percentageCritical // ignore: cast_nullable_to_non_nullable
              as double,
      percentageWarning: null == percentageWarning
          ? _value.percentageWarning
          : percentageWarning // ignore: cast_nullable_to_non_nullable
              as double,
      percentageNormal: null == percentageNormal
          ? _value.percentageNormal
          : percentageNormal // ignore: cast_nullable_to_non_nullable
              as double,
      overallTrend: null == overallTrend
          ? _value.overallTrend
          : overallTrend // ignore: cast_nullable_to_non_nullable
              as String,
      averageGWLevel: null == averageGWLevel
          ? _value.averageGWLevel
          : averageGWLevel // ignore: cast_nullable_to_non_nullable
              as double,
      criticalDistrictsCount: null == criticalDistrictsCount
          ? _value.criticalDistrictsCount
          : criticalDistrictsCount // ignore: cast_nullable_to_non_nullable
              as int,
      topCriticalStates: null == topCriticalStates
          ? _value.topCriticalStates
          : topCriticalStates // ignore: cast_nullable_to_non_nullable
              as List<CriticalState>,
      narrativeSummary: null == narrativeSummary
          ? _value.narrativeSummary
          : narrativeSummary // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$RegionModelImplCopyWith<$Res>
    implements $RegionModelCopyWith<$Res> {
  factory _$$RegionModelImplCopyWith(
          _$RegionModelImpl value, $Res Function(_$RegionModelImpl) then) =
      __$$RegionModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String regionType,
      String regionName,
      int stationCount,
      int stationsOnline,
      double percentageCritical,
      double percentageWarning,
      double percentageNormal,
      String overallTrend,
      double averageGWLevel,
      int criticalDistrictsCount,
      List<CriticalState> topCriticalStates,
      String narrativeSummary});
}

/// @nodoc
class __$$RegionModelImplCopyWithImpl<$Res>
    extends _$RegionModelCopyWithImpl<$Res, _$RegionModelImpl>
    implements _$$RegionModelImplCopyWith<$Res> {
  __$$RegionModelImplCopyWithImpl(
      _$RegionModelImpl _value, $Res Function(_$RegionModelImpl) _then)
      : super(_value, _then);

  /// Create a copy of RegionModel
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? regionType = null,
    Object? regionName = null,
    Object? stationCount = null,
    Object? stationsOnline = null,
    Object? percentageCritical = null,
    Object? percentageWarning = null,
    Object? percentageNormal = null,
    Object? overallTrend = null,
    Object? averageGWLevel = null,
    Object? criticalDistrictsCount = null,
    Object? topCriticalStates = null,
    Object? narrativeSummary = null,
  }) {
    return _then(_$RegionModelImpl(
      regionType: null == regionType
          ? _value.regionType
          : regionType // ignore: cast_nullable_to_non_nullable
              as String,
      regionName: null == regionName
          ? _value.regionName
          : regionName // ignore: cast_nullable_to_non_nullable
              as String,
      stationCount: null == stationCount
          ? _value.stationCount
          : stationCount // ignore: cast_nullable_to_non_nullable
              as int,
      stationsOnline: null == stationsOnline
          ? _value.stationsOnline
          : stationsOnline // ignore: cast_nullable_to_non_nullable
              as int,
      percentageCritical: null == percentageCritical
          ? _value.percentageCritical
          : percentageCritical // ignore: cast_nullable_to_non_nullable
              as double,
      percentageWarning: null == percentageWarning
          ? _value.percentageWarning
          : percentageWarning // ignore: cast_nullable_to_non_nullable
              as double,
      percentageNormal: null == percentageNormal
          ? _value.percentageNormal
          : percentageNormal // ignore: cast_nullable_to_non_nullable
              as double,
      overallTrend: null == overallTrend
          ? _value.overallTrend
          : overallTrend // ignore: cast_nullable_to_non_nullable
              as String,
      averageGWLevel: null == averageGWLevel
          ? _value.averageGWLevel
          : averageGWLevel // ignore: cast_nullable_to_non_nullable
              as double,
      criticalDistrictsCount: null == criticalDistrictsCount
          ? _value.criticalDistrictsCount
          : criticalDistrictsCount // ignore: cast_nullable_to_non_nullable
              as int,
      topCriticalStates: null == topCriticalStates
          ? _value._topCriticalStates
          : topCriticalStates // ignore: cast_nullable_to_non_nullable
              as List<CriticalState>,
      narrativeSummary: null == narrativeSummary
          ? _value.narrativeSummary
          : narrativeSummary // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$RegionModelImpl extends _RegionModel {
  const _$RegionModelImpl(
      {required this.regionType,
      required this.regionName,
      required this.stationCount,
      required this.stationsOnline,
      required this.percentageCritical,
      required this.percentageWarning,
      required this.percentageNormal,
      required this.overallTrend,
      required this.averageGWLevel,
      required this.criticalDistrictsCount,
      required final List<CriticalState> topCriticalStates,
      required this.narrativeSummary})
      : _topCriticalStates = topCriticalStates,
        super._();

  factory _$RegionModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$RegionModelImplFromJson(json);

  @override
  final String regionType;
  @override
  final String regionName;
  @override
  final int stationCount;
  @override
  final int stationsOnline;
  @override
  final double percentageCritical;
  @override
  final double percentageWarning;
  @override
  final double percentageNormal;
  @override
  final String overallTrend;
  @override
  final double averageGWLevel;
  @override
  final int criticalDistrictsCount;
  final List<CriticalState> _topCriticalStates;
  @override
  List<CriticalState> get topCriticalStates {
    if (_topCriticalStates is EqualUnmodifiableListView)
      return _topCriticalStates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topCriticalStates);
  }

  @override
  final String narrativeSummary;

  @override
  String toString() {
    return 'RegionModel(regionType: $regionType, regionName: $regionName, stationCount: $stationCount, stationsOnline: $stationsOnline, percentageCritical: $percentageCritical, percentageWarning: $percentageWarning, percentageNormal: $percentageNormal, overallTrend: $overallTrend, averageGWLevel: $averageGWLevel, criticalDistrictsCount: $criticalDistrictsCount, topCriticalStates: $topCriticalStates, narrativeSummary: $narrativeSummary)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RegionModelImpl &&
            (identical(other.regionType, regionType) ||
                other.regionType == regionType) &&
            (identical(other.regionName, regionName) ||
                other.regionName == regionName) &&
            (identical(other.stationCount, stationCount) ||
                other.stationCount == stationCount) &&
            (identical(other.stationsOnline, stationsOnline) ||
                other.stationsOnline == stationsOnline) &&
            (identical(other.percentageCritical, percentageCritical) ||
                other.percentageCritical == percentageCritical) &&
            (identical(other.percentageWarning, percentageWarning) ||
                other.percentageWarning == percentageWarning) &&
            (identical(other.percentageNormal, percentageNormal) ||
                other.percentageNormal == percentageNormal) &&
            (identical(other.overallTrend, overallTrend) ||
                other.overallTrend == overallTrend) &&
            (identical(other.averageGWLevel, averageGWLevel) ||
                other.averageGWLevel == averageGWLevel) &&
            (identical(other.criticalDistrictsCount, criticalDistrictsCount) ||
                other.criticalDistrictsCount == criticalDistrictsCount) &&
            const DeepCollectionEquality()
                .equals(other._topCriticalStates, _topCriticalStates) &&
            (identical(other.narrativeSummary, narrativeSummary) ||
                other.narrativeSummary == narrativeSummary));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      regionType,
      regionName,
      stationCount,
      stationsOnline,
      percentageCritical,
      percentageWarning,
      percentageNormal,
      overallTrend,
      averageGWLevel,
      criticalDistrictsCount,
      const DeepCollectionEquality().hash(_topCriticalStates),
      narrativeSummary);

  /// Create a copy of RegionModel
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RegionModelImplCopyWith<_$RegionModelImpl> get copyWith =>
      __$$RegionModelImplCopyWithImpl<_$RegionModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$RegionModelImplToJson(
      this,
    );
  }
}

abstract class _RegionModel extends RegionModel {
  const factory _RegionModel(
      {required final String regionType,
      required final String regionName,
      required final int stationCount,
      required final int stationsOnline,
      required final double percentageCritical,
      required final double percentageWarning,
      required final double percentageNormal,
      required final String overallTrend,
      required final double averageGWLevel,
      required final int criticalDistrictsCount,
      required final List<CriticalState> topCriticalStates,
      required final String narrativeSummary}) = _$RegionModelImpl;
  const _RegionModel._() : super._();

  factory _RegionModel.fromJson(Map<String, dynamic> json) =
      _$RegionModelImpl.fromJson;

  @override
  String get regionType;
  @override
  String get regionName;
  @override
  int get stationCount;
  @override
  int get stationsOnline;
  @override
  double get percentageCritical;
  @override
  double get percentageWarning;
  @override
  double get percentageNormal;
  @override
  String get overallTrend;
  @override
  double get averageGWLevel;
  @override
  int get criticalDistrictsCount;
  @override
  List<CriticalState> get topCriticalStates;
  @override
  String get narrativeSummary;

  /// Create a copy of RegionModel
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RegionModelImplCopyWith<_$RegionModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
