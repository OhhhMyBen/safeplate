import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeplate/main.dart';
import 'package:safeplate/state/safeplate_state.dart';

void main() {
  testWidgets('SafePlate setup flows into Home and Food Safety Result', (
    WidgetTester tester,
  ) async {
    bool mockOnline = false;
    final state = SafePlateState(
      connectivityProbe: () async => mockOnline,
      initialConnectivity: ConnectivityStatus.offline,
    );
    await tester.pumpWidget(SafePlateApp(initialState: state));
    await tester.pumpAndSettle();

    // First-Time Setup screen is visible
    expect(find.text('Welcome to SafePlate'), findsOneWidget);
    expect(find.text('Start Checking Food'), findsOneWidget);

    // Tap Start Checking Food to enter MainShell (Home)
    await tester.tap(find.text('Start Checking Food'));
    await tester.pumpAndSettle();

    expect(find.text('What do you want to eat?'), findsOneWidget);
    expect(find.text('5 / 8 glasses (1,250 ml)'), findsOneWidget);

    // Tap +1 Water to increment hydration
    await tester.ensureVisible(find.text('+1 Water'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+1 Water'));
    await tester.pumpAndSettle();
    expect(find.text('6 / 8 glasses (1,500 ml)'), findsOneWidget);

    // Navigate to Food Safety Result
    final checkBtn = find.text("Check Dos, Don'ts & Calories");
    await tester.ensureVisible(checkBtn);
    await tester.pumpAndSettle();
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    expect(find.text('Food Safety Result'), findsOneWidget);
    expect(find.text('The Dos (How to make it safer)'), findsOneWidget);
    expect(find.text('Ingredients & How to Cook It'), findsOneWidget);
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('How to Cook It'), findsOneWidget);
    expect(find.text('Save Guide Offline'), findsOneWidget);

    // Navigate back and switch bottom tabs
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Condition Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Condition Care Guide'), findsOneWidget);
    expect(find.text('When to See a Doctor Immediately'), findsOneWidget);

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Guides'), findsOneWidget);
    expect(find.text('Grilled Chicken & Rice'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Settings'), findsOneWidget);
    expect(find.text('Gemini API Configuration'), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);

    // Switch mock connectivity to online and re-test
    mockOnline = true;
    await tester.ensureVisible(find.text('Test Key'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test Key'));
    await tester.pumpAndSettle();
    expect(find.text('Online'), findsOneWidget);

    // Slide to delete an active condition (no checkbox)
    expect(find.text('UTI'), findsOneWidget);
    await tester.ensureVisible(find.text('UTI'));
    await tester.pumpAndSettle();
    await tester.drag(find.text('UTI'), const Offset(-400, 0));
    await tester.pumpAndSettle();
    expect(find.text('UTI'), findsNothing);

    // Verify Condition Care Guide no longer shows deleted UTI
    await tester.tap(find.text('Condition Guide'));
    await tester.pumpAndSettle();
    expect(find.text('UTI'), findsNothing);
    expect(find.text('Acidic / GERD'), findsOneWidget);
  });
}
