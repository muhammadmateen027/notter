import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/app/app_environment.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/core/theme/theme_cubit.dart';
import 'package:notter/data/audio/repository/audio_repository_impl.dart';
import 'package:notter/data/history/data_sources/drift_history_data_source.dart';
import 'package:notter/data/history/database/app_database.dart';
import 'package:notter/data/history/repository/history_repository_impl.dart';
import 'package:notter/data/transcription/cactus_transcription_repository.dart';
import 'package:notter/data/transcription/composite_transcription_repository.dart';
import 'package:notter/data/transcription/gemini_transcription_repository.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/domain/history/repository/history_repository.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/recorder/view/recorder_page.dart';

/// The root widget of the Notter application.
class App extends StatelessWidget {
  /// Creates a new instance of [App].
  const App({required this.environment, super.key});

  /// The environment the app is running in.
  final AppEnvironment environment;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppEnvironment>(
          create: (context) => environment,
        ),
        RepositoryProvider<AudioRepository>(
          create: (context) => AudioRepositoryImpl(),
        ),
        RepositoryProvider<TranscriptionRepository>(
          create: (context) => CompositeTranscriptionRepository(
            cactusRepository: CactusTranscriptionRepository(
              modelPath:
                  '/Users/muhammadmateen/apps/cactus/weights/whisper-small',
            ),
            geminiRepository: GeminiAnalysisRepository(),
          ),
        ),
        RepositoryProvider<HistoryRepository>(
          create: (context) {
            final db = AppDatabase();
            final dataSource = DriftHistoryDataSource(db);
            return HistoryRepositoryImpl(dataSource);
          },
        ),
      ],
      child: BlocProvider(
        create: (context) => ThemeCubit(),
        child: const AppView(),
      ),
    );
  }
}

/// The internal view of the [App] widget, which setups the [MaterialApp].
class AppView extends StatelessWidget {
  /// Creates a new instance of [AppView].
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
