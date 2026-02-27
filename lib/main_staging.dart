import 'package:notter/app/app.dart';
import 'package:notter/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
