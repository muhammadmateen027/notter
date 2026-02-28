import 'package:flutter/widgets.dart';
import 'package:notter/domain/transcription/transcription_repository.dart';
import 'package:notter/l10n/gen/app_localizations.dart';

export 'package:notter/l10n/gen/app_localizations.dart';

/// Extension to easily access localizations from [BuildContext].
extension AppLocalizationsX on BuildContext {
  /// Returns the [AppLocalizations] instance for this context.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// Extension to easily access localized strings for [AnalysisType].
extension AnalysisTypeX on AnalysisType {
  /// Returns the localized label for this [AnalysisType].
  String label(BuildContext context) {
    final l10n = context.l10n;
    switch (this) {
      case AnalysisType.transcript:
        return l10n.analysisTypeTranscriptLabel;
      case AnalysisType.notesAndTodo:
        return l10n.analysisTypeNotesAndTodoLabel;
      case AnalysisType.tasks:
        return l10n.analysisTypeTasksLabel;
    }
  }

  /// Returns the localized description for this [AnalysisType].
  String description(BuildContext context) {
    final l10n = context.l10n;
    switch (this) {
      case AnalysisType.transcript:
        return l10n.analysisTypeTranscriptDescription;
      case AnalysisType.notesAndTodo:
        return l10n.analysisTypeNotesAndTodoDescription;
      case AnalysisType.tasks:
        return l10n.analysisTypeTasksDescription;
    }
  }
}
