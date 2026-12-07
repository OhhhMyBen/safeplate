import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safeplate/main.dart';
import 'package:safeplate/state/safeplate_state.dart';
import 'package:safeplate/theme/safeplate_theme.dart';

void main() {
  testWidgets('SafePlate setup flows into Home and Food Safety Result', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(480, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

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
    await tester.tap(find.text('+1 Water'));
    await tester.pumpAndSettle();
    expect(find.text('6 / 8 glasses (1,500 ml)'), findsOneWidget);

    // Navigate to Food Safety Result
    final checkBtn = find.text("Check Dos, Don'ts & Calories");
    await tester.tap(checkBtn);
    await tester.pumpAndSettle();

    expect(find.text('Food Safety Result'), findsOneWidget);
    expect(find.text('The Dos (How to make it safer)'), findsOneWidget);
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
    state.setApiKey('AIzaSyTestKey123');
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

    // Switch back to Settings and test all 5 themes
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    for (final mode in SafePlateThemeMode.values) {
      await tester.ensureVisible(find.text(mode.label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(mode.label));
      await tester.pumpAndSettle();
      expect(state.themeMode, mode);
    }

    // Verify Text Size slider enlarges app text up to 150% without overflow
    await tester.ensureVisible(find.text('Text Size (Near-Sighted)'));
    await tester.pumpAndSettle();
    state.setTextScale(1.5);
    await tester.pumpAndSettle();
    expect(find.text('150%'), findsOneWidget);

    // Verify Safe Meal Ideas shows a selectable list first, then opens how to cook it
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Safe Breakfast'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Safe Breakfast'));
    await tester.pumpAndSettle();
    expect(find.text('Warm Rolled Oats'), findsOneWidget);
    await tester.tap(find.text('Warm Rolled Oats'));
    await tester.pumpAndSettle();
    expect(find.text('How to Cook It'), findsOneWidget);
  });

  test('First-time setup and API key persist in SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});

    final firstRunState = SafePlateState();
    await firstRunState.loadFromPreferences();
    expect(firstRunState.hasCompletedSetup, isFalse);
    expect(firstRunState.apiKey, isEmpty);

    firstRunState.setApiKey('AIzaSySavedUserKey789');
    firstRunState.completeSetup();
    await Future<void>.delayed(Duration.zero);

    final secondRunState = SafePlateState();
    await secondRunState.loadFromPreferences();
    expect(secondRunState.hasCompletedSetup, isTrue);
    expect(secondRunState.apiKey, 'AIzaSySavedUserKey789');
  });
}
