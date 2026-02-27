// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audio_recording.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AudioRecording {

 String get id; String get filePath; DateTime get startTime; DateTime? get endTime; bool get isTranscribed; String? get transcript; Duration? get duration;
/// Create a copy of AudioRecording
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AudioRecordingCopyWith<AudioRecording> get copyWith => _$AudioRecordingCopyWithImpl<AudioRecording>(this as AudioRecording, _$identity);

  /// Serializes this AudioRecording to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AudioRecording&&(identical(other.id, id) || other.id == id)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.isTranscribed, isTranscribed) || other.isTranscribed == isTranscribed)&&(identical(other.transcript, transcript) || other.transcript == transcript)&&(identical(other.duration, duration) || other.duration == duration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,filePath,startTime,endTime,isTranscribed,transcript,duration);

@override
String toString() {
  return 'AudioRecording(id: $id, filePath: $filePath, startTime: $startTime, endTime: $endTime, isTranscribed: $isTranscribed, transcript: $transcript, duration: $duration)';
}


}

/// @nodoc
abstract mixin class $AudioRecordingCopyWith<$Res>  {
  factory $AudioRecordingCopyWith(AudioRecording value, $Res Function(AudioRecording) _then) = _$AudioRecordingCopyWithImpl;
@useResult
$Res call({
 String id, String filePath, DateTime startTime, DateTime? endTime, bool isTranscribed, String? transcript, Duration? duration
});




}
/// @nodoc
class _$AudioRecordingCopyWithImpl<$Res>
    implements $AudioRecordingCopyWith<$Res> {
  _$AudioRecordingCopyWithImpl(this._self, this._then);

  final AudioRecording _self;
  final $Res Function(AudioRecording) _then;

/// Create a copy of AudioRecording
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? filePath = null,Object? startTime = null,Object? endTime = freezed,Object? isTranscribed = null,Object? transcript = freezed,Object? duration = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime?,isTranscribed: null == isTranscribed ? _self.isTranscribed : isTranscribed // ignore: cast_nullable_to_non_nullable
as bool,transcript: freezed == transcript ? _self.transcript : transcript // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}

}


/// Adds pattern-matching-related methods to [AudioRecording].
extension AudioRecordingPatterns on AudioRecording {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AudioRecording value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AudioRecording() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AudioRecording value)  $default,){
final _that = this;
switch (_that) {
case _AudioRecording():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AudioRecording value)?  $default,){
final _that = this;
switch (_that) {
case _AudioRecording() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String filePath,  DateTime startTime,  DateTime? endTime,  bool isTranscribed,  String? transcript,  Duration? duration)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AudioRecording() when $default != null:
return $default(_that.id,_that.filePath,_that.startTime,_that.endTime,_that.isTranscribed,_that.transcript,_that.duration);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String filePath,  DateTime startTime,  DateTime? endTime,  bool isTranscribed,  String? transcript,  Duration? duration)  $default,) {final _that = this;
switch (_that) {
case _AudioRecording():
return $default(_that.id,_that.filePath,_that.startTime,_that.endTime,_that.isTranscribed,_that.transcript,_that.duration);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String filePath,  DateTime startTime,  DateTime? endTime,  bool isTranscribed,  String? transcript,  Duration? duration)?  $default,) {final _that = this;
switch (_that) {
case _AudioRecording() when $default != null:
return $default(_that.id,_that.filePath,_that.startTime,_that.endTime,_that.isTranscribed,_that.transcript,_that.duration);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AudioRecording implements AudioRecording {
  const _AudioRecording({required this.id, required this.filePath, required this.startTime, this.endTime, this.isTranscribed = false, this.transcript, this.duration});
  factory _AudioRecording.fromJson(Map<String, dynamic> json) => _$AudioRecordingFromJson(json);

@override final  String id;
@override final  String filePath;
@override final  DateTime startTime;
@override final  DateTime? endTime;
@override@JsonKey() final  bool isTranscribed;
@override final  String? transcript;
@override final  Duration? duration;

/// Create a copy of AudioRecording
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AudioRecordingCopyWith<_AudioRecording> get copyWith => __$AudioRecordingCopyWithImpl<_AudioRecording>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AudioRecordingToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AudioRecording&&(identical(other.id, id) || other.id == id)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.startTime, startTime) || other.startTime == startTime)&&(identical(other.endTime, endTime) || other.endTime == endTime)&&(identical(other.isTranscribed, isTranscribed) || other.isTranscribed == isTranscribed)&&(identical(other.transcript, transcript) || other.transcript == transcript)&&(identical(other.duration, duration) || other.duration == duration));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,filePath,startTime,endTime,isTranscribed,transcript,duration);

@override
String toString() {
  return 'AudioRecording(id: $id, filePath: $filePath, startTime: $startTime, endTime: $endTime, isTranscribed: $isTranscribed, transcript: $transcript, duration: $duration)';
}


}

/// @nodoc
abstract mixin class _$AudioRecordingCopyWith<$Res> implements $AudioRecordingCopyWith<$Res> {
  factory _$AudioRecordingCopyWith(_AudioRecording value, $Res Function(_AudioRecording) _then) = __$AudioRecordingCopyWithImpl;
@override @useResult
$Res call({
 String id, String filePath, DateTime startTime, DateTime? endTime, bool isTranscribed, String? transcript, Duration? duration
});




}
/// @nodoc
class __$AudioRecordingCopyWithImpl<$Res>
    implements _$AudioRecordingCopyWith<$Res> {
  __$AudioRecordingCopyWithImpl(this._self, this._then);

  final _AudioRecording _self;
  final $Res Function(_AudioRecording) _then;

/// Create a copy of AudioRecording
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? filePath = null,Object? startTime = null,Object? endTime = freezed,Object? isTranscribed = null,Object? transcript = freezed,Object? duration = freezed,}) {
  return _then(_AudioRecording(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,startTime: null == startTime ? _self.startTime : startTime // ignore: cast_nullable_to_non_nullable
as DateTime,endTime: freezed == endTime ? _self.endTime : endTime // ignore: cast_nullable_to_non_nullable
as DateTime?,isTranscribed: null == isTranscribed ? _self.isTranscribed : isTranscribed // ignore: cast_nullable_to_non_nullable
as bool,transcript: freezed == transcript ? _self.transcript : transcript // ignore: cast_nullable_to_non_nullable
as String?,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,
  ));
}


}

// dart format on
