// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'audio_recording.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AudioRecording _$AudioRecordingFromJson(Map<String, dynamic> json) =>
    _AudioRecording(
      id: json['id'] as String,
      filePath: json['filePath'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] == null
          ? null
          : DateTime.parse(json['endTime'] as String),
      isTranscribed: json['isTranscribed'] as bool? ?? false,
      transcript: json['transcript'] as String?,
      duration: json['duration'] == null
          ? null
          : Duration(microseconds: (json['duration'] as num).toInt()),
    );

Map<String, dynamic> _$AudioRecordingToJson(_AudioRecording instance) =>
    <String, dynamic>{
      'id': instance.id,
      'filePath': instance.filePath,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime?.toIso8601String(),
      'isTranscribed': instance.isTranscribed,
      'transcript': instance.transcript,
      'duration': instance.duration?.inMicroseconds,
    };
