import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../services/connectivity_probe.dart';

enum ConnectivityStatus { checking, online, offline }

class SafePlateState extends ChangeNotifier {
  SafePlateState({
    Future<bool> Function()? connectivityProbe,
    ConnectivityStatus initialConnectivity = ConnectivityStatus.checking,
  })  : _connectivityProbe = connectivityProbe ?? (() => probeInternetConnection()),
        _connectivityStatus = initialConnectivity;

  final Future<bool> Function() _connectivityProbe;
  ConnectivityStatus _connectivityStatus;
  bool _isCheckingConnectivity = false;

  // Onboarding & Navigation
  bool _hasCompletedSetup = false;
  int _selectedTabIndex = 0;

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
  String _apiKey = 'AIzaSyDemoKeySafePlate123';
  String _selectedModel = 'Gemini 2.5 Flash (Fast & Free-Tier Friendly)';

  // Hydration
  int _hydrationGlasses = 5;
  final int _hydrationTarget = 8;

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
        FoodTipItem(
          boldLead: 'Skip calamansi or chili soy dip',
          detail: 'citrus and capsaicin irritate both GERD lining and bladder.',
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
        'Pat chicken breast dry and rub with crushed garlic and a pinch of salt.',
        'Grill or pan-sear with a splash of water for 5–6 minutes per side until cooked through without charring.',
        'Brush lightly with calamansi-free soy glaze and serve over warm steamed white rice.',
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
        FoodTipItem(
          boldLead: 'Skip iced coffee',
          detail: '— caffeine irritates the bladder & triggers acid reflux.',
        ),
        FoodTipItem(
          boldLead: 'Avoid spicy chili coating',
          detail: '— capsaicin directly aggravates GERD lining.',
        ),
        FoodTipItem(
          boldLead: 'Limit salty gravy',
          detail: '— high sodium increases urinary irritation.',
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
        'Remove any skin and visible fat from the chicken breast, then season lightly with garlic and a pinch of salt.',
        'Pan-grill or steam over medium-low heat with 1 tbsp water for 6–8 minutes until tender and oil-free.',
        'Serve with plain steamed rice and pair with plain water instead of iced coffee.',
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
        FoodTipItem(
          boldLead: 'Avoid drinking sour broth alone',
          detail: '— high tamarind acidity can trigger reflux.',
        ),
        FoodTipItem(
          boldLead: 'Skip patis with chili',
          detail: '— fermented fish sauce + spice worsens irritation.',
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
        'Simmer lean pork cubes in 2 cups water with fresh ginger for 20–25 minutes, skimming any surface foam.',
        'Season lightly with sea salt—skip tamarind mix, vinegar, and chili.',
        'Serve warm broth and tender pork alongside steamed white rice.',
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
      'Slice skinless chicken breast into strips and rub lightly with crushed garlic and a pinch of salt.',
      'Steam or pan-poach chicken with a splash of water for 8 minutes until tender and oil-free.',
      'Serve over warm white rice topped with a soft-boiled egg—zero chili, zero citrus, zero veggies.',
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
  bool get hasCompletedSetup => _hasCompletedSetup;
  int get selectedTabIndex => _selectedTabIndex;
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
  }

  void reopenSetup() {
    _hasCompletedSetup = false;
    notifyListeners();
  }

  void setTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setAge(int age) {
    if (age > 0 && age < 130) {
      _age = age;
      notifyListeners();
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

  void toggleCondition(String condition, [bool? value]) {
    final current = _conditions[condition] ?? false;
    _conditions[condition] = value ?? !current;
    _syncSelectedCareCondition();
    notifyListeners();
  }

  void removeCondition(String condition) {
    if (_conditions.containsKey(condition)) {
      _conditions[condition] = false;
      _syncSelectedCareCondition();
      notifyListeners();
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
  }

  void setVeggiePreference(VeggiePreference pref) {
    _veggiePreference = pref;
    notifyListeners();
  }

  void setLocation(String loc) {
    if (loc.trim().isNotEmpty) {
      _location = loc.trim();
      notifyListeners();
    }
  }

  void setApiKey(String key) {
    _apiKey = key.trim();
    notifyListeners();
  }

  void setSelectedModel(String model) {
    _selectedModel = model;
    notifyListeners();
  }

  void addHydration(int glasses) {
    _hydrationGlasses = (_hydrationGlasses + glasses).clamp(0, _hydrationTarget);
    notifyListeners();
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

    final hasTrigger = lower.contains('spicy') ||
        lower.contains('fried') ||
        lower.contains('coffee') ||
        lower.contains('chili') ||
        lower.contains('soda') ||
        lower.contains('vinegar') ||
        lower.contains('sour');

    final isExtreme = lower.contains('chili') && lower.contains('coffee') &&
        lower.contains('soda');

    final verdict = isExtreme
        ? SafetyVerdict.avoid
        : (hasTrigger ? SafetyVerdict.moderation : SafetyVerdict.safe);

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
      dos: hasTrigger
          ? const [
              FoodTipItem(
                boldLead: 'Remove crispy skin',
                detail: 'to cut excess grease and slow stomach acid buildup.',
              ),
              FoodTipItem(
                boldLead: 'Pair with plain steamed rice',
                detail: 'to buffer acidity and keep the meal gentle.',
              ),
              FoodTipItem(
                boldLead: 'Drink 1 glass of plain water',
                detail: 'before eating to support urinary tract hydration.',
              ),
            ]
          : const [
              FoodTipItem(
                boldLead: 'Keep cooking method simple',
                detail: 'steamed, boiled, or lightly grilled stays gentle.',
              ),
              FoodTipItem(
                boldLead: 'Drink 1 glass of plain water',
                detail: 'alongside your meal to support steady hydration.',
              ),
            ],
      donts: hasTrigger
          ? const [
              FoodTipItem(
                boldLead: 'Skip iced coffee',
                detail: '— caffeine irritates the bladder & triggers acid reflux.',
              ),
              FoodTipItem(
                boldLead: 'Avoid spicy chili coating',
                detail: '— capsaicin directly aggravates GERD lining.',
              ),
              FoodTipItem(
                boldLead: 'Limit salty gravy',
                detail: '— high sodium increases urinary irritation.',
              ),
            ]
          : const [
              FoodTipItem(
                boldLead: 'Avoid adding chili or calamansi dip',
                detail: '— sudden acid or spice can trigger reflux.',
              ),
            ],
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
              'Trim visible fat and remove crispy skin or heavy breading before cooking.',
              'Season lightly with crushed garlic and a pinch of salt—skip chili, vinegar, and calamansi.',
              'Steam, boil, or lightly grill with a splash of water for 6–8 minutes until tender and oil-free.',
              'Serve with warm steamed white rice and a glass of plain water.',
            ]
          : [
              'Prepare $cleanDish using gentle heat—steam, boil, or lightly grill without deep-frying.',
              'Season mildly with garlic or ginger, avoiding acidic dips and excess salt.',
              'Plate with warm steamed rice and sip plain water alongside your meal.',
            ],
    );

    return newGuide;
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
  }

  void clearSavedHistory() {
    _savedGuides.clear();
    notifyListeners();
  }

  // Kitchen actions
  void addKitchenIngredient(String ingredient) {
    final trimmed = ingredient.trim();
    if (trimmed.isEmpty) return;
    if (!_kitchenIngredients
        .any((e) => e.toLowerCase() == trimmed.toLowerCase())) {
      _kitchenIngredients.add(trimmed);
      notifyListeners();
    }
  }

  void removeKitchenIngredient(String ingredient) {
    _kitchenIngredients.remove(ingredient);
    notifyListeners();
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
          'Season fresh fish fillet lightly with crushed garlic and a pinch of salt.',
          'Steam for 7–9 minutes until flaky, keeping it completely oil-free.',
          'Serve with warm white rice—zero chili, zero vinegar, ${_veggiePreference == VeggiePreference.noVeggies ? 'zero veggies' : 'gentle seasoning'}.',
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
          'Slice skinless chicken breast into strips and rub lightly with crushed garlic and a pinch of salt.',
          'Steam or pan-poach chicken with a splash of water for 8 minutes until tender and oil-free.',
          'Serve over warm white rice topped with a soft-boiled egg—zero chili, zero citrus, zero veggies.',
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
          'Prepare ${items.take(2).join(' and ')} with a light pinch of salt and no chili or citrus.',
          'Simmer gently in water for 8–10 minutes to keep fats low and digestion easy.',
          'Serve warm and pair with a glass of plain water.',
        ],
        missingItems: const ['Fresh buko (coconut)', 'Plain crackers'],
      );
    }
    notifyListeners();
  }

  // Market list actions
  void toggleMarketItem(String id) {
    final idx = _marketItems.indexWhere((item) => item.id == id);
    if (idx >= 0) {
      _marketItems[idx] =
          _marketItems[idx].copyWith(checked: !_marketItems[idx].checked);
      notifyListeners();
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
  }
}
