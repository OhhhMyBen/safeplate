import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:safeplate/main.dart';
import 'package:safeplate/models/safeplate_models.dart';
import 'package:safeplate/screens/food_safety_result_screen.dart';
import 'package:safeplate/services/gemini_service.dart';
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
    final mockGemini = GeminiService(
      client: MockClient((request) async {
        if (request.method == 'GET') {
          return http.Response('{}', 200);
        }
        return http.Response('{}', 500);
      }),
    );
    final state = SafePlateState(
      connectivityProbe: () async => mockOnline,
      initialConnectivity: ConnectivityStatus.offline,
      geminiService: mockGemini,
    );
    await tester.pumpWidget(SafePlateApp(initialState: state));
    await tester.pumpAndSettle();

    // First-Time Setup screen is visible and gated by Medical Disclaimer
    expect(find.text('Welcome to SafePlate'), findsOneWidget);
    expect(find.text('Medical Disclaimer'), findsOneWidget);
    expect(find.text('Start Checking Food'), findsOneWidget);

    // Tapping Start Checking Food before accepting disclaimer stays on setup
    await tester.tap(find.text('Start Checking Food'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to SafePlate'), findsOneWidget);

    // Accept the Medical Disclaimer gate, then tap Start Checking Food
    final disclaimerCheckbox = find.text(
      'I understand this is general dietary guidance, not medical advice.',
    );
    await tester.ensureVisible(disclaimerCheckbox);
    await tester.pumpAndSettle();
    await tester.tap(disclaimerCheckbox);
    await tester.pumpAndSettle();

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

    // Switch mock connectivity to online, enter key, and re-test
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

  test('First-time setup and API key persist securely and migrate legacy key', () async {
    SharedPreferences.setMockInitialValues({
      'safeplate_gemini_api_key': 'AIzaSyLegacyPlainKey111',
    });
    final secureStore = SecureKeyStore();

    final firstRunState = SafePlateState(secureKeyStore: secureStore);
    await firstRunState.loadFromPreferences();
    expect(firstRunState.hasCompletedSetup, isFalse);
    // Legacy plain-text key was migrated to secure storage and removed from prefs
    expect(firstRunState.apiKey, 'AIzaSyLegacyPlainKey111');
    final prefsAfterMigration = await SharedPreferences.getInstance();
    expect(prefsAfterMigration.getString('safeplate_gemini_api_key'), isNull);

    firstRunState.setApiKey('AIzaSySavedUserKey789');
    firstRunState.completeSetup();
    await Future<void>.delayed(Duration.zero);

    final secondRunState = SafePlateState(secureKeyStore: secureStore);
    await secondRunState.loadFromPreferences();
    expect(secondRunState.hasCompletedSetup, isTrue);
    expect(secondRunState.apiKey, 'AIzaSySavedUserKey789');

    await secondRunState.clearApiKey();
    expect(secondRunState.apiKey, isEmpty);
    expect(await secureStore.read('safeplate_gemini_api_key'), isNull);
  });

  test(
    'Conditions, saved guides, market list, and daily hydration persist and reset at midnight',
    () async {
      SharedPreferences.setMockInitialValues({});
      var currentDay = DateTime(2026, 12, 8, 10, 0);

      final firstRun = SafePlateState(clock: () => currentDay);
      await firstRun.loadFromPreferences();

      // Modify conditions (remove UTI, add custom Gout)
      firstRun.removeCondition('UTI');
      firstRun.addCustomCondition('Gout');

      // Save a new food safety guide offline
      final customGuide = firstRun.analyzeFood(
        dishName: 'Steamed Tilapia',
        sideDish: 'White Rice',
      );
      firstRun.saveGuideOffline(customGuide);

      // Update market list
      firstRun.addMarketItem('Fresh ginger', category: 'Pantry Staples');
      firstRun.toggleMarketItem('m-2');

      // Add hydration on Dec 8
      firstRun.addHydration(2); // 5 -> 7
      expect(firstRun.hydrationGlasses, 7);

      await Future<void>.delayed(Duration.zero);

      // Same day restart: everything should be restored including 7 glasses
      final sameDayRestart = SafePlateState(clock: () => currentDay);
      await sameDayRestart.loadFromPreferences();
      expect(sameDayRestart.activeConditions, isNot(contains('UTI')));
      expect(sameDayRestart.activeConditions, contains('Gout'));
      expect(
        sameDayRestart.savedGuides.any((g) => g.dishTitle.contains('Tilapia')),
        isTrue,
      );
      expect(
        sameDayRestart.marketItems.any((m) => m.name == 'Fresh ginger'),
        isTrue,
      );
      expect(
        sameDayRestart.marketItems.firstWhere((m) => m.id == 'm-2').checked,
        isTrue,
      );
      expect(sameDayRestart.hydrationGlasses, 7);

      // Next day after midnight: hydration resets to 0, other data stays
      currentDay = DateTime(2026, 12, 9, 0, 5);
      final nextDayRestart = SafePlateState(clock: () => currentDay);
      await nextDayRestart.loadFromPreferences();
      expect(nextDayRestart.hydrationGlasses, 0);
      expect(nextDayRestart.activeConditions, contains('Gout'));
      expect(
        nextDayRestart.marketItems.any((m) => m.name == 'Fresh ginger'),
        isTrue,
      );
    },
  );

  test(
    'Gemini Structured Outputs parse cleanly and fall back to local rules offline',
    () async {
      final structuredResponse = {
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'text': jsonEncode({
                    'verdict': 'avoid',
                    'caloriesKcal': 510,
                    'isQuickItem': false,
                    'safePortionTip': '',
                    'dos': [
                      {
                        'boldLead': 'Request no patis or soy sauce',
                        'detail': 'to keep sodium safe for High Blood Pressure.',
                      },
                    ],
                    'donts': [
                      {
                        'text':
                            'Hidden sodium in patis & soy glaze spikes blood pressure and stresses kidneys.',
                        'conditionTag': 'High Sodium • High Blood Pressure',
                      },
                    ],
                    'smartSwap': {
                      'savingsLabel': 'LOCAL SMART SWAP • LOW SODIUM',
                      'title': 'Steamed Calamansi-Free Bangus (~340 kcal)',
                      'description': 'Naturally low sodium and gentle on GERD.',
                      'ingredients': ['Bangus fillet', 'Ginger', 'White rice'],
                    },
                    'ingredients': [
                      '180g bangus fillet',
                      '2 slices ginger',
                      '1 cup steamed white rice',
                    ],
                    'cookingSteps': [
                      '1. Prep fish and ginger.',
                      '2. Steam for 8 minutes without soy sauce or patis.',
                    ],
                  }),
                },
              ],
            },
          },
        ],
      };

      bool isOnline = true;
      final mockGemini = GeminiService(
        client: MockClient((request) async {
          return http.Response(
            jsonEncode(structuredResponse),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      final state = SafePlateState(
        connectivityProbe: () async => isOnline,
        initialConnectivity: ConnectivityStatus.online,
        geminiService: mockGemini,
      );
      state.setApiKey('AIzaSyValidTestKey123');
      state.toggleCondition('High Blood Pressure', true);

      // Online with API key -> uses Gemini Structured Outputs
      final aiGuide = await state.analyzeFoodAsync(
        dishName: 'Chicken Adobo',
        sideDish: 'Patis Dip',
      );
      expect(state.lastAnalysisUsedAi, isTrue);
      expect(aiGuide.verdict, SafetyVerdict.avoid);
      expect(aiGuide.caloriesKcal, 510);
      expect(aiGuide.donts.first.text, contains('patis'));
      expect(
        aiGuide.donts.first.conditionTag,
        'High Sodium • High Blood Pressure',
      );

      // Offline -> automatically falls back to local rule-based engine
      // Strictest-constraint check: Steamed Fish is safe for GERD, but
      // Patis + Soy Sauce triggers AVOID for High Blood Pressure!
      isOnline = false;
      await state.checkConnectivity();
      final offlineGuide = await state.analyzeFoodAsync(
        dishName: 'Steamed Fish',
        sideDish: 'Patis & Soy Sauce',
      );
      expect(state.lastAnalysisUsedAi, isFalse);
      expect(offlineGuide.verdict, SafetyVerdict.avoid);
      expect(
        offlineGuide.donts.any(
          (d) => d.conditionTag == 'High Sodium • High Blood Pressure',
        ),
        isTrue,
      );

      // High Blood Pressure has a dedicated built-in care guide
      state.selectCareCondition('High Blood Pressure');
      final hbpGuide = state.currentCareGuide;
      expect(hbpGuide, isNotNull);
      expect(
        hbpGuide!.donts.any((d) => d.text.contains('Patis')),
        isTrue,
      );
      expect(
        hbpGuide.redFlags.any((r) => r.contains('180/120 mmHg')),
        isTrue,
      );
    },
  );

  test(
    'Multimodal label/menu scanner sends inlineData and parses Structured Outputs',
    () async {
      final scanResponse = {
        'candidates': [
          {
            'content': {
              'parts': [
                {
                  'text': jsonEncode({
                    'detectedDishTitle': 'Instant Beef Noodles (Seasoning Pack)',
                    'verdict': 'avoid',
                    'caloriesKcal': 390,
                    'isQuickItem': true,
                    'safePortionTip': 'Avoid seasoning pack; boil plain noodles',
                    'dos': [
                      {
                        'boldLead': 'Discard the seasoning packet',
                        'detail': 'and boil plain noodles with fresh garlic.',
                      },
                    ],
                    'donts': [
                      {
                        'text':
                            '1,420mg sodium per pack exceeds half the daily limit in one serving.',
                        'conditionTag': 'High Sodium • High Blood Pressure',
                      },
                    ],
                    'smartSwap': {
                      'savingsLabel': 'LOCAL SMART SWAP • LOW SODIUM',
                      'title': 'Warm Arroz Caldo with Ginger (~310 kcal)',
                      'description': 'Gentle on GERD and low in sodium.',
                      'ingredients': ['White rice', 'Fresh ginger', 'Chicken'],
                    },
                    'ingredients': ['1 cup white rice', '2 slices ginger'],
                    'cookingSteps': ['1. Simmer rice and ginger in water.'],
                  }),
                },
              ],
            },
          },
        ],
      };

      bool sawInlineData = false;
      final mockGemini = GeminiService(
        client: MockClient((request) async {
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          final parts = (body['contents'] as List).first['parts'] as List;
          sawInlineData = parts.any(
            (p) => p is Map && p.containsKey('inlineData'),
          );
          return http.Response(
            jsonEncode(scanResponse),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );

      final state = SafePlateState(
        connectivityProbe: () async => true,
        initialConnectivity: ConnectivityStatus.online,
        geminiService: mockGemini,
      );
      state.setApiKey('AIzaSyValidTestKey123');

      final guide = await state.analyzeImageAsync(
        imageBytes: Uint8List.fromList([1, 2, 3, 4]),
        mimeType: 'image/jpeg',
      );

      expect(sawInlineData, isTrue);
      expect(state.lastAnalysisUsedAi, isTrue);
      expect(guide.dishTitle, 'Instant Beef Noodles (Seasoning Pack)');
      expect(guide.verdict, SafetyVerdict.avoid);
      expect(
        guide.donts.first.conditionTag,
        'High Sodium • High Blood Pressure',
      );

      // Backward compatibility: older saved guides with {boldLead, detail}
      final legacyGuide = FoodSafetyGuide.fromJson({
        'id': 'legacy-1',
        'dishTitle': 'Legacy Saved Dish',
        'verdict': 'moderation',
        'caloriesKcal': 400,
        'portionLabel': '1 Regular Meal',
        'conditions': ['Acidic'],
        'dateLabel': 'Dec 1',
        'dos': [
          {'boldLead': 'Eat plain rice', 'detail': 'to buffer acidity.'},
        ],
        'donts': [
          {
            'boldLead': '[Acidic / GERD] Skip iced coffee',
            'detail': '— triggers reflux.',
          },
        ],
        'smartSwap': {
          'savingsLabel': 'SWAP',
          'title': 'Steamed Rice',
          'description': 'Gentle.',
          'ingredients': ['Rice'],
        },
        'ingredients': ['Rice'],
        'cookingSteps': ['1. Steam rice.'],
      });
      expect(legacyGuide.donts.first.conditionTag, 'High Acid • GERD');
      expect(
        legacyGuide.donts.first.text,
        '[Acidic / GERD] Skip iced coffee — triggers reflux.',
      );
    },
  );

  test(
    'Offline Filipino fruits, snacks, and dishes detect isQuickItem and safePortionTip',
    () {
      final state = SafePlateState(
        connectivityProbe: () async => false,
        initialConnectivity: ConnectivityStatus.offline,
      );
      state.toggleCondition('High Blood Pressure', true);

      // Quick item: Hilaw na Mangga with Bagoong -> AVOID + isQuickItem
      final greenMango = state.analyzeFood(
        dishName: 'Hilaw na Mangga',
        sideDish: 'Bagoong',
      );
      expect(greenMango.isQuickItem, isTrue);
      expect(greenMango.safePortionTip, isNotEmpty);
      expect(greenMango.verdict, SafetyVerdict.avoid);

      // Quick item: Saging na Saba -> SAFE + isQuickItem
      final saba = state.analyzeFood(dishName: 'Saging na Saba');
      expect(saba.isQuickItem, isTrue);
      expect(saba.verdict, SafetyVerdict.safe);
      expect(saba.safePortionTip, contains('saba'));

      // Quick item: Chicharon -> AVOID + isQuickItem
      final chicharon = state.analyzeFood(dishName: 'Chicharon');
      expect(chicharon.isQuickItem, isTrue);
      expect(chicharon.verdict, SafetyVerdict.avoid);

      // Cooked Filipino dish: Chicken Adobo -> isQuickItem == false
      final adobo = state.analyzeFood(dishName: 'Chicken Adobo');
      expect(adobo.isQuickItem, isFalse);
      expect(adobo.verdict, SafetyVerdict.moderation);
      expect(
        adobo.donts.any(
          (d) => d.conditionTag == 'High Sodium • High Blood Pressure',
        ),
        isTrue,
      );
    },
  );

  testWidgets(
    'Quick Fruit / Snack Check hides Ingredients and How to Cook It and shows SAFE PORTION TIP',
    (WidgetTester tester) async {
      final state = SafePlateState(
        connectivityProbe: () async => false,
        initialConnectivity: ConnectivityStatus.offline,
      );
      final quickGuide = state.analyzeFood(dishName: 'Saging na Saba');

      await tester.pumpWidget(
        MaterialApp(
          theme: SafePlateTheme.fromMode(SafePlateThemeMode.emeraldLight),
          home: FoodSafetyResultScreen(
            state: state,
            initialGuide: quickGuide,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Quick Fruit / Snack Check'), findsOneWidget);
      expect(find.text('SAFE PORTION TIP'), findsOneWidget);
      expect(find.text('1 medium ripe Lakatan or 1 boiled saba'), findsOneWidget);
      expect(find.text('High Fat • GERD'), findsOneWidget);
      expect(find.text('Ingredients'), findsNothing);
      expect(find.text('How to Cook It'), findsNothing);
    },
  );

  test(
    'Response language persists in SharedPreferences and localizes generated output',
    () async {
      SharedPreferences.setMockInitialValues({});

      final firstRun = SafePlateState(
        connectivityProbe: () async => false,
        initialConnectivity: ConnectivityStatus.offline,
      );
      await firstRun.loadFromPreferences();
      expect(firstRun.responseLanguage, 'Simple English');

      firstRun.setResponseLanguage('Tagalog');
      expect(firstRun.isTagalogUi, isTrue);
      expect(firstRun.uiText('Home', 'Tahanan'), 'Tahanan');

      final tlGuide = firstRun.analyzeFood(dishName: 'Pork Adobo');
      expect(
        tlGuide.donts.any((d) => d.text.contains('Iwasan') || d.text.contains('Mataas')),
        isTrue,
      );

      await Future<void>.delayed(Duration.zero);

      final secondRun = SafePlateState();
      await secondRun.loadFromPreferences();
      expect(secondRun.responseLanguage, 'Tagalog');
      expect(secondRun.isTagalogUi, isTrue);
    },
  );
}
