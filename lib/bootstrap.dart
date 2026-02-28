import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:notter/core/services/background_recording_service.dart';

/// [BlocObserver] that logs bloc changes and errors.
class AppBlocObserver extends BlocObserver {
  /// Creates a new instance of [AppBlocObserver].
  const AppBlocObserver();

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    log('onChange(${bloc.runtimeType}, $change)');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    log('onError(${bloc.runtimeType}, $error, $stackTrace)');
    super.onError(bloc, error, stackTrace);
  }
}

/// Bootstraps the application by setting up logging and observer.
Future<void> bootstrap(FutureOr<Widget> Function() builder) async {
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };

  Bloc.observer = const AppBlocObserver();

  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();

  final hasKey =
      dotenv.env['GEMINI_API_KEY'] != null &&
      dotenv.env['GEMINI_API_KEY']!.isNotEmpty;
  log('GEMINI_API_KEY loaded: ${hasKey ? "YES" : "NO"}');

  await BackgroundRecordingService.initialize();

  runApp(await builder());
}
