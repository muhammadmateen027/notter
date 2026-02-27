// ignore_for_file: prefer_const_constructors

import 'package:flutter_test/flutter_test.dart';
import 'package:notter/app/app.dart';
import 'package:notter/pages/recorder/view/recorder_page.dart';

void main() {
  group('App', () {
    testWidgets('renders RecorderPage', (tester) async {
      await tester.pumpWidget(const App());
      expect(find.byType(RecorderPage), findsOneWidget);
    });
  });
}
