import 'package:flutter_test/flutter_test.dart';
import 'package:notter/app/app.dart';
import 'package:notter/pages/recorder/view/recorder_page.dart';

void main() {
  group('App', () {
    testWidgets('renders RecorderPage', (tester) async {
      await tester.pumpWidget(
        const App(environment: AppEnvironment.production),
      );
      expect(find.byType(RecorderPage), findsOneWidget);
    });
  });
}
