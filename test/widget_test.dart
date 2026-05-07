import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('shows mood journal onboarding', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => MoodJournalState(),
        child: const MoodJournalApp(),
      ),
    );

    expect(find.text('Luma Mood'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Begin journaling'));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Quick check-in'), findsOneWidget);
  });
}
