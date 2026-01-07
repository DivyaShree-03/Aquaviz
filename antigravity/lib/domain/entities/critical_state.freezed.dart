// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'critical_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

CriticalState _$CriticalStateFromJson(Map<String, dynamic> json) {
  return _CriticalState.fromJson(json);
}

/// @nodoc
mixin _$CriticalState {
  String get stateName => throw _privateConstructorUsedError;
  int get criticalDistrictsCount => throw _privateConstructorUsedError;
  double get value => throw _privateConstructorUsedError;

  /// Serializes this CriticalState to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of CriticalState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CriticalStateCopyWith<CriticalState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CriticalStateCopyWith<$Res> {
  factory $CriticalStateCopyWith(
          CriticalState value, $Res Function(CriticalState) then) =
      _$CriticalStateCopyWithImpl<$Res, CriticalState>;
  @useResult
  $Res call({String stateName, int criticalDistrictsCount, double value});
}

/// @nodoc
class _$CriticalStateCopyWithImpl<$Res, $Val extends CriticalState>
    implements $CriticalStateCopyWith<$Res> {
  _$CriticalStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CriticalState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? stateName = null,
    Object? criticalDistrictsCount = null,
    Object? value = null,
  }) {
    return _then(_value.copyWith(
      stateName: null == stateName
          ? _value.stateName
          : stateName // ignore: cast_nullable_to_non_nullable
              as String,
      criticalDistrictsCount: null == criticalDistrictsCount
          ? _value.criticalDistrictsCount
          : criticalDistrictsCount // ignore: cast_nullable_to_non_nullable
              as int,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$CriticalStateImplCopyWith<$Res>
    implements $CriticalStateCopyWith<$Res> {
  factory _$$CriticalStateImplCopyWith(
          _$CriticalStateImpl value, $Res Function(_$CriticalStateImpl) then) =
      __$$CriticalStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String stateName, int criticalDistrictsCount, double value});
}

/// @nodoc
class __$$CriticalStateImplCopyWithImpl<$Res>
    extends _$CriticalStateCopyWithImpl<$Res, _$CriticalStateImpl>
    implements _$$CriticalStateImplCopyWith<$Res> {
  __$$CriticalStateImplCopyWithImpl(
      _$CriticalStateImpl _value, $Res Function(_$CriticalStateImpl) _then)
      : super(_value, _then);

  /// Create a copy of CriticalState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? stateName = null,
    Object? criticalDistrictsCount = null,
    Object? value = null,
  }) {
    return _then(_$CriticalStateImpl(
      stateName: null == stateName
          ? _value.stateName
          : stateName // ignore: cast_nullable_to_non_nullable
              as String,
      criticalDistrictsCount: null == criticalDistrictsCount
          ? _value.criticalDistrictsCount
          : criticalDistrictsCount // ignore: cast_nullable_to_non_nullable
              as int,
      value: null == value
          ? _value.value
          : value // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$CriticalStateImpl implements _CriticalState {
  const _$CriticalStateImpl(
      {required this.stateName,
      required this.criticalDistrictsCount,
      required this.value});

  factory _$CriticalStateImpl.fromJson(Map<String, dynamic> json) =>
      _$$CriticalStateImplFromJson(json);

  @override
  final String stateName;
  @override
  final int criticalDistrictsCount;
  @override
  final double value;

  @override
  String toString() {
    return 'CriticalState(stateName: $stateName, criticalDistrictsCount: $criticalDistrictsCount, value: $value)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CriticalStateImpl &&
            (identical(other.stateName, stateName) ||
                other.stateName == stateName) &&
            (identical(other.criticalDistrictsCount, criticalDistrictsCount) ||
                other.criticalDistrictsCount == criticalDistrictsCount) &&
            (identical(other.value, value) || other.value == value));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, stateName, criticalDistrictsCount, value);

  /// Create a copy of CriticalState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CriticalStateImplCopyWith<_$CriticalStateImpl> get copyWith =>
      __$$CriticalStateImplCopyWithImpl<_$CriticalStateImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$CriticalStateImplToJson(
      this,
    );
  }
}

abstract class _CriticalState implements CriticalState {
  const factory _CriticalState(
      {required final String stateName,
      required final int criticalDistrictsCount,
      required final double value}) = _$CriticalStateImpl;

  factory _CriticalState.fromJson(Map<String, dynamic> json) =
      _$CriticalStateImpl.fromJson;

  @override
  String get stateName;
  @override
  int get criticalDistrictsCount;
  @override
  double get value;

  /// Create a copy of CriticalState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CriticalStateImplCopyWith<_$CriticalStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
