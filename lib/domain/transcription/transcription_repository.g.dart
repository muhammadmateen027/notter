// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transcription_repository.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalysisResult _$AnalysisResultFromJson(Map<String, dynamic> json) =>
    AnalysisResult(
      type: $enumDecode(_$AnalysisTypeEnumMap, json['type']),
      content: json['content'] as String,
    );

Map<String, dynamic> _$AnalysisResultToJson(AnalysisResult instance) =>
    <String, dynamic>{
      'type': _$AnalysisTypeEnumMap[instance.type]!,
      'content': instance.content,
    };

const _$AnalysisTypeEnumMap = {
  AnalysisType.transcript: 'transcript',
  AnalysisType.notesAndTodo: 'notesAndTodo',
  AnalysisType.tasks: 'tasks',
};
