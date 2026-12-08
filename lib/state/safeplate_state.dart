import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/safeplate_models.dart';
import '../services/connectivity_probe.dart';
import '../services/gemini_service.dart';
import '../theme/safeplate_theme.dart';

enum ConnectivityStatus { checking, online, offline }

class SafePlateState extends ChangeNotifier {
  SafePlateState({
    Future<bool> Function()? connectivityProbe,
    ConnectivityStatus initialConnectivity = ConnectivityStatus.checking,
    DateTime Function()? clock,
    GeminiService? geminiService,
  })  : _connectivityProbe =
            connectivityProbe ?? (() => probeInternetConnection()),
        _connectivityStatus = initialConnectivity,
        _clock = clock ?? DateTime.now,
        _geminiService = geminiService ?? GeminiService();

  final Future<bool> Function() _connectivityProbe;
  final DateTime Function() _clock;
  final GeminiService _geminiService;
  ConnectivityStatus _connectivityStatus;
  bool _isCheckingConnectivity = false;
  bool _isAnalyzing = false;
  bool _lastAnalysisUsedAi = false;

  // Onboarding & Navigation & Theme
  bool _hasCompletedSetup = false;
  int _selectedTabIndex = 0;
  SafePlateThemeMode _themeMode = SafePlateThemeMode.emeraldLight;
  double _textScale = 1.0;

  static const String _keyHasCompletedSetup = 'safeplate_has_completed_setup';
  static const String _keyApiKey = 'safeplate_gemini_api_key';
  static const String _keyAge = 'safeplate_user_age';
  static const String _keyLocation = 'safeplate_user_location';
  static const String _keyVeggiePreference = 'safeplate_veggie_preference';
  static const String _keyThemeMode = 'safeplate_theme_mode';
  static const String _keyTextScale = 'safeplate_text_scale';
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
      _apiKey = prefs.getString(_keyApiKey) ?? '';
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
    _persist((prefs) => prefs.setString(_keyApiKey, _apiKey));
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

    final active = activeConditions;
    final hasGerd = active.any((c) => c.startsWith('Acidic'));
    final hasUti = active.contains('UTI');
    final hasHbp = active.contains('High Blood Pressure');
    final hasKidney = active.contains('Kidney Stones');

    final hasAcidSpice = lower.contains('spicy') ||
        lower.contains('chili') ||
        lower.contains('vinegar') ||
        lower.contains('sour') ||
        lower.contains('sinigang') ||
        lower.contains('calamansi');
    final hasCaffeineSoda = lower.contains('coffee') ||
        lower.contains('caffeine') ||
        lower.contains('soda') ||
        lower.contains('cola') ||
        lower.contains('energy drink');
    final hasGrease = lower.contains('fried') ||
        lower.contains('crispy skin') ||
        lower.contains('chicharon') ||
        lower.contains('greasy');
    final hasSevereSodium = lower.contains('bagoong') ||
        lower.contains('daing') ||
        lower.contains('tuyo') ||
        lower.contains('instant noodles') ||
        lower.contains('canned') ||
        lower.contains('chicharon') ||
        (lower.contains('patis') && lower.contains('soy sauce'));
    final hasModerateSodium = hasSevereSodium ||
        lower.contains('soy sauce') ||
        lower.contains('patis') ||
        lower.contains('salty') ||
        lower.contains('noodles') ||
        lower.contains('gravy') ||
        lower.contains('adobo');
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

    final newGuide = FoodSafetyGuide(
      id: 'guide-${DateTime.now().millisecondsSinceEpoch}',
      dishTitle: combined,
      verdict: verdict,
      caloriesKcal: baseKcal,
      portionLabel: _selectedPortion.shortLabel,
      conditions: activeConds.isEmpty ? ['General'] : activeConds,
      dateLabel: 'Today',
      isBookmarked: false,
      dos: dos,
      donts: donts,
      smartSwap: LocalSmartSwap(
        savingsLabel: hasTrigger
            ? 'LOCAL SMART SWAP • SAVES ~310 KCAL'
            : 'LOCAL SMART SWAP • BALANCED OPTION',
        title: 'Grilled Garlic Chicken Breast with Steamed Rice (~370 kcal)',
        description:
            'Easy to find or cook locally in $shortLocation, ${_veggiePreference == VeggiePreference.noVeggies ? 'zero vegetables included, ' : ''}gentle on stomach acidity and urinary tract.',
        ingredients: const [
          'Chicken breast',
          'Garlic',
          'Steamed white rice',
          'Calamansi-free soy glaze',
        ],
      ),
      ingredients: hasTrigger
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
            ],
      cookingSteps: hasTrigger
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
            ],
    );

    return newGuide;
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
