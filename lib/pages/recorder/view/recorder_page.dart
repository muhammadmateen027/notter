import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/domain/history/repository/history_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';
import 'package:notter/pages/recorder/widgets/recorder_shell.dart';

/// Main page for the recorder, which hosts the [MainShell].
class RecorderPage extends StatelessWidget {
  /// Creates a new instance of [RecorderPage].
  const RecorderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RecorderBloc(
        audioRepository: context.read<AudioRepository>(),
        transcriptionRepository: context.read<TranscriptionRepository>(),
        historyRepository: context.read<HistoryRepository>(),
      ),
      child: const MainShell(),
    );
  }
}
