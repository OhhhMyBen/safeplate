import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/safeplate_models.dart';
import '../services/connectivity_probe.dart';
import '../services/gemini_service.dart';
import '../theme/safeplate_theme.dart';

enum ConnectivityStatus { checking, online, offline }

/// Wrapper around [FlutterSecureStorage] with a safe in-memory fallback for
/// widget tests or platforms where the secure storage plugin is unavailable.
class SecureKeyStore {
  SecureKeyStore({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  final Map<String, String> _memoryFallback = {};

  Future<String?> read(String key) async {
    try {
      final val = await _storage.read(key: key);
      if (val != null) {
        _memoryFallback[key] = val;
        return val;
      }
      return _memoryFallback[key];
    } catch (_) {
      return _memoryFallback[key];
    }
  }

  Future<void> write(String key, String value) async {
    _memoryFallback[key] = value;
    try {
      await _storage.write(key: key, value: value);
    } catch (_) {
      // Safe in-memory fallback when secure storage plugin is unavailable.
    }
  }

  Future<void> delete(String key) async {
    _memoryFallback.remove(key);
    try {
      await _storage.delete(key: key);
    } catch (_) {
      // Safe in-memory fallback when secure storage plugin is unavailable.
    }
  }
}

class SafePlateState extends ChangeNotifier {
  SafePlateState({
    Future<bool> Function()? connectivityProbe,
    ConnectivityStatus initialConnectivity = ConnectivityStatus.checking,
    DateTime Function()? clock,
    GeminiService? geminiService,
    SecureKeyStore? secureKeyStore,
  })  : _connectivityProbe =
            connectivityProbe ?? (() => probeInternetConnection()),
        _connectivityStatus = initialConnectivity,
        _clock = clock ?? DateTime.now,
        _geminiService = geminiService ?? GeminiService(),
        _secureKeyStore = secureKeyStore ?? SecureKeyStore();

  final Future<bool> Function() _connectivityProbe;
  final DateTime Function() _clock;
  final GeminiService _geminiService;
  final SecureKeyStore _secureKeyStore;
  ConnectivityStatus _connectivityStatus;
  bool _isCheckingConnectivity = false;
  bool _isAnalyzing = false;
  bool _lastAnalysisUsedAi = false;

  // Onboarding & Navigation & Theme & Language
  bool _hasCompletedSetup = false;
  int _selectedTabIndex = 0;
  SafePlateThemeMode _themeMode = SafePlateThemeMode.emeraldLight;
  double _textScale = 1.0;
  String _responseLanguage = 'Simple English';

  static const List<String> responseLanguages = [
    'Simple English',
    'Taglish (Warm & Simple)',
    'Tagalog',
  ];

  static const String _keyHasCompletedSetup = 'safeplate_has_completed_setup';
  static const String _keyApiKey = 'safeplate_gemini_api_key';
  static const String _keyAge = 'safeplate_user_age';
  static const String _keyLocation = 'safeplate_user_location';
  static const String _keyVeggiePreference = 'safeplate_veggie_preference';
  static const String _keyThemeMode = 'safeplate_theme_mode';
  static const String _keyTextScale = 'safeplate_text_scale';
  static const String _keyResponseLanguage = 'safeplate_response_language';
  static const String _keyConditions = 'safeplate_conditions_json';
  static const String _keySavedGuides = 'safeplate_saved_guides_json';
  static const String _keyHydrationGlasses = 'safeplate_hydration_glasses';
  static const String _keyHydrationDate = 'safeplate_hydration_date';
  static const String _keyMarketItems = 'safeplate_market_items_json';
  static const String _keyKitchenIngredients = 'safeplate_kitchen_ingredients';
  static const String _keySelectedModel = 'safeplate_selected_model';

  // Profile & Preferences
  int _age = 23;
  final Map<String, bool> _conditions = {
    'Acidic / GERD': true,
    'UTI': true,
    'Kidney Stones': false,
    'High Blood Pressure': false,
  };
  VeggiePreference _veggiePreference = VeggiePreference.noVeggies;
  String _location = 'Virac, Catanduanes, Philippines';
  String _apiKey = '';
  String _selectedModel = 'Gemini 2.5 Flash (Fast & Free-Tier Friendly)';

  // Hydration
  int _hydrationGlasses = 5;
  String _hydrationDate = '';
  final int _hydrationTarget = 8;

  String _todayDateKey() {
    final now = _clock();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  // Home Food Check Inputs
  PortionSize _selectedPortion = PortionSize.regularMeal;

  // Saved Guides Library
  final List<FoodSafetyGuide> _savedGuides = [
    const FoodSafetyGuide(
      id: 'guide-1',
      dishTitle: 'Grilled Chicken & Rice',
      verdict: SafetyVerdict.safe,
      caloriesKcal: 370,
      portionLabel: '1 Regular Meal',
      conditions: ['Acidic', 'UTI'],
      dateLabel: 'Today',
      isBookmarked: true,
      dos: [
        FoodTipItem(
          boldLead: 'Keep skinless breast',
          detail: 'lean protein digests smoothly without triggering acid reflux.',
        ),
        FoodTipItem(
          boldLead: 'Pair with plain steamed rice',
          detail: 'acts as a gentle buffer for stomach acidity.',
        ),
        FoodTipItem(
          boldLead: 'Drink 1 glass of plain water',
          detail: 'supports urinary tract flushing alongside your meal.',
        ),
      ],
      donts: [
        FoodDontItem(
          text:
              'Skip calamansi or chili soy dip — citrus and capsaicin irritate both stomach lining and bladder.',
          conditionTag: 'High Acid • GERD',
        ),
      ],
      smartSwap: LocalSmartSwap(
        savingsLabel: 'LOCAL SMART SWAP • ALREADY OPTIMAL',
        title: 'Grilled Garlic Chicken Breast with Steamed Rice (~370 kcal)',
        description:
            'Easy to find or cook locally in Virac, zero vegetables included, gentle on stomach acidity and urinary tract.',
        ingredients: [
          'Chicken breast',
          'Garlic',
          'Steamed white rice',
          'Calamansi-free soy glaze',
        ],
      ),
      ingredients: [
        '180g skinless chicken breast',
        '2 cloves crushed garlic',
        '1 cup steamed white rice',
        '1 tsp mild soy glaze (no calamansi)',
        'Pinch of sea salt',
      ],
      cookingSteps: [
        '1. Prep & Trim: Pat 180g skinless chicken breast dry with a clean paper towel and trim off any remaining fat.',
        '2. Season Gently: Rub evenly with 2 cloves crushed garlic, 1 tsp calamansi-free soy glaze, and a light pinch of sea salt. Let rest 5 minutes.',
        '3. Heat Pan: Warm a non-stick skillet or grill pan over medium heat and add 1 tbsp water (skip heavy cooking oil).',
        '4. Cook Chicken: Sear chicken for 5–6 minutes on the first side without moving it, then flip and cook another 5–6 minutes until the center is opaque and no longer pink.',
        '5. Rest & Slice: Transfer chicken to a clean plate and let rest 3 minutes before slicing into strips so juices stay locked in.',
        '6. Plate & Serve: Serve over 1 cup warm steamed white rice alongside a glass of plain drinking water.',
      ],
    ),
    const FoodSafetyGuide(
      id: 'guide-2',
      dishTitle: 'Spicy Fried Chicken & Iced Coffee',
      verdict: SafetyVerdict.moderation,
      caloriesKcal: 680,
      portionLabel: '1 Regular Meal',
      conditions: ['Acidic', 'UTI'],
      dateLabel: 'Yesterday',
      isBookmarked: false,
      dos: [
        FoodTipItem(
          boldLead: 'Remove crispy skin',
          detail:
              'to cut excess grease and slow stomach acid buildup.',
        ),
        FoodTipItem(
          boldLead: 'Pair with plain steamed rice',
          detail: 'to buffer acidity and keep the meal gentle.',
        ),
        FoodTipItem(
          boldLead: 'Drink 1 glass of plain water',
          detail: 'before eating to support urinary tract hydration.',
        ),
      ],
      donts: [
        FoodDontItem(
          text:
              'Skip iced coffee — caffeine irritates the bladder & triggers acid reflux.',
          conditionTag: 'Bladder Irritant • UTI',
        ),
        FoodDontItem(
          text:
              'Avoid spicy chili coating — capsaicin directly aggravates GERD lining.',
          conditionTag: 'High Acid • GERD',
        ),
        FoodDontItem(
          text:
              'Limit salty gravy — high sodium increases urinary irritation.',
          conditionTag: 'High Sodium • UTI',
        ),
      ],
      smartSwap: LocalSmartSwap(
        savingsLabel: 'LOCAL SMART SWAP • SAVES ~310 KCAL',
        title: 'Grilled Garlic Chicken Breast with Steamed Rice (~370 kcal)',
        description:
            'Easy to find or cook locally in Virac, zero vegetables included, gentle on stomach acidity and urinary tract.',
        ingredients: [
          'Chicken breast',
          'Garlic',
          'Steamed white rice',
          'Calamansi-free soy glaze',
        ],
      ),
      ingredients: [
        '180g skinless chicken breast',
        '2 cloves garlic, minced',
        '1 cup plain steamed white rice',
        '1 tbsp water for pan-steaming',
        '1 glass plain drinking water',
      ],
      cookingSteps: [
        '1. Prep & Trim: Remove all crispy skin, breading, and visible fat from 180g chicken breast, then pat dry.',
        '2. Mild Seasoning: Rub chicken with 2 cloves minced garlic and a pinch of sea salt—skip chili powder, pepper, and vinegar.',
        '3. Set Up Pan-Steaming: Place a skillet over medium-low heat and add 1 tbsp water to prevent sticking without deep-frying.',
        '4. Cook Gently: Place chicken in the pan, cover with a lid, and steam-sear for 4 minutes per side (8 minutes total) until cooked through and tender.',
        '5. Prepare Rice: Fluff 1 cup plain steamed white rice into a bowl to help buffer stomach acidity.',
        '6. Plate & Hydrate: Serve sliced chicken over the rice and pair with 1 full glass of plain drinking water instead of iced coffee.',
      ],
    ),
    const FoodSafetyGuide(
      id: 'guide-3',
      dishTitle: 'Pork Sinigang (Sour Soup)',
      verdict: SafetyVerdict.moderation,
      caloriesKcal: 420,
      portionLabel: '1 Regular Meal',
      conditions: ['Acidic'],
      dateLabel: 'Dec 2',
      isBookmarked: true,
      dos: [
        FoodTipItem(
          boldLead: 'Choose lean pork cuts',
          detail: 'and skim excess broth fat before serving.',
        ),
        FoodTipItem(
          boldLead: 'Eat with extra steamed rice',
          detail: 'to dilute tamarind acidity in the stomach.',
        ),
      ],
      donts: [
        FoodDontItem(
          text:
              'Avoid drinking sour broth alone — high tamarind acidity can trigger reflux.',
          conditionTag: 'High Acid • GERD',
        ),
        FoodDontItem(
          text:
              'Skip patis with chili — fermented fish sauce + spice worsens irritation.',
          conditionTag: 'High Sodium • GERD',
        ),
      ],
      smartSwap: LocalSmartSwap(
        savingsLabel: 'LOCAL SMART SWAP • SAVES ~110 KCAL',
        title: 'Clear Pork & Ginger Nilaga with Rice (~310 kcal)',
        description:
            'Warm, comforting local broth without sour tamarind or heavy grease, safe for Acidic / GERD.',
        ingredients: [
          'Lean pork tenderloin',
          'Crushed ginger',
          'Steamed white rice',
          'Mild sea salt',
        ],
      ),
      ingredients: [
        '150g lean pork tenderloin, cubed',
        '2 slices fresh ginger',
        '2 cups water',
        '1 cup steamed white rice',
        'Pinch of sea salt',
      ],
      cookingSteps: [
        '1. Prep Ingredients: Cut 150g lean pork tenderloin into bite-sized cubes and slice 2 thin coins of fresh ginger.',
        '2. Start Broth: Bring 2 cups of water to a gentle boil in a pot over medium heat.',
        '3. Simmer & Skim: Add the pork cubes and ginger, then lower heat to a gentle simmer for 20–25 minutes, skimming off any foam or excess fat.',
        '4. Season Lightly: Add a small pinch of sea salt—avoid tamarind soup mix, vinegar, patis with chili, and souring agents.',
        '5. Check Tenderness: Ensure pork cubes are fork-tender and the broth remains clear and mild.',
        '6. Serve Warm: Ladle pork and clear broth into a bowl and serve alongside 1 cup steamed white rice.',
      ],
    ),
  ];

  // Condition Care Guides
  String _selectedCareCondition = 'UTI';
  final Map<String, ConditionCareData> _careGuides = {
    'UTI': const ConditionCareData(
      conditionName: 'UTI',
      dos: [
        GuideLineItem(
          icon: Icons.water_drop_outlined,
          text: 'Plain water & fresh buko (coconut) water',
        ),
        GuideLineItem(
          icon: Icons.set_meal_outlined,
          text: 'Boiled or grilled lean chicken & fish',
        ),
        GuideLineItem(
          icon: Icons.rice_bowl_outlined,
          text: 'Plain steamed rice & crackers',
        ),
        GuideLineItem(
          icon: Icons.eco_outlined,
          text: 'Ripe bananas & non-citrus local fruits',
        ),
      ],
      donts: [
        GuideLineItem(
          icon: Icons.local_cafe_outlined,
          text: 'Coffee, dark sodas & energy drinks',
        ),
        GuideLineItem(
          icon: Icons.ramen_dining_outlined,
          text: 'Salty processed canned meats & instant noodles',
        ),
        GuideLineItem(
          icon: Icons.local_fire_department_outlined,
          text: 'Spicy chili sauces & heavy vinegar dips',
        ),
      ],
      recoveryHabits: [
        GuideLineItem(
          icon: Icons.water_drop_outlined,
          text: 'Drink water steadily every 2 hours',
        ),
        GuideLineItem(
          icon: Icons.schedule_outlined,
          text: 'Do not hold urine',
        ),
        GuideLineItem(
          icon: Icons.bedtime_outlined,
          text: 'Avoid eating 2 hours before sleep',
        ),
      ],
      redFlagIntro:
          'Diet changes cannot treat an active infection or severe blockage. Seek medical care if you notice:',
      redFlags: [
        'Fever, chills, or nausea',
        'Sharp pain in lower back or side (flank pain)',
        'Visible blood in urine or inability to urinate',
      ],
    ),
    'Kidney Stones': const ConditionCareData(
      conditionName: 'Kidney Stones',
      dos: [
        GuideLineItem(
          icon: Icons.water_drop_outlined,
          text: 'High plain water intake (2.5L+ daily)',
        ),
        GuideLineItem(
          icon: Icons.set_meal_outlined,
          text: 'Moderate portions of fresh fish & eggs',
        ),
        GuideLineItem(
          icon: Icons.rice_bowl_outlined,
          text: 'White rice, oats & low-oxalate staples',
        ),
      ],
      donts: [
        GuideLineItem(
          icon: Icons.ramen_dining_outlined,
          text: 'High-sodium instant noodles & dried fish (daing)',
        ),
        GuideLineItem(
          icon: Icons.local_cafe_outlined,
          text: 'Dark colas, iced tea & sugary sodas',
        ),
        GuideLineItem(
          icon: Icons.warning_amber_outlined,
          text: 'Excessive red meat & salty processed snacks',
        ),
      ],
      recoveryHabits: [
        GuideLineItem(
          icon: Icons.water_drop_outlined,
          text: 'Aim for pale, clear urine throughout the day',
        ),
        GuideLineItem(
          icon: Icons.restaurant_outlined,
          text: 'Spread protein evenly across meals',
        ),
      ],
      redFlagIntro:
          'Seek urgent medical care if you experience signs of a blocked ureter or infection:',
      redFlags: [
        'Severe, wave-like pain in back, side, or groin',
        'Fever with chills or persistent vomiting',
        'Pink, red, or cloudy foul-smelling urine',
      ],
    ),
    'Acidic / GERD': const ConditionCareData(
      conditionName: 'Acidic / GERD',
      dos: [
        GuideLineItem(
          icon: Icons.rice_bowl_outlined,
          text: 'Plain steamed rice, oatmeal & skyflakes crackers',
        ),
        GuideLineItem(
          icon: Icons.set_meal_outlined,
          text: 'Steamed or grilled chicken breast & bangus',
        ),
        GuideLineItem(
          icon: Icons.eco_outlined,
          text: 'Ripe Lakatan bananas & fresh buko water',
        ),
      ],
      donts: [
        GuideLineItem(
          icon: Icons.local_cafe_outlined,
          text: 'Iced coffee, espresso & carbonated sodas',
        ),
        GuideLineItem(
          icon: Icons.local_fire_department_outlined,
          text: 'Chili oil, calamansi dips & sour sinigang broth',
        ),
        GuideLineItem(
          icon: Icons.fastfood_outlined,
          text: 'Deep-fried chicken skin & fatty pork cuts',
        ),
      ],
      recoveryHabits: [
        GuideLineItem(
          icon: Icons.schedule_outlined,
          text: 'Eat smaller, unhurried meals every 3–4 hours',
        ),
        GuideLineItem(
          icon: Icons.bedtime_outlined,
          text: 'Stay upright for 2–3 hours after eating',
        ),
      ],
      redFlagIntro:
          'Consult a doctor promptly if reflux symptoms do not improve or include warning signs:',
      redFlags: [
        'Difficulty or pain when swallowing food',
        'Chest pain radiating to arm, neck, or jaw',
        'Unexplained weight loss or persistent vomiting',
      ],
    ),
    'High Blood Pressure': const ConditionCareData(
      conditionName: 'High Blood Pressure',
      dos: [
        GuideLineItem(
          icon: Icons.set_meal_outlined,
          text: 'Fresh grilled or steamed bangus, tilapia & skinless chicken',
        ),
        GuideLineItem(
          icon: Icons.eco_outlined,
          text: 'Potassium-rich ripe Lakatan bananas & fresh buko water',
        ),
        GuideLineItem(
          icon: Icons.rice_bowl_outlined,
          text: 'Plain steamed rice, rolled oats & unsalted crackers (DASH base)',
        ),
        GuideLineItem(
          icon: Icons.spa_outlined,
          text: 'Season with fresh garlic, ginger & onion instead of patis or salt',
        ),
      ],
      donts: [
        GuideLineItem(
          icon: Icons.no_food_outlined,
          text: 'Patis (fish sauce), bagoong, soy sauce & bouillon cubes',
        ),
        GuideLineItem(
          icon: Icons.ramen_dining_outlined,
          text: 'Dried salted fish (daing/tuyo), canned meats & instant noodles',
        ),
        GuideLineItem(
          icon: Icons.fastfood_outlined,
          text: 'Chicharon, salty chips, processed meats & heavy gravy',
        ),
        GuideLineItem(
          icon: Icons.local_cafe_outlined,
          text: 'Excess coffee, energy drinks & alcoholic beverages',
        ),
      ],
      recoveryHabits: [
        GuideLineItem(
          icon: Icons.restaurant_outlined,
          text: 'Aim for <1,500–2,000 mg sodium/day; swap patis for garlic & herbs',
        ),
        GuideLineItem(
          icon: Icons.monitor_heart_outlined,
          text: 'Check blood pressure at the same time daily after 5 min of rest',
        ),
        GuideLineItem(
          icon: Icons.medication_outlined,
          text: 'Take prescribed maintenance medication consistently every day',
        ),
      ],
      redFlagIntro:
          'Seek emergency medical care right away for signs of a hypertensive crisis:',
      redFlags: [
        'Blood pressure reading of 180/120 mmHg or higher',
        'Severe sudden headache, blurred vision, dizziness, or confusion',
        'Chest pain, shortness of breath, or numbness/weakness on one side',
      ],
    ),
  };

  // What's in My Kitchen
  final List<String> _kitchenIngredients = [
    'Chicken Breast',
    'Garlic',
    'Eggs',
    'White Rice',
  ];

  KitchenRecipeResult _currentKitchenRecipe = const KitchenRecipeResult(
    badgeLabel: '100% CONDITION SAFE',
    caloriesLabel: '~440 kcal',
    title: 'Steamed Garlic Chicken & Egg Rice Bowl',
    ingredients: [
      '150g skinless chicken breast',
      '2 cloves crushed garlic',
      '1 large chicken egg',
      '1 cup warm white rice',
      'Pinch of salt & splash of water',
    ],
    steps: [
      '1. Prep Chicken: Pat 150g skinless chicken breast dry and slice into even, bite-sized strips for quick, even cooking.',
      '2. Season: Rub chicken strips lightly with 2 cloves crushed garlic and a small pinch of sea salt.',
      '3. Steam Chicken: Heat a covered pan over medium-low heat with a splash of water and steam-poach the chicken for 7–8 minutes until opaque and tender.',
      '4. Soft-Boil Egg: In a small pot of simmering water, gently boil 1 large egg for 6–7 minutes, then cool briefly in tap water and peel.',
      '5. Assemble Bowl: Scoop 1 cup warm white rice into a bowl and arrange the steamed garlic chicken on top.',
      '6. Finish & Serve: Slice the soft-boiled egg over the bowl—zero chili, zero citrus, zero veggies—and pair with plain water.',
    ],
    missingItems: ['Fresh ginger (optional)', 'Purified water'],
  );

  // Safe Market List
  final List<MarketChecklistItem> _marketItems = [
    const MarketChecklistItem(
      id: 'm-1',
      category: 'Proteins',
      name: 'Skinless chicken breast',
      checked: true,
    ),
    const MarketChecklistItem(
      id: 'm-2',
      category: 'Proteins',
      name: 'Fresh bangus or tilapia fillet',
      checked: false,
    ),
    const MarketChecklistItem(
      id: 'm-3',
      category: 'Proteins',
      name: 'Chicken eggs (1 dozen)',
      checked: false,
    ),
    const MarketChecklistItem(
      id: 'm-4',
      category: 'Drinks & Hydration',
      name: 'Fresh buko (coconut)',
      checked: true,
    ),
    const MarketChecklistItem(
      id: 'm-5',
      category: 'Drinks & Hydration',
      name: 'Purified drinking water (5 gal)',
      checked: false,
    ),
    const MarketChecklistItem(
      id: 'm-6',
      category: 'Pantry Staples',
      name: 'Ripe bananas (Lakatan)',
      checked: false,
    ),
    const MarketChecklistItem(
      id: 'm-7',
      category: 'Pantry Staples',
      name: 'Rolled oats & plain crackers',
      checked: false,
    ),
    const MarketChecklistItem(
      id: 'm-8',
      category: 'Pantry Staples',
      name: 'White rice (5 kg)',
      checked: true,
    ),
  ];

  // Getters
  ConnectivityStatus get connectivityStatus => _connectivityStatus;
  bool get isOnline => _connectivityStatus == ConnectivityStatus.online;
  bool get isOffline => _connectivityStatus == ConnectivityStatus.offline;
  bool get isCheckingConnectivity => _isCheckingConnectivity;
  bool get isAnalyzing => _isAnalyzing;
  bool get lastAnalysisUsedAi => _lastAnalysisUsedAi;
  bool get hasCompletedSetup => _hasCompletedSetup;
  int get selectedTabIndex => _selectedTabIndex;
  SafePlateThemeMode get themeMode => _themeMode;
  double get textScale => _textScale;
  String get responseLanguage => _responseLanguage;
  bool get isTagalogUi => _responseLanguage == 'Tagalog';

  /// Simple UI localization helper: returns Tagalog when Tagalog is selected,
  /// otherwise English.
  String uiText(String english, String tagalog) => isTagalogUi ? tagalog : english;
  int get age => _age;
  Map<String, bool> get conditions => Map.unmodifiable(_conditions);
  List<String> get activeConditions =>
      _conditions.entries.where((e) => e.value).map((e) => e.key).toList();
  VeggiePreference get veggiePreference => _veggiePreference;
  String get location => _location;
  String get shortLocation {
    final parts = _location.split(',');
    if (parts.length >= 2) {
      return '${parts[0].trim()}, ${parts[1].trim()}';
    }
    return _location;
  }

  String get apiKey => _apiKey;
  String get selectedModel => _selectedModel;
  int get hydrationGlasses => _hydrationGlasses;
  int get hydrationTarget => _hydrationTarget;
  PortionSize get selectedPortion => _selectedPortion;
  List<FoodSafetyGuide> get savedGuides => List.unmodifiable(_savedGuides);
  String get selectedCareCondition => _selectedCareCondition;
  List<String> get careConditionTabs => activeConditions;
  ConditionCareData? get currentCareGuide {
    final active = activeConditions;
    if (active.isEmpty) return null;
    final key = active.contains(_selectedCareCondition)
        ? _selectedCareCondition
        : active.first;
    return _careGuides[key] ?? _buildFallbackCareGuide(key);
  }
  List<String> get kitchenIngredients =>
      List.unmodifiable(_kitchenIngredients);
  KitchenRecipeResult get currentKitchenRecipe => _currentKitchenRecipe;
  List<MarketChecklistItem> get marketItems => List.unmodifiable(_marketItems);

  List<SafeMealIdeaItem> mealIdeasForCategory(String category) {
    switch (category) {
      case 'Safe Breakfast':
        return const [
          SafeMealIdeaItem(
            category: 'Safe Breakfast',
            dishName: 'Warm Rolled Oats',
            sideDish: 'Ripe Lakatan Banana',
            caloriesLabel: '~310 kcal',
            description: 'Low-acid, soothing morning bowl with gentle fiber.',
          ),
          SafeMealIdeaItem(
            category: 'Safe Breakfast',
            dishName: 'Soft-Boiled Eggs',
            sideDish: 'Plain Crackers & Warm Water',
            caloriesLabel: '~260 kcal',
            description: 'Oil-free protein that stays light on the stomach.',
          ),
          SafeMealIdeaItem(
            category: 'Safe Breakfast',
            dishName: 'Plain Arroz Caldo (Mild Ginger)',
            sideDish: 'Boiled Egg',
            caloriesLabel: '~340 kcal',
            description: 'Warm rice porridge without chili, garlic oil, or calamansi.',
          ),
          SafeMealIdeaItem(
            category: 'Safe Breakfast',
            dishName: 'Steamed Egg & White Rice',
            sideDish: 'Fresh Buko Water',
            caloriesLabel: '~330 kcal',
            description: 'Simple Filipino-style breakfast gentle on GERD & UTI.',
          ),
        ];
      case 'Light Lunch':
        return const [
          SafeMealIdeaItem(
            category: 'Light Lunch',
            dishName: 'Grilled Bangus Fillet',
            sideDish: 'Steamed White Rice',
            caloriesLabel: '~380 kcal',
            description: 'Lean local fish grilled without sour or spicy marinades.',
          ),
          SafeMealIdeaItem(
            category: 'Light Lunch',
            dishName: 'Steamed Tilapia with Ginger',
            sideDish: 'Plain Steamed Rice',
            caloriesLabel: '~350 kcal',
            description: 'Flaky, oil-free fish cooked with mild ginger slices.',
          ),
          SafeMealIdeaItem(
            category: 'Light Lunch',
            dishName: 'Grilled Garlic Chicken Breast',
            sideDish: 'Steamed White Rice',
            caloriesLabel: '~370 kcal',
            description: 'Skinless lean protein paired with acid-buffering rice.',
          ),
          SafeMealIdeaItem(
            category: 'Light Lunch',
            dishName: 'Clear Pork & Ginger Nilaga',
            sideDish: 'Steamed White Rice',
            caloriesLabel: '~340 kcal',
            description: 'Mild, non-sour broth using lean pork tenderloin.',
          ),
        ];
      case 'Gentle Dinner':
        return const [
          SafeMealIdeaItem(
            category: 'Gentle Dinner',
            dishName: 'Steamed Garlic Chicken Breast',
            sideDish: 'Plain Steamed Rice',
            caloriesLabel: '~360 kcal',
            description: 'Light, oil-free dinner easy to digest before bedtime.',
          ),
          SafeMealIdeaItem(
            category: 'Gentle Dinner',
            dishName: 'Poached Fish & Rice Bowl',
            sideDish: 'Plain Drinking Water',
            caloriesLabel: '~320 kcal',
            description: 'Delicate simmered fish fillet with zero heavy grease.',
          ),
          SafeMealIdeaItem(
            category: 'Gentle Dinner',
            dishName: 'Mild Chicken Tinola Broth (No Chili)',
            sideDish: 'Steamed White Rice',
            caloriesLabel: '~350 kcal',
            description: 'Soothing ginger chicken soup kept mild and low-sodium.',
          ),
          SafeMealIdeaItem(
            category: 'Gentle Dinner',
            dishName: 'Soft-Boiled Egg & Rice Porridge',
            sideDish: 'Warm Water',
            caloriesLabel: '~290 kcal',
            description: 'Gentle evening comfort meal that prevents night reflux.',
          ),
        ];
      case 'Soothing Snacks':
      default:
        return const [
          SafeMealIdeaItem(
            category: 'Soothing Snacks',
            dishName: 'Plain Skyflakes Crackers',
            sideDish: 'Fresh Buko Water',
            caloriesLabel: '~180 kcal',
            description: 'Absorbs excess stomach acid while hydrating naturally.',
          ),
          SafeMealIdeaItem(
            category: 'Soothing Snacks',
            dishName: 'Ripe Lakatan Banana',
            sideDish: 'Plain Drinking Water',
            caloriesLabel: '~120 kcal',
            description: 'Naturally alkaline fruit gentle on GERD and bladder.',
          ),
          SafeMealIdeaItem(
            category: 'Soothing Snacks',
            dishName: 'Plain Oatmeal Cup',
            sideDish: 'Warm Water',
            caloriesLabel: '~210 kcal',
            description: 'Filling, bland snack with zero caffeine or added spice.',
          ),
          SafeMealIdeaItem(
            category: 'Soothing Snacks',
            dishName: 'Hard-Boiled Egg',
            sideDish: 'Plain Crackers',
            caloriesLabel: '~190 kcal',
            description: 'Quick protein snack without sodium-heavy dips.',
          ),
        ];
    }
  }

  String get profileSummaryPill {
    final active = activeConditions.map((c) {
      if (c.startsWith('Acidic')) return 'Acidic';
      return c;
    }).toList();
    final condText = active.isEmpty ? 'General' : active.join(' • ');
    return 'Age $_age • $condText • ${_veggiePreference.shortLabel}';
  }

  String get conflictBannerText {
    final active = activeConditions.map((c) {
      if (c.startsWith('Acidic')) return 'Acidic';
      return c;
    }).toList();
    if (active.length <= 1) {
      final single = active.isEmpty ? 'General' : active.first;
      return 'Checking $single dietary safety rules';
    }
    return 'Cross-checking ${active.join(' + ')} rules simultaneously';
  }

  // Actions
  Future<void> loadFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hasCompletedSetup = prefs.getBool(_keyHasCompletedSetup) ?? false;

      // Load Gemini API key from encrypted secure storage; migrate any legacy
      // plain-text key from SharedPreferences and remove the plain-text copy.
      final secureKey = await _secureKeyStore.read(_keyApiKey);
      final legacyPlainKey = prefs.getString(_keyApiKey);
      if (secureKey != null && secureKey.isNotEmpty) {
        _apiKey = secureKey;
        if (legacyPlainKey != null) {
          await prefs.remove(_keyApiKey);
        }
      } else if (legacyPlainKey != null && legacyPlainKey.isNotEmpty) {
        _apiKey = legacyPlainKey;
        await _secureKeyStore.write(_keyApiKey, legacyPlainKey);
        await prefs.remove(_keyApiKey);
      } else {
        _apiKey = '';
      }

      final savedAge = prefs.getInt(_keyAge);
      if (savedAge != null && savedAge > 0 && savedAge < 130) {
        _age = savedAge;
      }
      final savedLoc = prefs.getString(_keyLocation);
      if (savedLoc != null && savedLoc.trim().isNotEmpty) {
        _location = savedLoc;
      }
      final savedVeggieIdx = prefs.getInt(_keyVeggiePreference);
      if (savedVeggieIdx != null &&
          savedVeggieIdx >= 0 &&
          savedVeggieIdx < VeggiePreference.values.length) {
        _veggiePreference = VeggiePreference.values[savedVeggieIdx];
      }
      final savedThemeIdx = prefs.getInt(_keyThemeMode);
      if (savedThemeIdx != null &&
          savedThemeIdx >= 0 &&
          savedThemeIdx < SafePlateThemeMode.values.length) {
        _themeMode = SafePlateThemeMode.values[savedThemeIdx];
      }
      final savedScale = prefs.getDouble(_keyTextScale);
      if (savedScale != null) {
        _textScale = savedScale.clamp(1.0, 1.5);
      }

      final savedLang = prefs.getString(_keyResponseLanguage);
      if (savedLang != null && responseLanguages.contains(savedLang)) {
        _responseLanguage = savedLang;
      }

      final savedModel = prefs.getString(_keySelectedModel);
      if (savedModel != null && savedModel.isNotEmpty) {
        _selectedModel = savedModel;
      }

      // Restore active & custom conditions
      final savedCondsJson = prefs.getString(_keyConditions);
      if (savedCondsJson != null) {
        final decoded = Map<String, dynamic>.from(
          jsonDecode(savedCondsJson) as Map,
        );
        _conditions
          ..clear()
          ..addAll(decoded.map((k, v) => MapEntry(k, v == true)));
        for (final key in _conditions.keys) {
          _careGuides.putIfAbsent(key, () => _buildFallbackCareGuide(key));
        }
        _syncSelectedCareCondition();
      }

      // Restore saved guides
      final savedGuidesJson = prefs.getString(_keySavedGuides);
      if (savedGuidesJson != null) {
        final list = jsonDecode(savedGuidesJson) as List;
        _savedGuides
          ..clear()
          ..addAll(
            list.map(
              (e) => FoodSafetyGuide.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            ),
          );
      }

      // Restore hydration with midnight date stamp check
      final today = _todayDateKey();
      final savedHydrationDate = prefs.getString(_keyHydrationDate);
      if (savedHydrationDate == today) {
        _hydrationGlasses =
            (prefs.getInt(_keyHydrationGlasses) ?? _hydrationGlasses)
                .clamp(0, _hydrationTarget);
        _hydrationDate = today;
      } else if (savedHydrationDate != null) {
        // New day after midnight: reset hydration count to 0
        _hydrationGlasses = 0;
        _hydrationDate = today;
        await prefs.setInt(_keyHydrationGlasses, 0);
        await prefs.setString(_keyHydrationDate, today);
      } else {
        _hydrationDate = today;
      }

      // Restore market checklist items
      final savedMarketJson = prefs.getString(_keyMarketItems);
      if (savedMarketJson != null) {
        final list = jsonDecode(savedMarketJson) as List;
        _marketItems
          ..clear()
          ..addAll(
            list.map(
              (e) => MarketChecklistItem.fromJson(
                Map<String, dynamic>.from(e as Map),
              ),
            ),
          );
      }

      // Restore kitchen ingredients
      final savedKitchen = prefs.getStringList(_keyKitchenIngredients);
      if (savedKitchen != null) {
        _kitchenIngredients
          ..clear()
          ..addAll(savedKitchen);
      }

      notifyListeners();
    } catch (_) {
      // Ignore missing plugin / storage errors so app still boots cleanly.
    }
  }

  Future<void> _persist(Future<void> Function(SharedPreferences prefs) fn) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await fn(prefs);
    } catch (_) {
      // Ignore missing plugin / storage errors in non-platform test environments.
    }
  }

  Future<bool> checkConnectivity() async {
    if (_isCheckingConnectivity) {
      return isOnline;
    }
    _isCheckingConnectivity = true;
    _connectivityStatus = ConnectivityStatus.checking;
    notifyListeners();

    bool reachable = false;
    try {
      reachable = await _connectivityProbe();
    } catch (_) {
      reachable = false;
    } finally {
      _isCheckingConnectivity = false;
      _connectivityStatus =
          reachable ? ConnectivityStatus.online : ConnectivityStatus.offline;
      notifyListeners();
    }
    return reachable;
  }

  void completeSetup() {
    _hasCompletedSetup = true;
    notifyListeners();
    _persist((prefs) => prefs.setBool(_keyHasCompletedSetup, true));
  }

  void reopenSetup() {
    _hasCompletedSetup = false;
    notifyListeners();
    _persist((prefs) => prefs.setBool(_keyHasCompletedSetup, false));
  }

  void setTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setThemeMode(SafePlateThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    _persist((prefs) => prefs.setInt(_keyThemeMode, mode.index));
  }

  void setTextScale(double scale) {
    final clamped = double.parse(scale.clamp(1.0, 1.5).toStringAsFixed(2));
    if (_textScale == clamped) return;
    _textScale = clamped;
    notifyListeners();
    _persist((prefs) => prefs.setDouble(_keyTextScale, clamped));
  }

  void setResponseLanguage(String language) {
    if (!responseLanguages.contains(language) || _responseLanguage == language) {
      return;
    }
    _responseLanguage = language;
    notifyListeners();
    _persist((prefs) => prefs.setString(_keyResponseLanguage, language));
  }

  void setAge(int age) {
    if (age > 0 && age < 130) {
      _age = age;
      notifyListeners();
      _persist((prefs) => prefs.setInt(_keyAge, age));
    }
  }

  void _syncSelectedCareCondition() {
    final active = activeConditions;
    if (active.isEmpty) {
      _selectedCareCondition = '';
    } else if (!active.contains(_selectedCareCondition)) {
      _selectedCareCondition = active.first;
    }
  }

  ConditionCareData _buildFallbackCareGuide(String condition) {
    return ConditionCareData(
      conditionName: condition,
      dos: const [
        GuideLineItem(
          icon: Icons.water_drop_outlined,
          text: 'Plain water & gentle, minimally seasoned whole foods',
        ),
        GuideLineItem(
          icon: Icons.rice_bowl_outlined,
          text: 'Steamed rice, lean chicken, or fresh local fish',
        ),
      ],
      donts: const [
        GuideLineItem(
          icon: Icons.warning_amber_outlined,
          text: 'Highly processed salty meats, sodas & heavy spices',
        ),
      ],
      recoveryHabits: const [
        GuideLineItem(
          icon: Icons.schedule_outlined,
          text: 'Keep regular meal times and stay well-hydrated',
        ),
      ],
      redFlagIntro:
          'Always consult a healthcare professional if symptoms worsen:',
      redFlags: const [
        'Persistent fever, severe pain, or dizziness',
        'Inability to keep fluids down',
      ],
    );
  }

  void _persistConditions() {
    final encoded = jsonEncode(_conditions);
    _persist((prefs) => prefs.setString(_keyConditions, encoded));
  }

  void toggleCondition(String condition, [bool? value]) {
    final current = _conditions[condition] ?? false;
    _conditions[condition] = value ?? !current;
    _syncSelectedCareCondition();
    notifyListeners();
    _persistConditions();
  }

  void removeCondition(String condition) {
    if (_conditions.containsKey(condition)) {
      _conditions[condition] = false;
      _syncSelectedCareCondition();
      notifyListeners();
      _persistConditions();
    }
  }

  void addCustomCondition(String condition) {
    final trimmed = condition.trim();
    if (trimmed.isEmpty) return;
    _conditions[trimmed] = true;
    _careGuides.putIfAbsent(
      trimmed,
      () => _buildFallbackCareGuide(trimmed),
    );
    _syncSelectedCareCondition();
    notifyListeners();
    _persistConditions();
  }

  void setVeggiePreference(VeggiePreference pref) {
    _veggiePreference = pref;
    notifyListeners();
    _persist((prefs) => prefs.setInt(_keyVeggiePreference, pref.index));
  }

  void setLocation(String loc) {
    if (loc.trim().isNotEmpty) {
      _location = loc.trim();
      notifyListeners();
      _persist((prefs) => prefs.setString(_keyLocation, _location));
    }
  }

  void setApiKey(String key) {
    _apiKey = key.trim();
    notifyListeners();
    if (_apiKey.isEmpty) {
      _secureKeyStore.delete(_keyApiKey);
    } else {
      _secureKeyStore.write(_keyApiKey, _apiKey);
    }
    _persist((prefs) => prefs.remove(_keyApiKey));
  }

  Future<void> clearApiKey() async {
    _apiKey = '';
    notifyListeners();
    await _secureKeyStore.delete(_keyApiKey);
    await _persist((prefs) => prefs.remove(_keyApiKey));
  }

  void setSelectedModel(String model) {
    _selectedModel = model;
    notifyListeners();
    _persist((prefs) => prefs.setString(_keySelectedModel, model));
  }

  void addHydration(int glasses) {
    final today = _todayDateKey();
    if (_hydrationDate.isNotEmpty && _hydrationDate != today) {
      _hydrationGlasses = 0;
    }
    _hydrationDate = today;
    _hydrationGlasses = (_hydrationGlasses + glasses).clamp(0, _hydrationTarget);
    notifyListeners();
    _persist((prefs) async {
      await prefs.setInt(_keyHydrationGlasses, _hydrationGlasses);
      await prefs.setString(_keyHydrationDate, today);
    });
  }

  void setPortion(PortionSize portion) {
    _selectedPortion = portion;
    notifyListeners();
  }

  void selectCareCondition(String condition) {
    if (activeConditions.contains(condition)) {
      _selectedCareCondition = condition;
      notifyListeners();
    }
  }

  FoodSafetyGuide analyzeFood({
    required String dishName,
    String sideDish = '',
    String details = '',
  }) {
    final cleanDish = dishName.trim().isEmpty
        ? 'Spicy Fried Chicken & Iced Coffee'
        : dishName.trim();
    final combined = sideDish.trim().isEmpty
        ? cleanDish
        : '$cleanDish & ${sideDish.trim()}';
    final lower = '$combined $details'.toLowerCase();

    final quickMatch = _tryAnalyzeQuickItem(
      combinedTitle: combined,
      lower: lower,
    );
    if (quickMatch != null) {
      return quickMatch;
    }

    final active = activeConditions;
    final hasGerd = active.any((c) => c.startsWith('Acidic'));
    final hasUti = active.contains('UTI');
    final hasHbp = active.contains('High Blood Pressure');
    final hasKidney = active.contains('Kidney Stones');

    final isFilipinoAdobo = lower.contains('adobo');
    final isFilipinoSinigang = lower.contains('sinigang');
    final isFilipinoFriedFatty = lower.contains('sisig') ||
        lower.contains('lechon kawali') ||
        lower.contains('crispy pata');
    final isFilipinoGentleSoup = lower.contains('tinola') ||
        lower.contains('nilaga') ||
        lower.contains('lugaw') ||
        lower.contains('arroz caldo');
    final isFilipinoPancit = lower.contains('pancit');
    final isFilipinoCured = lower.contains('daing') ||
        lower.contains('tuyo') ||
        lower.contains('longganisa') ||
        lower.contains('tocino');

    final hasAcidSpice = lower.contains('spicy') ||
        lower.contains('chili') ||
        lower.contains('vinegar') ||
        lower.contains('sour') ||
        isFilipinoSinigang ||
        isFilipinoAdobo ||
        isFilipinoFriedFatty ||
        lower.contains('calamansi');
    final hasCaffeineSoda = lower.contains('coffee') ||
        lower.contains('kape') ||
        lower.contains('caffeine') ||
        lower.contains('soda') ||
        lower.contains('cola') ||
        lower.contains('energy drink');
    final hasGrease = lower.contains('fried') ||
        lower.contains('crispy skin') ||
        lower.contains('chicharon') ||
        isFilipinoFriedFatty ||
        lower.contains('greasy');
    final hasSevereSodium = lower.contains('bagoong') ||
        isFilipinoCured ||
        lower.contains('instant noodles') ||
        lower.contains('pancit canton') ||
        lower.contains('canned') ||
        lower.contains('chicharon') ||
        (lower.contains('patis') && lower.contains('soy sauce'));
    final hasModerateSodium = hasSevereSodium ||
        lower.contains('soy sauce') ||
        lower.contains('patis') ||
        lower.contains('salty') ||
        lower.contains('noodles') ||
        lower.contains('gravy') ||
        isFilipinoAdobo ||
        isFilipinoSinigang ||
        isFilipinoPancit;
    final hasOxalate = lower.contains('cola') ||
        lower.contains('spinach') ||
        lower.contains('chocolate') ||
        lower.contains('nuts');

    // Evaluate each active condition independently and apply the strictest
    // constraint (avoid > moderation > safe).
    SafetyVerdict strictest(SafetyVerdict a, SafetyVerdict b) {
      if (a == SafetyVerdict.avoid || b == SafetyVerdict.avoid) {
        return SafetyVerdict.avoid;
      }
      if (a == SafetyVerdict.moderation || b == SafetyVerdict.moderation) {
        return SafetyVerdict.moderation;
      }
      return SafetyVerdict.safe;
    }

    var verdict = SafetyVerdict.safe;
    final donts = <FoodDontItem>[];
    final dos = <FoodTipItem>[];

    if (hasGerd) {
      if (hasAcidSpice && (hasCaffeineSoda || hasGrease)) {
        verdict = strictest(verdict, SafetyVerdict.avoid);
      } else if (hasAcidSpice || hasCaffeineSoda || hasGrease) {
        verdict = strictest(verdict, SafetyVerdict.moderation);
      }
      if (hasAcidSpice) {
        donts.add(const FoodDontItem(
          text:
              'Avoid spicy, sour & citrus triggers — capsaicin, vinegar, and calamansi directly irritate the stomach lining.',
          conditionTag: 'High Acid • GERD',
        ));
      }
      if (hasGrease) {
        donts.add(const FoodDontItem(
          text:
              'Limit fried skin & heavy oil — high fat slows stomach emptying and increases acid reflux.',
          conditionTag: 'High Fat • GERD',
        ));
      }
      if (hasCaffeineSoda) {
        donts.add(const FoodDontItem(
          text:
              'Skip coffee & carbonated soda — caffeine and fizz relax the esophageal valve and trigger heartburn.',
          conditionTag: 'Acid Trigger • GERD',
        ));
      }
    }

    if (hasUti) {
      if (hasCaffeineSoda && hasAcidSpice) {
        verdict = strictest(verdict, SafetyVerdict.avoid);
      } else if (hasCaffeineSoda || hasAcidSpice || hasModerateSodium) {
        verdict = strictest(verdict, SafetyVerdict.moderation);
      }
      if (hasCaffeineSoda) {
        donts.add(const FoodDontItem(
          text:
              'Skip coffee & dark sodas — caffeine and carbonation irritate the bladder lining.',
          conditionTag: 'Bladder Irritant • UTI',
        ));
      }
      if (hasAcidSpice && !hasGerd) {
        donts.add(const FoodDontItem(
          text:
              'Avoid spicy chili & citrus dips — spices and concentrated acids worsen urinary burning.',
          conditionTag: 'Bladder Irritant • UTI',
        ));
      }
    }

    if (hasHbp) {
      if (hasSevereSodium) {
        verdict = strictest(verdict, SafetyVerdict.avoid);
        donts.add(const FoodDontItem(
          text:
              'Very high hidden sodium — patis, bagoong, soy sauce, or processed meats can spike blood pressure.',
          conditionTag: 'High Sodium • High Blood Pressure',
        ));
      } else if (hasModerateSodium) {
        verdict = strictest(verdict, SafetyVerdict.moderation);
        donts.add(const FoodDontItem(
          text:
              'Watch hidden sodium — soy sauce, patis, and salty gravy raise blood pressure; request unsalted prep.',
          conditionTag: 'High Sodium • High Blood Pressure',
        ));
      }
      if (hasCaffeineSoda) {
        verdict = strictest(verdict, SafetyVerdict.moderation);
        donts.add(const FoodDontItem(
          text:
              'Limit caffeine & energy drinks — can cause temporary blood pressure spikes.',
          conditionTag: 'Caffeine • High Blood Pressure',
        ));
      }
    }

    if (hasKidney) {
      if (hasSevereSodium || (hasOxalate && hasModerateSodium)) {
        verdict = strictest(verdict, SafetyVerdict.avoid);
        donts.add(const FoodDontItem(
          text:
              'High sodium & oxalate load — excess salt increases urinary calcium and stone risk.',
          conditionTag: 'High Oxalate • Kidney Stones',
        ));
      } else if (hasModerateSodium || hasOxalate) {
        verdict = strictest(verdict, SafetyVerdict.moderation);
        donts.add(const FoodDontItem(
          text:
              'Moderate sodium & dark colas — reduce salty sauces and drink extra plain water to flush minerals.',
          conditionTag: 'High Sodium • Kidney Stones',
        ));
      }
    }

    // Fallback check when no specific built-in condition matched or custom condition
    if (donts.isEmpty) {
      if (hasAcidSpice || hasCaffeineSoda || hasGrease) {
        verdict = strictest(verdict, SafetyVerdict.moderation);
        donts.add(const FoodDontItem(
          text:
              'Limit heavy spice, grease & caffeine — keep seasoning mild to avoid digestive or urinary irritation.',
          conditionTag: 'Trigger Warning • General',
        ));
      } else {
        donts.add(const FoodDontItem(
          text:
              'Avoid adding chili, patis, or calamansi dip — extra acid, spice, or sodium can trigger hidden flare-ups.',
          conditionTag: 'Seasoning Caution • General',
        ));
      }
    }

    final hasTrigger = verdict != SafetyVerdict.safe;
    if (hasTrigger) {
      dos.addAll([
        if (hasHbp || hasKidney)
          const FoodTipItem(
            boldLead: 'Request no patis, soy sauce, or extra salt',
            detail: 'and flavor with fresh garlic or ginger instead.',
          ),
        if (hasGerd)
          const FoodTipItem(
            boldLead: 'Remove crispy skin & pair with steamed rice',
            detail: 'to cut grease and buffer stomach acidity.',
          ),
        const FoodTipItem(
          boldLead: 'Drink 1 glass of plain water',
          detail: 'alongside your meal to support hydration and mineral balance.',
        ),
      ]);
    } else {
      dos.addAll(const [
        FoodTipItem(
          boldLead: 'Keep cooking method simple',
          detail: 'steamed, boiled, or lightly grilled stays gentle across your conditions.',
        ),
        FoodTipItem(
          boldLead: 'Drink 1 glass of plain water',
          detail: 'alongside your meal to support steady hydration.',
        ),
      ]);
    }

    final baseKcal = switch (_selectedPortion) {
      PortionSize.smallSnack => 260,
      PortionSize.regularMeal => hasTrigger ? 680 : 390,
      PortionSize.largeMeal => hasTrigger ? 920 : 580,
    };

    final activeConds = activeConditions.map((c) {
      if (c.startsWith('Acidic')) return 'Acidic';
      return c;
    }).toList();

    final dishIngredients = isFilipinoAdobo
        ? const [
            '180g skinless chicken breast',
            '2 cloves crushed garlic',
            '1 tsp low-sodium soy sauce (no vinegar)',
            '1/2 cup water',
            '1 cup steamed white rice',
          ]
        : isFilipinoSinigang
            ? const [
                '150g lean pork or bangus fillet',
                '2 slices fresh ginger (instead of tamarind)',
                '2 cups water',
                '1 cup steamed white rice',
              ]
            : isFilipinoGentleSoup
                ? const [
                    '180g lean chicken or bangus fillet',
                    '2 slices fresh ginger & 2 cloves garlic',
                    '2 cups water',
                    '1 cup steamed white rice',
                  ]
                : (hasTrigger
                    ? const [
                        '180g skinless chicken breast',
                        '2 cloves crushed garlic',
                        '1 cup steamed white rice',
                        '1 tbsp water for pan-steaming',
                        'Pinch of sea salt (no chili/citrus)',
                      ]
                    : [
                        '180g $cleanDish (lean cut)',
                        '2 cloves garlic',
                        '1 cup steamed white rice',
                        '1 glass plain drinking water',
                      ]);

    final dishSteps = isFilipinoAdobo
        ? const [
            '1. Prep & Trim: Remove skin and excess fat from 180g chicken breast and cut into bite-sized pieces.',
            '2. Mild Marinade: Toss lightly with 2 cloves crushed garlic and 1 tsp low-sodium soy sauce—skip vinegar and chili.',
            '3. Start Braise: Place in a pan with 1/2 cup water over medium-low heat (no frying oil needed).',
            '4. Simmer Gently: Cover and simmer for 12–15 minutes until chicken is tender and glaze thickens slightly.',
            '5. Plate Rice: Scoop 1 cup warm steamed white rice into a bowl to balance flavor.',
            '6. Serve & Hydrate: Serve chicken over rice and pair with 1 glass of plain drinking water.',
          ]
        : isFilipinoGentleSoup
            ? const [
                '1. Prep Protein: Rinse 180g lean chicken or fish fillet and slice 2 coins of fresh ginger.',
                '2. Boil Broth: Bring 2 cups water with ginger and crushed garlic to a gentle simmer.',
                '3. Cook Gently: Add protein and simmer covered for 10–12 minutes until tender and cooked through.',
                '4. Season Mildly: Use only a tiny pinch of sea salt—skip patis, bouillon cubes, and chili.',
                '5. Skim Broth: Spoon off any surface oil so the soup stays light on GERD.',
                '6. Serve Warm: Ladle into a bowl with 1 cup steamed white rice and sip plain water.',
              ]
            : (hasTrigger
                ? const [
                    '1. Prep & Trim: Remove any crispy skin, heavy breading, and visible fat from 180g chicken breast.',
                    '2. Mild Seasoning: Rub with 2 cloves crushed garlic and a pinch of sea salt—skip chili, vinegar, and calamansi.',
                    '3. Heat & Add Water: Warm a covered skillet over medium-low heat with 1 tbsp water instead of frying oil.',
                    '4. Steam-Cook: Cook for 4 minutes per side (8 minutes total) until the center is fully cooked and tender.',
                    '5. Rest & Slice: Let rest 2 minutes on a clean plate, then slice into strips.',
                    '6. Plate & Hydrate: Serve over 1 cup warm steamed white rice with a glass of plain drinking water.',
                  ]
                : [
                    '1. Prep Ingredients: Trim any excess fat from 180g $cleanDish and crush 2 cloves of garlic.',
                    '2. Season Gently: Season lightly with garlic and a pinch of sea salt without acidic dips or spice.',
                    '3. Gentle Heat: Warm a steamer or non-stick pan over medium-low heat with a splash of water.',
                    '4. Cook Through: Steam, boil, or lightly grill for 6–8 minutes until tender and cooked through.',
                    '5. Prepare Rice: Fluff 1 cup warm steamed white rice into a serving bowl.',
                    '6. Plate & Serve: Arrange $cleanDish over the rice and sip plain water alongside your meal.',
                  ]);

    final newGuide = FoodSafetyGuide(
      id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
      dishTitle: combined,
      verdict: verdict,
      caloriesKcal: baseKcal,
      portionLabel: _selectedPortion.shortLabel,
      conditions: activeConds.isEmpty ? ['General'] : activeConds,
      dateLabel: 'Today',
      isBookmarked: false,
      dos: _localizeDos(dos),
      donts: _localizeDonts(donts),
      smartSwap: LocalSmartSwap(
        savingsLabel: hasTrigger
            ? 'LOCAL SMART SWAP • SAVES ~310 KCAL'
            : 'LOCAL SMART SWAP • BALANCED OPTION',
        title: 'Grilled Garlic Chicken Breast with Steamed Rice (~370 kcal)',
        description: _responseLanguage == 'Tagalog'
            ? 'Madaling hanapin o lutuin sa $shortLocation, ${_veggiePreference == VeggiePreference.noVeggies ? 'walang gulay, ' : ''}banayad sa tiyan at bato.'
            : (_responseLanguage.startsWith('Taglish')
                ? 'Madaling hanapin o lutuin sa $shortLocation, ${_veggiePreference == VeggiePreference.noVeggies ? 'no veggies included, ' : ''}gentle sa tiyan at UTI.'
                : 'Easy to find or cook locally in $shortLocation, ${_veggiePreference == VeggiePreference.noVeggies ? 'zero vegetables included, ' : ''}gentle on stomach acidity and urinary tract.'),
        ingredients: const [
          'Chicken breast',
          'Garlic',
          'Steamed white rice',
          'Calamansi-free soy glaze',
        ],
      ),
      ingredients: dishIngredients,
      cookingSteps: dishSteps,
    );

    return newGuide;
  }

  List<FoodTipItem> _localizeDos(List<FoodTipItem> items) {
    if (_responseLanguage == 'Simple English') return items;
    if (_responseLanguage == 'Tagalog') {
      return items.map((item) {
        final lead = item.boldLead;
        if (lead.contains('patis')) {
          return const FoodTipItem(
            boldLead: 'Huwag lagyan ng patis, toyo, o sobrang asin',
            detail: 'at gamitan ng bawang o luya bilang pampalasa.',
          );
        }
        if (lead.contains('crispy skin')) {
          return const FoodTipItem(
            boldLead: 'Alisin ang balat at isabay sa kanin',
            detail: 'para mabawasan ang mantika at asido sa tiyan.',
          );
        }
        if (lead.contains('water')) {
          return const FoodTipItem(
            boldLead: 'Uminom ng 1 basong tubig',
            detail: 'habang kumakain para tulungan ang bato at ihi.',
          );
        }
        return FoodTipItem(
          boldLead: 'Panatilihing simple ang luto',
          detail: '— mas ligtas ang nilaga, pasingaw, o inihaw na walang mantika.',
        );
      }).toList();
    }
    // Taglish (Warm & Simple)
    return items
        .map((item) => FoodTipItem(
              boldLead: item.boldLead,
              detail: '${item.detail} (mas gentle sa tiyan at katawan).',
            ))
        .toList();
  }

  List<FoodDontItem> _localizeDonts(List<FoodDontItem> items) {
    if (_responseLanguage == 'Simple English') return items;
    if (_responseLanguage == 'Tagalog') {
      return items.map((item) {
        final tag = item.conditionTag;
        if (tag.contains('High Blood Pressure') || tag.contains('Sodium')) {
          return FoodDontItem(
            text:
                'Mataas sa asin ang patis, bagoong, toyo, o de-lata — maaaring magpataas ng presyon.',
            conditionTag: tag,
          );
        }
        if (tag.contains('GERD') || tag.contains('Acid')) {
          return FoodDontItem(
            text:
                'Iwasan ang maanghang, maasim, kape, at mamantikang pagkain — nakakasakit ng sikmura.',
            conditionTag: tag,
          );
        }
        if (tag.contains('UTI')) {
          return FoodDontItem(
            text:
                'Iwasan ang kape, softdrinks, at maanghang — nakakairita sa pantog.',
            conditionTag: tag,
          );
        }
        return FoodDontItem(
          text:
              'Iwasan ang sobrang alat, asido, at mantika upang hindi lumala ang sintomas.',
          conditionTag: tag,
        );
      }).toList();
    }
    // Taglish (Warm & Simple)
    return items
        .map((item) => FoodDontItem(
              text: 'Iwasan muna: ${item.text}',
              conditionTag: item.conditionTag,
            ))
        .toList();
  }

  FoodSafetyGuide? _tryAnalyzeQuickItem({
    required String combinedTitle,
    required String lower,
  }) {
    // Cooked meals (even when paired with a drink like coffee or buko) should
    // use the full meal layout with Ingredients & How to Cook It.
    const cookedMealMarkers = [
      'chicken',
      'pork',
      'beef',
      'fish',
      'bangus',
      'tilapia',
      'rice',
      'soup',
      'fried',
      'grilled',
      'steamed',
      'boiled',
      'poached',
      'adobo',
      'sinigang',
      'tinola',
      'nilaga',
      'lugaw',
      'arroz caldo',
      'pancit',
      'sisig',
      'lechon',
      'oats',
      'porridge',
    ];
    if (cookedMealMarkers.any(lower.contains)) {
      return null;
    }

    final active = activeConditions;
    final hasGerd = active.any((c) => c.startsWith('Acidic'));
    final hasUti = active.contains('UTI');
    final hasHbp = active.contains('High Blood Pressure');
    final hasKidney = active.contains('Kidney Stones');
    final condLabels = active
        .map((c) => c.startsWith('Acidic') ? 'Acidic' : c)
        .toList();

    SafetyVerdict strictest(SafetyVerdict a, SafetyVerdict b) {
      if (a == SafetyVerdict.avoid || b == SafetyVerdict.avoid) {
        return SafetyVerdict.avoid;
      }
      if (a == SafetyVerdict.moderation || b == SafetyVerdict.moderation) {
        return SafetyVerdict.moderation;
      }
      return SafetyVerdict.safe;
    }

    // 1. Hilaw na Mangga / Green Mango (especially with bagoong or salt)
    if (lower.contains('hilaw') ||
        lower.contains('green mango') ||
        (lower.contains('mangga') &&
            (lower.contains('bagoong') || lower.contains('salt')))) {
      var v = SafetyVerdict.moderation;
      final donts = <FoodDontItem>[];
      if (hasGerd) {
        v = strictest(v, SafetyVerdict.avoid);
        donts.add(const FoodDontItem(
          text:
              'Unripe green mango is very sour and acidic — triggers heartburn and stomach pain.',
          conditionTag: 'High Acid • GERD',
        ));
      }
      if (hasUti) {
        v = strictest(v, SafetyVerdict.moderation);
        donts.add(const FoodDontItem(
          text: 'High tartness can irritate an inflamed urinary bladder.',
          conditionTag: 'Bladder Irritant • UTI',
        ));
      }
      if ((hasHbp || hasKidney) &&
          (lower.contains('bagoong') || lower.contains('salt'))) {
        v = strictest(v, SafetyVerdict.avoid);
        donts.add(FoodDontItem(
          text:
              'Bagoong or rock salt dip packs extreme sodium that spikes blood pressure and kidney stone risk.',
          conditionTag: hasHbp
              ? 'High Sodium • High Blood Pressure'
              : 'High Sodium • Kidney Stones',
        ));
      }
      if (donts.isEmpty) {
        donts.add(const FoodDontItem(
          text: 'Skip bagoong and chili-salt dips to avoid acid and sodium spikes.',
          conditionTag: 'High Acid • General',
        ));
      }
      return FoodSafetyGuide(
        id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
        dishTitle: combinedTitle,
        verdict: v,
        caloriesKcal: 110,
        portionLabel: _selectedPortion.shortLabel,
        conditions: condLabels.isEmpty ? ['General'] : condLabels,
        dateLabel: 'Today',
        isQuickItem: true,
        safePortionTip: 'Switch to 2–3 slices of ripe sweet mango after meals',
        dos: const [
          FoodTipItem(
            boldLead: 'Choose sweet ripe mango instead',
            detail: 'and eat only after a full meal—never on an empty stomach.',
          ),
          FoodTipItem(
            boldLead: 'Skip bagoong & chili salt',
            detail: 'to keep sodium and stomach irritation low.',
          ),
        ],
        donts: donts,
        smartSwap: LocalSmartSwap(
          savingsLabel: 'LOCAL SMART SWAP • STOMACH SAFE',
          title: 'Ripe Lakatan Banana or Sweet Papaya (~105 kcal)',
          description:
              'Naturally low-acid local fruit available across $shortLocation, gentle on GERD, UTI, and blood pressure.',
          ingredients: const ['Ripe Lakatan banana', 'Plain water'],
        ),
        ingredients: const ['Ripe banana or sweet mango', 'Plain water'],
        cookingSteps: const [
          '1. Wash & Peel: Rinse fruit thoroughly and peel cleanly.',
          '2. Serve Plain: Enjoy in small slices after a meal without bagoong or salt.',
        ],
      );
    }

    // 2. Ripe Mangga
    if (lower.contains('mangga') || lower.contains('mango')) {
      final v = hasGerd ? SafetyVerdict.moderation : SafetyVerdict.safe;
      return FoodSafetyGuide(
        id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
        dishTitle: combinedTitle,
        verdict: v,
        caloriesKcal: 120,
        portionLabel: _selectedPortion.shortLabel,
        conditions: condLabels.isEmpty ? ['General'] : condLabels,
        dateLabel: 'Today',
        isQuickItem: true,
        safePortionTip: '2–3 small ripe slices after a meal',
        dos: const [
          FoodTipItem(
            boldLead: 'Pick fully ripe, sweet mango',
            detail: 'and eat a small portion after lunch rather than on an empty stomach.',
          ),
        ],
        donts: [
          if (hasGerd)
            const FoodDontItem(
              text:
                  'Avoid sour or half-ripe mango — tartness can trigger acid reflux.',
              conditionTag: 'Mild Acid • GERD',
            )
          else
            const FoodDontItem(
              text: 'Skip condensed milk or sugary syrups on top.',
              conditionTag: 'Sugar Caution • General',
            ),
        ],
        smartSwap: LocalSmartSwap(
          savingsLabel: 'LOCAL SMART SWAP • LOW ACID',
          title: 'Ripe Papaya Slices (~90 kcal)',
          description:
              'Even gentler on stomach acid and easy to find locally in $shortLocation.',
          ingredients: const ['Ripe papaya', 'Plain water'],
        ),
        ingredients: const ['Ripe sweet mango (2–3 slices)'],
        cookingSteps: const [
          '1. Wash & Slice: Peel ripe mango and slice into 2–3 small pieces.',
          '2. Serve After Meals: Eat slowly after a meal with plain water.',
        ],
      );
    }

    // 3. Saging / Saging na Saba / Banana
    if (lower.contains('saging') || lower.contains('banana')) {
      return FoodSafetyGuide(
        id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
        dishTitle: combinedTitle,
        verdict: SafetyVerdict.safe,
        caloriesKcal: 105,
        portionLabel: _selectedPortion.shortLabel,
        conditions: condLabels.isEmpty ? ['General'] : condLabels,
        dateLabel: 'Today',
        isQuickItem: true,
        safePortionTip: '1 medium ripe Lakatan or 1 boiled saba',
        dos: const [
          FoodTipItem(
            boldLead: 'Great natural acid buffer',
            detail: '— ripe bananas coat the stomach and supply heart-healthy potassium.',
          ),
          FoodTipItem(
            boldLead: 'If eating saging na saba, boil or steam it',
            detail: 'instead of deep-frying as banana cue or turon.',
          ),
        ],
        donts: const [
          FoodDontItem(
            text:
                'Skip deep-fried banana cue, maruya, or heavy caramelized sugar oil.',
            conditionTag: 'High Fat • GERD',
          ),
        ],
        smartSwap: LocalSmartSwap(
          savingsLabel: 'LOCAL SMART SWAP • ALREADY OPTIMAL',
          title: 'Boiled Saging na Saba or Ripe Lakatan (~105 kcal)',
          description:
              'Safe across Acidic / GERD, UTI, Kidney Stones, and High Blood Pressure.',
          ingredients: const ['1 ripe Lakatan or boiled saba', 'Plain water'],
        ),
        ingredients: const ['1 medium ripe banana or boiled saba'],
        cookingSteps: const [
          '1. Boil or Peel: Peel a ripe Lakatan banana, or boil saba in plain water for 10–12 minutes.',
          '2. Serve Plain: Enjoy warm or fresh without fried oil or brown sugar.',
        ],
      );
    }

    // 4. Pinya / Pineapple or Dalandan / Calamansi
    if (lower.contains('pinya') ||
        lower.contains('pineapple') ||
        lower.contains('dalandan') ||
        lower.contains('calamansi')) {
      var v = SafetyVerdict.moderation;
      final donts = <FoodDontItem>[];
      if (hasGerd) {
        v = strictest(v, SafetyVerdict.avoid);
        donts.add(const FoodDontItem(
          text:
              'High citric acid in pinya/dalandan strongly triggers acid reflux and heartburn.',
          conditionTag: 'High Acid • GERD',
        ));
      }
      if (hasUti) {
        v = strictest(v, SafetyVerdict.moderation);
        donts.add(const FoodDontItem(
          text:
              'Citrus acidity can sting and irritate an active urinary tract infection.',
          conditionTag: 'Bladder Irritant • UTI',
        ));
      }
      if (donts.isEmpty) {
        donts.add(const FoodDontItem(
          text: 'Limit portion size and avoid bottled juices with added sugar.',
          conditionTag: 'High Acid • General',
        ));
      }
      return FoodSafetyGuide(
        id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
        dishTitle: combinedTitle,
        verdict: v,
        caloriesKcal: 85,
        portionLabel: _selectedPortion.shortLabel,
        conditions: condLabels.isEmpty ? ['General'] : condLabels,
        dateLabel: 'Today',
        isQuickItem: true,
        safePortionTip: 'Swap for papaya or pakwan; if eaten, max 1–2 tiny bites after meals',
        dos: const [
          FoodTipItem(
            boldLead: 'Swap for non-citrus fruit',
            detail: 'like papaya, pakwan, or ripe banana to prevent acid flare-ups.',
          ),
        ],
        donts: donts,
        smartSwap: LocalSmartSwap(
          savingsLabel: 'LOCAL SMART SWAP • ZERO CITRUS',
          title: 'Sweet Papaya or Pakwan Slices (~80 kcal)',
          description:
              'Hydrating, soothing local fruit available in $shortLocation with zero citrus sting.',
          ingredients: const ['Papaya or pakwan', 'Plain water'],
        ),
        ingredients: const ['Fresh papaya or pakwan slices'],
        cookingSteps: const [
          '1. Wash & Slice: Peel and slice sweet papaya or pakwan.',
          '2. Serve Chilled: Enjoy with plain water instead of citrus juice.',
        ],
      );
    }

    // 5. Pakwan / Watermelon, Papaya, or Buko
    if (lower.contains('pakwan') ||
        lower.contains('watermelon') ||
        lower.contains('papaya') ||
        lower.contains('buko') ||
        lower.contains('coconut')) {
      return FoodSafetyGuide(
        id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
        dishTitle: combinedTitle,
        verdict: SafetyVerdict.safe,
        caloriesKcal: 75,
        portionLabel: _selectedPortion.shortLabel,
        conditions: condLabels.isEmpty ? ['General'] : condLabels,
        dateLabel: 'Today',
        isQuickItem: true,
        safePortionTip: '1 glass fresh buko water or 1–2 chilled slices',
        dos: const [
          FoodTipItem(
            boldLead: 'Excellent natural hydration',
            detail: '— flushes the urinary tract and stays gentle on stomach acid and blood pressure.',
          ),
        ],
        donts: const [
          FoodDontItem(
            text:
                'Skip condensed milk, syrup, or added salt on buko or pakwan.',
            conditionTag: 'Added Sugar & Sodium • General',
          ),
        ],
        smartSwap: LocalSmartSwap(
          savingsLabel: 'LOCAL SMART SWAP • ALREADY OPTIMAL',
          title: 'Fresh Buko Water or Chilled Pakwan (~75 kcal)',
          description:
              'Ideal local hydration & snack choice in $shortLocation for all active conditions.',
          ingredients: const ['Fresh buko / pakwan / papaya'],
        ),
        ingredients: const ['Fresh buko water, pakwan, or ripe papaya'],
        cookingSteps: const [
          '1. Chill & Serve: Serve fresh buko water or chilled fruit slices plain without syrup.',
        ],
      );
    }

    // 6. Chicharon
    if (lower.contains('chicharon')) {
      return FoodSafetyGuide(
        id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
        dishTitle: combinedTitle,
        verdict: SafetyVerdict.avoid,
        caloriesKcal: 480,
        portionLabel: _selectedPortion.shortLabel,
        conditions: condLabels.isEmpty ? ['General'] : condLabels,
        dateLabel: 'Today',
        isQuickItem: true,
        safePortionTip: 'Avoid; swap for unsalted plain crackers or boiled egg',
        dos: const [
          FoodTipItem(
            boldLead: 'Swap for baked crackers or boiled egg',
            detail: 'for a satisfying crunch without deep-fried pork fat and salt.',
          ),
        ],
        donts: [
          if (hasHbp || hasKidney)
            FoodDontItem(
              text:
                  'Packed with sodium and saturated fat — spikes blood pressure and kidney stone risk.',
              conditionTag: hasHbp
                  ? 'High Sodium • High Blood Pressure'
                  : 'High Sodium • Kidney Stones',
            ),
          if (hasGerd)
            const FoodDontItem(
              text:
                  'Deep-fried pork skin + spiced vinegar dip severely triggers GERD reflux.',
              conditionTag: 'High Fat • GERD',
            ),
          if (!hasHbp && !hasKidney && !hasGerd)
            const FoodDontItem(
              text: 'Very high in saturated fat, sodium, and vinegar dip.',
              conditionTag: 'High Sodium & Fat • General',
            ),
        ],
        smartSwap: LocalSmartSwap(
          savingsLabel: 'LOCAL SMART SWAP • SAVES ~340 KCAL',
          title: 'Unsalted Plain Crackers & Fresh Buko (~140 kcal)',
          description:
              'Crunchy, oil-free snack that buffers stomach acid and protects blood pressure.',
          ingredients: const ['Plain crackers', 'Fresh buko water'],
        ),
        ingredients: const ['Plain unsalted crackers', 'Fresh buko water'],
        cookingSteps: const [
          '1. Serve Plain: Pair 3–4 plain crackers with a chilled glass of fresh buko water.',
        ],
      );
    }

    // 7. Kape / Coffee
    if (lower.contains('kape') || lower.contains('coffee')) {
      var v = SafetyVerdict.moderation;
      final donts = <FoodDontItem>[];
      if (hasGerd) {
        v = strictest(v, SafetyVerdict.avoid);
        donts.add(const FoodDontItem(
          text:
              'Caffeine and coffee acids relax the esophageal valve and trigger acid reflux.',
          conditionTag: 'High Acid • GERD',
        ));
      }
      if (hasUti) {
        v = strictest(v, SafetyVerdict.avoid);
        donts.add(const FoodDontItem(
          text:
              'Caffeine acts as a diuretic and directly irritates the urinary bladder.',
          conditionTag: 'Bladder Irritant • UTI',
        ));
      }
      if (hasHbp) {
        v = strictest(v, SafetyVerdict.moderation);
        donts.add(const FoodDontItem(
          text:
              'Caffeine can cause short-term blood pressure spikes—avoid 3-in-1 sugary mixes.',
          conditionTag: 'Caffeine • High Blood Pressure',
        ));
      }
      if (donts.isEmpty) {
        donts.add(const FoodDontItem(
          text: 'Avoid drinking coffee on an empty stomach or late in the day.',
          conditionTag: 'Caffeine • General',
        ));
      }
      return FoodSafetyGuide(
        id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
        dishTitle: combinedTitle,
        verdict: v,
        caloriesKcal: 120,
        portionLabel: _selectedPortion.shortLabel,
        conditions: condLabels.isEmpty ? ['General'] : condLabels,
        dateLabel: 'Today',
        isQuickItem: true,
        safePortionTip: 'Switch to warm plain water, roasted rice tea, or fresh buko water',
        dos: const [
          FoodTipItem(
            boldLead: 'Drink warm plain water or fresh buko water instead',
            detail: 'to stay alert and hydrated without bladder or acid irritation.',
          ),
        ],
        donts: donts,
        smartSwap: LocalSmartSwap(
          savingsLabel: 'LOCAL SMART SWAP • CAFFEINE-FREE',
          title: 'Fresh Buko Water or Warm Ginger Tea (~45 kcal)',
          description:
              'Soothing, caffeine-free local drink available in $shortLocation.',
          ingredients: const ['Fresh buko water or warm water + ginger'],
        ),
        ingredients: const ['1 glass fresh buko water or warm ginger infusion'],
        cookingSteps: const [
          '1. Steep & Sip: Steep 2 thin ginger slices in warm water for 3 minutes, or pour chilled buko water.',
        ],
      );
    }

    // 8. Pandesal, Biscuits, Crackers, Kakanin
    if (lower.contains('pandesal') ||
        lower.contains('biscuit') ||
        lower.contains('cracker') ||
        lower.contains('skyflakes') ||
        lower.contains('kakanin') ||
        lower.contains('bibingka') ||
        lower.contains('suman') ||
        lower.contains('puto') ||
        lower.contains('kutsinta')) {
      final isRichKakanin =
          lower.contains('bibingka') || lower.contains('latik');
      return FoodSafetyGuide(
        id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
        dishTitle: combinedTitle,
        verdict: (isRichKakanin && hasGerd)
            ? SafetyVerdict.moderation
            : SafetyVerdict.safe,
        caloriesKcal: 180,
        portionLabel: _selectedPortion.shortLabel,
        conditions: condLabels.isEmpty ? ['General'] : condLabels,
        dateLabel: 'Today',
        isQuickItem: true,
        safePortionTip: '1–2 pieces plain pandesal or 1 small slice kakanin with water',
        dos: const [
          FoodTipItem(
            boldLead: 'Pair with plain water instead of coffee',
            detail: 'so bread or crackers buffer stomach acid smoothly.',
          ),
        ],
        donts: [
          if (hasGerd && isRichKakanin)
            const FoodDontItem(
              text:
                  'Rich coconut milk (gata/latik) and butter toppings can slow digestion.',
              conditionTag: 'High Fat • GERD',
            )
          else if (hasHbp)
            const FoodDontItem(
              text:
                  'Skip salty cheese spreads, liver spread, or salted butter on pandesal.',
              conditionTag: 'High Sodium • High Blood Pressure',
            )
          else
            const FoodDontItem(
              text:
                  'Avoid pairing with coffee, chocolate spread, or spicy fillings.',
              conditionTag: 'Trigger Pairing • General',
            ),
        ],
        smartSwap: LocalSmartSwap(
          savingsLabel: 'LOCAL SMART SWAP • GENTLE SNACK',
          title: 'Plain Pandesal or Skyflakes with Buko Water (~160 kcal)',
          description:
              'Light, comforting merienda staple in $shortLocation.',
          ingredients: const ['Plain pandesal or crackers', 'Plain water'],
        ),
        ingredients: const ['1–2 pcs plain pandesal or crackers', 'Plain water'],
        cookingSteps: const [
          '1. Serve Plain: Enjoy warm pandesal or crackers plain alongside a glass of water.',
        ],
      );
    }

    return null;
  }

  /// Uses the real Gemini API with Structured Outputs when online and an API
  /// key is configured; automatically falls back to [analyzeFood] offline or
  /// if the request fails.
  Future<FoodSafetyGuide> analyzeFoodAsync({
    required String dishName,
    String sideDish = '',
    String details = '',
  }) async {
    final cleanDish = dishName.trim().isEmpty
        ? 'Spicy Fried Chicken & Iced Coffee'
        : dishName.trim();

    if (isOnline && _apiKey.trim().isNotEmpty) {
      _isAnalyzing = true;
      notifyListeners();
      try {
        final aiGuide = await _geminiService.analyzeFood(
          apiKey: _apiKey,
          selectedModel: _selectedModel,
          age: _age,
          activeConditions: activeConditions,
          veggiePreference: _veggiePreference,
          location: _location,
          dishName: cleanDish,
          sideDish: sideDish,
          details: details,
          portionLabel: _selectedPortion.shortLabel,
          responseLanguage: _responseLanguage,
        );
        _lastAnalysisUsedAi = true;
        return aiGuide;
      } catch (_) {
        _lastAnalysisUsedAi = false;
      } finally {
        _isAnalyzing = false;
        notifyListeners();
      }
    } else {
      _lastAnalysisUsedAi = false;
    }

    return analyzeFood(
      dishName: cleanDish,
      sideDish: sideDish,
      details: details,
    );
  }

  /// Multimodal Gemini analysis for a scanned nutrition label, packaged food,
  /// or restaurant menu photo; falls back cleanly when offline or without key.
  Future<FoodSafetyGuide> analyzeImageAsync({
    required Uint8List imageBytes,
    required String mimeType,
    String fallbackTitle = 'Scanned Label / Menu',
  }) async {
    if (isOnline && _apiKey.trim().isNotEmpty) {
      _isAnalyzing = true;
      notifyListeners();
      try {
        final aiGuide = await _geminiService.analyzeImage(
          apiKey: _apiKey,
          selectedModel: _selectedModel,
          age: _age,
          activeConditions: activeConditions,
          veggiePreference: _veggiePreference,
          location: _location,
          imageBytes: imageBytes,
          mimeType: mimeType,
          portionLabel: _selectedPortion.shortLabel,
          fallbackTitle: fallbackTitle,
          responseLanguage: _responseLanguage,
        );
        _lastAnalysisUsedAi = true;
        return aiGuide;
      } catch (_) {
        _lastAnalysisUsedAi = false;
      } finally {
        _isAnalyzing = false;
        notifyListeners();
      }
    } else {
      _lastAnalysisUsedAi = false;
    }

    return analyzeFood(
      dishName: fallbackTitle,
      details: 'Offline photo scan — connect to internet for full label reading',
    );
  }

  Future<bool> testGeminiApiKey() async {
    final online = await checkConnectivity();
    if (!online || _apiKey.trim().isEmpty) return false;
    return _geminiService.testApiKey(
      apiKey: _apiKey,
      selectedModel: _selectedModel,
    );
  }

  Future<void> generateKitchenRecipeAsync() async {
    final items = _kitchenIngredients.isEmpty
        ? ['Chicken Breast', 'White Rice']
        : _kitchenIngredients;

    if (isOnline && _apiKey.trim().isNotEmpty) {
      _isAnalyzing = true;
      notifyListeners();
      try {
        _currentKitchenRecipe = await _geminiService.generateKitchenRecipe(
          apiKey: _apiKey,
          selectedModel: _selectedModel,
          availableIngredients: items,
          activeConditions: activeConditions,
          veggiePreference: _veggiePreference,
          location: _location,
          responseLanguage: _responseLanguage,
        );
        _lastAnalysisUsedAi = true;
        return;
      } catch (_) {
        _lastAnalysisUsedAi = false;
      } finally {
        _isAnalyzing = false;
        notifyListeners();
      }
    } else {
      _lastAnalysisUsedAi = false;
    }

    generateKitchenRecipe();
  }

  void _persistSavedGuides() {
    final encoded = jsonEncode(_savedGuides.map((g) => g.toJson()).toList());
    _persist((prefs) => prefs.setString(_keySavedGuides, encoded));
  }

  void saveGuideOffline(FoodSafetyGuide guide) {
    final existingIdx = _savedGuides.indexWhere((g) => g.id == guide.id);
    final bookmarked = guide.copyWith(isBookmarked: true);
    if (existingIdx >= 0) {
      _savedGuides[existingIdx] = bookmarked;
    } else {
      _savedGuides.insert(0, bookmarked);
    }
    notifyListeners();
    _persistSavedGuides();
  }

  void toggleBookmarkGuide(FoodSafetyGuide guide) {
    final existingIdx = _savedGuides.indexWhere((g) => g.id == guide.id);
    if (existingIdx >= 0) {
      _savedGuides[existingIdx] = _savedGuides[existingIdx]
          .copyWith(isBookmarked: !_savedGuides[existingIdx].isBookmarked);
    } else {
      _savedGuides.insert(0, guide.copyWith(isBookmarked: true));
    }
    notifyListeners();
    _persistSavedGuides();
  }

  void clearSavedHistory() {
    _savedGuides.clear();
    notifyListeners();
    _persistSavedGuides();
  }

  // Kitchen actions
  void addKitchenIngredient(String ingredient) {
    final trimmed = ingredient.trim();
    if (trimmed.isEmpty) return;
    if (!_kitchenIngredients
        .any((e) => e.toLowerCase() == trimmed.toLowerCase())) {
      _kitchenIngredients.add(trimmed);
      notifyListeners();
      _persist(
        (prefs) =>
            prefs.setStringList(_keyKitchenIngredients, _kitchenIngredients),
      );
    }
  }

  void removeKitchenIngredient(String ingredient) {
    _kitchenIngredients.remove(ingredient);
    notifyListeners();
    _persist(
      (prefs) =>
          prefs.setStringList(_keyKitchenIngredients, _kitchenIngredients),
    );
  }

  void generateKitchenRecipe() {
    final items = _kitchenIngredients.isEmpty
        ? ['Chicken Breast', 'White Rice']
        : _kitchenIngredients;
    final hasEggs = items.any((i) => i.toLowerCase().contains('egg'));
    final hasFish = items.any((i) =>
        i.toLowerCase().contains('fish') ||
        i.toLowerCase().contains('bangus') ||
        i.toLowerCase().contains('tilapia'));

    if (hasFish) {
      _currentKitchenRecipe = KitchenRecipeResult(
        badgeLabel: '100% CONDITION SAFE',
        caloriesLabel: '~360 kcal',
        title: 'Steamed Ginger Fish & Rice Plate',
        ingredients: const [
          '180g fresh bangus or tilapia fillet',
          '2 cloves crushed garlic',
          '2 slices fresh ginger',
          '1 cup warm white rice',
          'Pinch of sea salt',
        ],
        steps: [
          '1. Prep Fish: Rinse 180g fresh bangus or tilapia fillet, pat dry, and check for any pin bones.',
          '2. Season Mildly: Rub fish lightly with 2 cloves crushed garlic, 2 slices fresh ginger, and a pinch of sea salt.',
          '3. Prepare Steamer: Bring water in a steamer pot (or covered skillet with a rack) to a gentle boil.',
          '4. Steam Fish: Place fish on a heatproof plate and steam covered for 7–9 minutes until opaque and easily flaked with a fork.',
          '5. Plate Rice: Scoop 1 cup warm white rice onto a serving plate.',
          '6. Serve Safely: Transfer steamed fish onto the plate—zero chili, zero vinegar, ${_veggiePreference == VeggiePreference.noVeggies ? 'zero veggies' : 'gentle seasoning'}—and pair with plain water.',
        ],
        missingItems: const ['Fresh ginger', 'Purified water'],
      );
    } else if (hasEggs) {
      _currentKitchenRecipe = KitchenRecipeResult(
        badgeLabel: '100% CONDITION SAFE',
        caloriesLabel: '~440 kcal',
        title: 'Steamed Garlic Chicken & Egg Rice Bowl',
        ingredients: [
          ...items,
          'Pinch of sea salt',
          'Splash of water',
        ],
        steps: [
          '1. Prep Chicken: Pat skinless chicken breast dry and slice into even strips.',
          '2. Season: Rub strips lightly with crushed garlic and a pinch of sea salt.',
          '3. Steam Chicken: Cook in a covered pan over medium-low heat with a splash of water for 7–8 minutes until tender.',
          '4. Soft-Boil Egg: Simmer 1 egg in a small pot of water for 6–7 minutes, cool in tap water, and peel.',
          '5. Assemble Bowl: Place 1 cup warm white rice in a bowl and top with the steamed garlic chicken.',
          '6. Finish & Serve: Add the halved soft-boiled egg—zero chili, zero citrus, zero veggies—and drink plain water.',
        ],
        missingItems: const ['Fresh ginger (optional)', 'Purified water'],
      );
    } else {
      _currentKitchenRecipe = KitchenRecipeResult(
        badgeLabel: '100% CONDITION SAFE',
        caloriesLabel: '~370 kcal',
        title: 'Poached ${items.first} & Warm Rice Bowl',
        ingredients: [
          ...items,
          '1 cup water',
          'Pinch of sea salt',
        ],
        steps: [
          '1. Prep Ingredients: Rinse and cut ${items.take(2).join(' and ')} into uniform, bite-sized pieces.',
          '2. Start Simmer: Bring 1 cup of water to a gentle simmer in a small pot over medium-low heat.',
          '3. Season Lightly: Add a small pinch of sea salt—no chili, vinegar, or citrus.',
          '4. Poach Gently: Add ingredients and simmer covered for 8–10 minutes until fully cooked and tender.',
          '5. Check & Drain: Verify doneness and transfer to a warm serving bowl with a little light broth.',
          '6. Serve Warm: Enjoy while warm and pair with a glass of plain drinking water.',
        ],
        missingItems: const ['Fresh buko (coconut)', 'Plain crackers'],
      );
    }
    notifyListeners();
  }

  void _persistMarketItems() {
    final encoded = jsonEncode(_marketItems.map((i) => i.toJson()).toList());
    _persist((prefs) => prefs.setString(_keyMarketItems, encoded));
  }

  // Market list actions
  void toggleMarketItem(String id) {
    final idx = _marketItems.indexWhere((item) => item.id == id);
    if (idx >= 0) {
      _marketItems[idx] =
          _marketItems[idx].copyWith(checked: !_marketItems[idx].checked);
      notifyListeners();
      _persistMarketItems();
    }
  }

  void addMarketItem(String name, {String category = 'Pantry Staples'}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    if (_marketItems.any((e) => e.name.toLowerCase() == trimmed.toLowerCase())) {
      return;
    }
    _marketItems.add(
      MarketChecklistItem(
        id: 'm-${DateTime.now().millisecondsSinceEpoch}-${_marketItems.length}',
        category: category,
        name: trimmed,
        checked: false,
      ),
    );
    notifyListeners();
    _persistMarketItems();
  }
}
