import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/data/audio/datasource/audio_local_datasource.dart';
import 'package:notter/data/audio/repository/audio_repository_impl.dart';
import 'package:notter/pages/recorder/bloc/recorder_bloc.dart';

class RecorderPage extends StatelessWidget {
  const RecorderPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RecorderBloc(
        // Quick DI for now, should be using injected repository
        audioRepository: AudioRepositoryImpl(
          dataSource: AudioLocalDataSource(),
        ),
      ),
      child: const RecorderView(),
    );
  }
}

class RecorderView extends StatelessWidget {
  const RecorderView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audio Recorder')),
      body: Center(
        child: BlocConsumer<RecorderBloc, RecorderState>(
          listener: (context, state) {
            if (state.status == RecorderStatus.failure) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(state.errorMessage ?? 'Error')),
                );
            } else if (state.status == RecorderStatus.success) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      'Recorded saved: ${state.lastRecording?.filePath}',
                    ),
                  ),
                );
            }
          },
          builder: (context, state) {
            final isRecording = state.status == RecorderStatus.recording;

            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isRecording) ...[
                  const Text(
                    'Recording...',
                    style: TextStyle(color: Colors.red, fontSize: 24),
                  ),
                  const SizedBox(height: 16),
                ],
                ElevatedButton(
                  onPressed: () {
                    if (isRecording) {
                      context.read<RecorderBloc>().add(RecorderStopped());
                    } else {
                      context.read<RecorderBloc>().add(RecorderStarted());
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isRecording ? Colors.red : Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 16,
                    ),
                  ),
                  child: Text(
                    isRecording ? 'Stop Recording' : 'Start Recording',
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
