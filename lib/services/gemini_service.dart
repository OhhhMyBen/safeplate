import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/safeplate_models.dart';

class GeminiService {
  GeminiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static String resolveModelId(String selectedModelLabel) {
    if (selectedModelLabel.toLowerCase().contains('pro')) {
      return 'gemini-2.5-pro';
    }
    return 'gemini-2.5-flash';
  }

  /// Verifies that [apiKey] is accepted by the Gemini API for [selectedModel].
  Future<bool> testApiKey({
    required String apiKey,
    required String selectedModel,
  }) async {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) return false;
    final modelId = resolveModelId(selectedModel);
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelId?key=$trimmed',
    );
    try {
      final response =
          await _client.get(uri).timeout(const Duration(seconds: 6));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Calls Gemini with Structured Outputs (`responseSchema`) to analyze a meal
  /// for overlapping health conditions and hidden triggers (sodium, oxalates,
  /// caffeine, acidity, etc.).
  Future<FoodSafetyGuide> analyzeFood({
    required String apiKey,
    required String selectedModel,
    required int age,
    required List<String> activeConditions,
    required VeggiePreference veggiePreference,
    required String location,
    required String dishName,
    required String sideDish,
    required String details,
    required String portionLabel,
    String responseLanguage = 'Simple English',
  }) async {
    final modelId = resolveModelId(selectedModel);
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelId:generateContent?key=${apiKey.trim()}',
    );

    final combinedDish =
        sideDish.trim().isEmpty ? dishName.trim() : '${dishName.trim()} & ${sideDish.trim()}';
    final condList =
        activeConditions.isEmpty ? ['General Wellness'] : activeConditions;

    final prompt = '''
You are SafePlate, a practical personal food-safety assistant.
Analyze the following meal for a user with these overlapping conditions: ${condList.join(', ')}.

Response Language & Tone: $responseLanguage
- If "Simple English": use clear, warm, everyday English without medical jargon.
- If "Taglish (Warm & Simple)": use a warm, natural Filipino-English mix (Taglish) that feels friendly and easy to understand.
- If "Tagalog": write all advice, dos, donts, smartSwap description, safePortionTip, and cookingSteps in clear, natural Tagalog.

User Profile:
- Age: $age
- Vegetable Preference: ${veggiePreference.dropdownLabel}
- Location: $location

Meal to Analyze:
- Dish: $dishName
- Side Dish / Drink: ${sideDish.trim().isEmpty ? 'None' : sideDish.trim()}
- Extra Details: ${details.trim().isEmpty ? 'None' : details.trim()}
- Portion Size: $portionLabel

Instructions:
1. STRICT-CONSTRAINT MULTI-CONDITION RULE: Evaluate the meal against EACH active condition separately (${condList.join(', ')}). If a dish is safe for one condition (e.g., Acidic / GERD) but triggers another (e.g., high sodium for High Blood Pressure or Kidney Stones), the overall "verdict" MUST be the strictest verdict among all active conditions (avoid > moderation > safe). Never average conflicting conditions to "safe".
2. EXPLICIT CONDITION ATTRIBUTION: In every "donts" item, set "conditionTag" to a concise tag naming the trigger and condition (e.g., "High Acid • GERD", "High Sodium • High Blood Pressure", "High Oxalate • Kidney Stones", "Bladder Irritant • UTI") and "text" to the clear actionable warning.
3. Catch HIDDEN triggers across ALL active conditions simultaneously (e.g., soy sauce, patis, bagoong, canned meats, instant noodles for High Blood Pressure/Kidney Stones; oxalates/purines for Kidney Stones; caffeine/citrus/carbonation for UTI; acidity/grease/spice/coffee for Acidic / GERD).
4. QUICK ITEM DETECTION: Set "isQuickItem" to true and provide a concise "safePortionTip" (e.g., "1–2 small ripe slices after a meal" or "1 chilled glass without added sugar") whenever the user enters a standalone fruit, drink, or ready-to-eat snack (e.g., mangga, saging, pinya, pakwan, papaya, buko, dalandan, pandesal, biscuits, kakanin, chicharon, kape) rather than a cooked dish. For cooked dishes, set "isQuickItem" to false and "safePortionTip" to "" (or a brief serving note).
5. Respect the user's vegetable preference (${veggiePreference.dropdownLabel}) and local availability in $location when suggesting the Local Smart Swap, ingredients, and cooking steps.
6. Provide 2-3 practical "dos", 2-3 specific "donts", a "smartSwap" locally available in $location, 4-6 "ingredients" with measurements, and 6 complete step-by-step "cookingSteps" (numbered "1. ...")—for quick items, keep ingredients/cookingSteps brief (e.g., washing, slicing, or safe pairing steps).
''';

    final body = {
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'responseSchema': _foodAnalysisSchema,
      },
    };

    final response = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Gemini API error (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Gemini returned no candidates');
    }
    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List?;
    final rawText = parts?.first['text'] as String?;
    if (rawText == null || rawText.trim().isEmpty) {
      throw Exception('Gemini returned empty structured output');
    }

    final jsonMap = jsonDecode(rawText) as Map<String, dynamic>;
    final verdictStr = (jsonMap['verdict'] as String? ?? 'moderation').toLowerCase();
    final verdict = SafetyVerdict.values.firstWhere(
      (v) => v.name == verdictStr,
      orElse: () => SafetyVerdict.moderation,
    );

    final dos = (jsonMap['dos'] as List? ?? const [])
        .map((e) => FoodTipItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final donts = (jsonMap['donts'] as List? ?? const [])
        .map((e) => FoodDontItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final smartSwap = LocalSmartSwap.fromJson(
      Map<String, dynamic>.from(jsonMap['smartSwap'] as Map? ?? const {}),
    );
    final ingredients =
        List<String>.from(jsonMap['ingredients'] as List? ?? const []);
    final cookingSteps =
        List<String>.from(jsonMap['cookingSteps'] as List? ?? const []);
    final calories = (jsonMap['caloriesKcal'] as num?)?.round() ?? 400;
    final isQuickItem = (jsonMap['isQuickItem'] as bool?) ?? false;
    final safePortionTip = (jsonMap['safePortionTip'] as String?)?.trim() ?? '';

    return FoodSafetyGuide(
      id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
      dishTitle: (jsonMap['detectedDishTitle'] as String?)?.trim().isNotEmpty == true
          ? (jsonMap['detectedDishTitle'] as String).trim()
          : combinedDish,
      verdict: verdict,
      caloriesKcal: calories,
      portionLabel: portionLabel,
      conditions: activeConditions.map((c) {
        return c.startsWith('Acidic') ? 'Acidic' : c;
      }).toList(),
      dateLabel: 'Today',
      dos: dos,
      donts: donts,
      smartSwap: smartSwap,
      ingredients: ingredients,
      cookingSteps: cookingSteps,
      isQuickItem: isQuickItem,
      safePortionTip: safePortionTip,
    );
  }

  /// Multimodal Gemini analysis for a photographed nutrition label,
  /// packaged food, restaurant menu, or street-food stall.
  Future<FoodSafetyGuide> analyzeImage({
    required String apiKey,
    required String selectedModel,
    required int age,
    required List<String> activeConditions,
    required VeggiePreference veggiePreference,
    required String location,
    required Uint8List imageBytes,
    required String mimeType,
    required String portionLabel,
    String fallbackTitle = 'Scanned Label / Menu',
    String responseLanguage = 'Simple English',
  }) async {
    final modelId = resolveModelId(selectedModel);
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelId:generateContent?key=${apiKey.trim()}',
    );

    final condList =
        activeConditions.isEmpty ? ['General Wellness'] : activeConditions;

    final prompt = '''
You are SafePlate, a practical personal food-safety assistant helping a user (who may be near-sighted) read this photo of a food item, packaged nutrition/ingredients label, restaurant menu, or street-food stall.

Response Language & Tone: $responseLanguage (write all user-facing fields—dos, donts, smartSwap, safePortionTip, cookingSteps—in this language and warm, simple tone).

User Profile:
- Age: $age
- Active Health Conditions: ${condList.join(', ')}
- Vegetable Preference: ${veggiePreference.dropdownLabel}
- Location: $location
- Portion Size: $portionLabel

Instructions:
1. Identify the food product, dish, or menu item in "detectedDishTitle" and read any visible ingredients, sodium, sugar, caffeine, or nutrition facts.
2. STRICT-CONSTRAINT MULTI-CONDITION RULE: Evaluate against EACH active condition separately (${condList.join(', ')}). If safe for one condition but triggers another (e.g., high sodium for High Blood Pressure or Kidney Stones), the overall "verdict" MUST be the strictest verdict (avoid > moderation > safe).
3. EXPLICIT CONDITION ATTRIBUTION: In every "donts" item, set "conditionTag" to a concise tag naming the trigger and condition (e.g., "High Acid • GERD", "High Sodium • High Blood Pressure", "High Oxalate • Kidney Stones", "Bladder Irritant • UTI") and "text" to the clear actionable warning.
4. If the photographed item is a standalone fruit, drink, or ready-to-eat snack, set "isQuickItem" to true and fill "safePortionTip"; otherwise set "isQuickItem" to false.
5. Suggest a "smartSwap" locally available in $location respecting ${veggiePreference.dropdownLabel}, list key "ingredients", and provide 6 clear step-by-step "cookingSteps" (or safe preparation steps if it is a packaged/ready-to-eat item).
''';

    final body = {
      'contents': [
        {
          'parts': [
            {'text': prompt},
            {
              'inlineData': {
                'mimeType': mimeType,
                'data': base64Encode(imageBytes),
              },
            },
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'responseSchema': _foodAnalysisSchema,
      },
    };

    final response = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      throw Exception('Gemini API error (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Gemini returned no candidates');
    }
    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List?;
    final rawText = parts?.first['text'] as String?;
    if (rawText == null || rawText.trim().isEmpty) {
      throw Exception('Gemini returned empty structured output');
    }

    final jsonMap = jsonDecode(rawText) as Map<String, dynamic>;
    final verdictStr =
        (jsonMap['verdict'] as String? ?? 'moderation').toLowerCase();
    final verdict = SafetyVerdict.values.firstWhere(
      (v) => v.name == verdictStr,
      orElse: () => SafetyVerdict.moderation,
    );

    final dos = (jsonMap['dos'] as List? ?? const [])
        .map((e) => FoodTipItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final donts = (jsonMap['donts'] as List? ?? const [])
        .map((e) => FoodDontItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final smartSwap = LocalSmartSwap.fromJson(
      Map<String, dynamic>.from(jsonMap['smartSwap'] as Map? ?? const {}),
    );
    final ingredients =
        List<String>.from(jsonMap['ingredients'] as List? ?? const []);
    final cookingSteps =
        List<String>.from(jsonMap['cookingSteps'] as List? ?? const []);
    final calories = (jsonMap['caloriesKcal'] as num?)?.round() ?? 350;
    final detectedTitle = (jsonMap['detectedDishTitle'] as String?)?.trim();
    final isQuickItem = (jsonMap['isQuickItem'] as bool?) ?? false;
    final safePortionTip = (jsonMap['safePortionTip'] as String?)?.trim() ?? '';

    return FoodSafetyGuide(
      id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
      dishTitle: (detectedTitle != null && detectedTitle.isNotEmpty)
          ? detectedTitle
          : fallbackTitle,
      verdict: verdict,
      caloriesKcal: calories,
      portionLabel: portionLabel,
      conditions: activeConditions.map((c) {
        return c.startsWith('Acidic') ? 'Acidic' : c;
      }).toList(),
      dateLabel: 'Today',
      dos: dos,
      donts: donts,
      smartSwap: smartSwap,
      ingredients: ingredients,
      cookingSteps: cookingSteps,
      isQuickItem: isQuickItem,
      safePortionTip: safePortionTip,
    );
  }

  /// Calls Gemini with Structured Outputs (`responseSchema`) to build a safe
  /// recipe from the user's available kitchen ingredients.
  Future<KitchenRecipeResult> generateKitchenRecipe({
    required String apiKey,
    required String selectedModel,
    required List<String> availableIngredients,
    required List<String> activeConditions,
    required VeggiePreference veggiePreference,
    required String location,
    String responseLanguage = 'Simple English',
  }) async {
    final modelId = resolveModelId(selectedModel);
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$modelId:generateContent?key=${apiKey.trim()}',
    );

    final condList =
        activeConditions.isEmpty ? ['General Wellness'] : activeConditions;

    final prompt = '''
Create one safe, practical home recipe using these kitchen ingredients: ${availableIngredients.join(', ')}.
Active health conditions to protect: ${condList.join(', ')}.
Vegetable preference: ${veggiePreference.dropdownLabel}.
User location: $location.
Response Language & Tone: $responseLanguage (write title, ingredients, steps, and missingItems in this language and warm, simple tone).

Return structured JSON with:
- badgeLabel: short uppercase badge (e.g. "100% CONDITION SAFE")
- caloriesLabel: estimated calories (e.g. "~420 kcal")
- title: clear dish name
- ingredients: 4-6 ingredients with measurements
- steps: 6 complete step-by-step cooking instructions ("1. ...")
- missingItems: 1-3 optional pantry/hydration items to add to a market list
''';

    final body = {
      'contents': [
        {
          'parts': [
            {'text': prompt},
          ],
        },
      ],
      'generationConfig': {
        'responseMimeType': 'application/json',
        'responseSchema': _kitchenRecipeSchema,
      },
    };

    final response = await _client
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Gemini API error (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Gemini returned no candidates');
    }
    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List?;
    final rawText = parts?.first['text'] as String?;
    if (rawText == null || rawText.trim().isEmpty) {
      throw Exception('Gemini returned empty structured output');
    }

    final jsonMap = jsonDecode(rawText) as Map<String, dynamic>;
    return KitchenRecipeResult(
      badgeLabel:
          (jsonMap['badgeLabel'] as String?) ?? '100% CONDITION SAFE',
      caloriesLabel: (jsonMap['caloriesLabel'] as String?) ?? '~400 kcal',
      title: (jsonMap['title'] as String?) ?? 'Condition-Safe Home Bowl',
      ingredients:
          List<String>.from(jsonMap['ingredients'] as List? ?? const []),
      steps: List<String>.from(jsonMap['steps'] as List? ?? const []),
      missingItems:
          List<String>.from(jsonMap['missingItems'] as List? ?? const []),
    );
  }

  static const Map<String, dynamic> _foodAnalysisSchema = {
    'type': 'OBJECT',
    'required': [
      'verdict',
      'caloriesKcal',
      'isQuickItem',
      'safePortionTip',
      'dos',
      'donts',
      'smartSwap',
      'ingredients',
      'cookingSteps',
    ],
    'properties': {
      'detectedDishTitle': {'type': 'STRING'},
      'verdict': {
        'type': 'STRING',
        'enum': ['safe', 'moderation', 'avoid'],
      },
      'caloriesKcal': {'type': 'INTEGER'},
      'isQuickItem': {'type': 'BOOLEAN'},
      'safePortionTip': {'type': 'STRING'},
      'dos': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'required': ['boldLead', 'detail'],
          'properties': {
            'boldLead': {'type': 'STRING'},
            'detail': {'type': 'STRING'},
          },
        },
      },
      'donts': {
        'type': 'ARRAY',
        'items': {
          'type': 'OBJECT',
          'required': ['text', 'conditionTag'],
          'properties': {
            'text': {'type': 'STRING'},
            'conditionTag': {'type': 'STRING'},
          },
        },
      },
      'smartSwap': {
        'type': 'OBJECT',
        'required': ['savingsLabel', 'title', 'description', 'ingredients'],
        'properties': {
          'savingsLabel': {'type': 'STRING'},
          'title': {'type': 'STRING'},
          'description': {'type': 'STRING'},
          'ingredients': {
            'type': 'ARRAY',
            'items': {'type': 'STRING'},
          },
        },
      },
      'ingredients': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'},
      },
      'cookingSteps': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'},
      },
    },
  };

  static const Map<String, dynamic> _kitchenRecipeSchema = {
    'type': 'OBJECT',
    'required': [
      'badgeLabel',
      'caloriesLabel',
      'title',
      'ingredients',
      'steps',
      'missingItems',
    ],
    'properties': {
      'badgeLabel': {'type': 'STRING'},
      'caloriesLabel': {'type': 'STRING'},
      'title': {'type': 'STRING'},
      'ingredients': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'},
      },
      'steps': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'},
      },
      'missingItems': {
        'type': 'ARRAY',
        'items': {'type': 'STRING'},
      },
    },
  };
}
