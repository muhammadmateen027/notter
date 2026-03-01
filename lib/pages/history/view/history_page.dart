import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:notter/domain/history/repository/history_repository.dart';
import 'package:notter/pages/history/bloc/history_bloc.dart';
import 'package:notter/pages/history/widgets/history_view.dart';

/// Page that displays a list of past audio recordings and their analyses.
class HistoryPage extends StatelessWidget {
  /// Creates a new instance of [HistoryPage].
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => HistoryBloc(
        historyRepository: context.read<HistoryRepository>(),
      )..add(const HistoryLoadRequested()),
      child: const HistoryView(),
    );
  }
}
