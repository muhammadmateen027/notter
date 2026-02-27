import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/core/theme/theme_cubit.dart';
import 'package:notter/data/audio/repository/audio_repository_impl.dart';
import 'package:notter/data/transcription/gemini_transcription_repository.dart'
    show GeminiAnalysisRepository;
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/recorder/view/recorder_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AudioRepository>(
          create: (context) => AudioRepositoryImpl(),
        ),
        RepositoryProvider<TranscriptionRepository>(
          create: (context) => GeminiAnalysisRepository(),
        ),
      ],
      child: BlocProvider(
        create: (context) => ThemeCubit(),
        child: const AppView(),
      ),
    );
  }
}

class AppView extends StatelessWidget {
  const AppView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return MaterialApp(
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const RecorderPage(),
        );
      },
    );
  }
}
