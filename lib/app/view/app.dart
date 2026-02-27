import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/core/theme/app_theme.dart';
import 'package:notter/data/audio/repository/audio_repository_impl.dart';
import 'package:notter/domain/audio/repository/audio_repository.dart';
import 'package:notter/l10n/l10n.dart';
import 'package:notter/pages/recorder/view/recorder_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<AudioRepository>(
      create: (context) => AudioRepositoryImpl(),
      child: MaterialApp(
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const RecorderPage(),
      ),
    );
  }
}
