import 'package:notter/app/app.dart';
import 'package:notter/bootstrap.dart';

/// Main entry point for development environment.
Future<void> main() async {
  await bootstrap(() => const App(environment: AppEnvironment.development));
}
