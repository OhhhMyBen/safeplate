import 'package:flutter/material.dart';

enum SafetyVerdict { safe, moderation, avoid }

enum VeggiePreference { lovesVeggies, minimal, noVeggies }

extension VeggiePreferenceX on VeggiePreference {
  String get shortLabel {
    switch (this) {
      case VeggiePreference.lovesVeggies:
        return 'Loves Veggies';
      case VeggiePreference.minimal:
        return 'Minimal';
      case VeggiePreference.noVeggies:
        return 'No Veggies';
    }
  }

  String get dropdownLabel {
    switch (this) {
      case VeggiePreference.lovesVeggies:
        return 'Loves Veggies';
      case VeggiePreference.minimal:
        return 'Minimal Veggies';
      case VeggiePreference.noVeggies:
        return 'No Veggies';
    }
  }
}

enum PortionSize { smallSnack, regularMeal, largeMeal }

extension PortionSizeX on PortionSize {
  String get label {
    switch (this) {
      case PortionSize.smallSnack:
        return 'Small Snack';
      case PortionSize.regularMeal:
        return '1 Regular Bowl/Plate';
      case PortionSize.largeMeal:
        return 'Large Meal';
    }
  }

  String get shortLabel {
    switch (this) {
      case PortionSize.smallSnack:
        return 'Small Snack';
      case PortionSize.regularMeal:
        return '1 Regular Meal';
      case PortionSize.largeMeal:
        return 'Large Meal';
    }
  }
}

class FoodTipItem {
  const FoodTipItem({required this.boldLead, required this.detail});
  final String boldLead;
  final String detail;

  Map<String, dynamic> toJson() => {
        'boldLead': boldLead,
        'detail': detail,
      };

  factory FoodTipItem.fromJson(Map<String, dynamic> json) => FoodTipItem(
        boldLead: (json['boldLead'] as String?) ?? '',
        detail: (json['detail'] as String?) ?? '',
      );
}

class FoodDontItem {
  const FoodDontItem({
    required this.text,
    required this.conditionTag,
  });

  final String text;
  final String conditionTag;

  Map<String, dynamic> toJson() => {
        'text': text,
        'conditionTag': conditionTag,
      };

  factory FoodDontItem.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('text') || json.containsKey('conditionTag')) {
      return FoodDontItem(
        text: (json['text'] as String?) ?? '',
        conditionTag: (json['conditionTag'] as String?) ?? 'Trigger Warning',
      );
    }
    // Backward compatibility with older saved guides using {boldLead, detail}
    final boldLead = (json['boldLead'] as String?) ?? '';
    final detail = (json['detail'] as String?) ?? '';
    final combined = detail.isEmpty
        ? boldLead
        : (boldLead.isEmpty ? detail : '$boldLead $detail');
    return FoodDontItem(
      text: combined.trim(),
      conditionTag: _inferConditionTag(boldLead),
    );
  }

  static String _inferConditionTag(String lead) {
    final lower = lead.toLowerCase();
    if (lower.contains('high blood pressure')) {
      return 'High Sodium • High Blood Pressure';
    }
    if (lower.contains('kidney')) {
      return 'High Oxalate • Kidney Stones';
    }
    if (lower.contains('uti')) {
      return 'Bladder Irritant • UTI';
    }
    if (lower.contains('acidic') || lower.contains('gerd')) {
      return 'High Acid • GERD';
    }
    return 'Trigger Warning';
  }
}

class LocalSmartSwap {
  const LocalSmartSwap({
    required this.savingsLabel,
    required this.title,
    required this.description,
    required this.ingredients,
  });

  final String savingsLabel;
  final String title;
  final String description;
  final List<String> ingredients;

  Map<String, dynamic> toJson() => {
        'savingsLabel': savingsLabel,
        'title': title,
        'description': description,
        'ingredients': ingredients,
      };

  factory LocalSmartSwap.fromJson(Map<String, dynamic> json) => LocalSmartSwap(
        savingsLabel: (json['savingsLabel'] as String?) ?? '',
        title: (json['title'] as String?) ?? '',
        description: (json['description'] as String?) ?? '',
        ingredients: List<String>.from(json['ingredients'] as List? ?? const []),
      );
}

class FoodSafetyGuide {
  const FoodSafetyGuide({
    required this.id,
    required this.dishTitle,
    required this.verdict,
    required this.caloriesKcal,
    required this.portionLabel,
    required this.conditions,
    required this.dateLabel,
    required this.dos,
    required this.donts,
    required this.smartSwap,
    required this.ingredients,
    required this.cookingSteps,
    this.isBookmarked = false,
    this.isQuickItem = false,
    this.safePortionTip = '',
  });

  final String id;
  final String dishTitle;
  final SafetyVerdict verdict;
  final int caloriesKcal;
  final String portionLabel;
  final List<String> conditions;
  final String dateLabel;
  final List<FoodTipItem> dos;
  final List<FoodDontItem> donts;
  final LocalSmartSwap smartSwap;
  final List<String> ingredients;
  final List<String> cookingSteps;
  final bool isBookmarked;
  final bool isQuickItem;
  final String safePortionTip;

  FoodSafetyGuide copyWith({
    bool? isBookmarked,
    bool? isQuickItem,
    String? safePortionTip,
  }) {
    return FoodSafetyGuide(
      id: id,
      dishTitle: dishTitle,
      verdict: verdict,
      caloriesKcal: caloriesKcal,
      portionLabel: portionLabel,
      conditions: conditions,
      dateLabel: dateLabel,
      dos: dos,
      donts: donts,
      smartSwap: smartSwap,
      ingredients: ingredients,
      cookingSteps: cookingSteps,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      isQuickItem: isQuickItem ?? this.isQuickItem,
      safePortionTip: safePortionTip ?? this.safePortionTip,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'dishTitle': dishTitle,
        'verdict': verdict.name,
        'caloriesKcal': caloriesKcal,
        'portionLabel': portionLabel,
        'conditions': conditions,
        'dateLabel': dateLabel,
        'dos': dos.map((e) => e.toJson()).toList(),
        'donts': donts.map((e) => e.toJson()).toList(),
        'smartSwap': smartSwap.toJson(),
        'ingredients': ingredients,
        'cookingSteps': cookingSteps,
        'isBookmarked': isBookmarked,
        'isQuickItem': isQuickItem,
        'safePortionTip': safePortionTip,
      };

  factory FoodSafetyGuide.fromJson(Map<String, dynamic> json) {
    final verdictName = json['verdict'] as String?;
    final verdict = SafetyVerdict.values.firstWhere(
      (v) => v.name == verdictName,
      orElse: () => SafetyVerdict.moderation,
    );
    return FoodSafetyGuide(
      id: (json['id'] as String?) ?? '',
      dishTitle: (json['dishTitle'] as String?) ?? '',
      verdict: verdict,
      caloriesKcal: (json['caloriesKcal'] as int?) ?? 0,
      portionLabel: (json['portionLabel'] as String?) ?? '',
      conditions: List<String>.from(json['conditions'] as List? ?? const []),
      dateLabel: (json['dateLabel'] as String?) ?? '',
      dos: (json['dos'] as List? ?? const [])
          .map((e) => FoodTipItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      donts: (json['donts'] as List? ?? const [])
          .map((e) => FoodDontItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      smartSwap: LocalSmartSwap.fromJson(
        Map<String, dynamic>.from(json['smartSwap'] as Map? ?? const {}),
      ),
      ingredients: List<String>.from(json['ingredients'] as List? ?? const []),
      cookingSteps:
          List<String>.from(json['cookingSteps'] as List? ?? const []),
      isBookmarked: (json['isBookmarked'] as bool?) ?? false,
      isQuickItem: (json['isQuickItem'] as bool?) ?? false,
      safePortionTip: (json['safePortionTip'] as String?) ?? '',
    );
  }
}

class GuideLineItem {
  const GuideLineItem({required this.icon, required this.text});
  final IconData icon;
  final String text;
}

class ConditionCareData {
  const ConditionCareData({
    required this.conditionName,
    required this.dos,
    required this.donts,
    required this.recoveryHabits,
    required this.redFlagIntro,
    required this.redFlags,
  });

  final String conditionName;
  final List<GuideLineItem> dos;
  final List<GuideLineItem> donts;
  final List<GuideLineItem> recoveryHabits;
  final String redFlagIntro;
  final List<String> redFlags;
}

class MarketChecklistItem {
  const MarketChecklistItem({
    required this.id,
    required this.category,
    required this.name,
    this.checked = false,
  });

  final String id;
  final String category;
  final String name;
  final bool checked;

  MarketChecklistItem copyWith({bool? checked}) {
    return MarketChecklistItem(
      id: id,
      category: category,
      name: name,
      checked: checked ?? this.checked,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'category': category,
        'name': name,
        'checked': checked,
      };

  factory MarketChecklistItem.fromJson(Map<String, dynamic> json) =>
      MarketChecklistItem(
        id: (json['id'] as String?) ?? '',
        category: (json['category'] as String?) ?? 'Pantry Staples',
        name: (json['name'] as String?) ?? '',
        checked: (json['checked'] as bool?) ?? false,
      );
}

class KitchenRecipeResult {
  const KitchenRecipeResult({
    required this.badgeLabel,
    required this.caloriesLabel,
    required this.title,
    required this.ingredients,
    required this.steps,
    required this.missingItems,
  });

  final String badgeLabel;
  final String caloriesLabel;
  final String title;
  final List<String> ingredients;
  final List<String> steps;
  final List<String> missingItems;
}

class SafeMealIdeaItem {
  const SafeMealIdeaItem({
    required this.category,
    required this.dishName,
    required this.sideDish,
    required this.caloriesLabel,
    required this.description,
  });

  final String category;
  final String dishName;
  final String sideDish;
  final String caloriesLabel;
  final String description;
}
