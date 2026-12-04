import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import '../widgets/safeplate_widgets.dart';

class FoodSafetyResultScreen extends StatefulWidget {
  const FoodSafetyResultScreen({
    super.key,
    required this.state,
    required this.initialGuide,
  });

  final SafePlateState state;
  final FoodSafetyGuide initialGuide;

  @override
  State<FoodSafetyResultScreen> createState() => _FoodSafetyResultScreenState();
}

class _FoodSafetyResultScreenState extends State<FoodSafetyResultScreen> {
  late FoodSafetyGuide _guide;
  final _sideDishController = TextEditingController();
  String? _sideDishResult;
  bool _sideDishIsTrigger = false;

  @override
  void initState() {
    super.initState();
    _guide = widget.initialGuide;
  }

  @override
  void dispose() {
    _sideDishController.dispose();
    super.dispose();
  }

  void _checkSideDish() {
    final val = _sideDishController.text.trim();
    if (val.isEmpty) return;
    final lower = val.toLowerCase();
    final isTrigger = lower.contains('chili') ||
        lower.contains('coffee') ||
        lower.contains('soda') ||
        lower.contains('vinegar') ||
        lower.contains('calamansi') ||
        lower.contains('gravy');
    setState(() {
      _sideDishIsTrigger = isTrigger;
      _sideDishResult = isTrigger
          ? '$val can irritate Acidic / GERD & UTI — use sparingly or swap for plain water.'
          : '$val is gentle on stomach acidity and urinary tract.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final savedMatch = widget.state.savedGuides
            .where((g) => g.id == _guide.id)
            .firstOrNull;
        final isBookmarked = savedMatch?.isBookmarked ?? _guide.isBookmarked;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    // Top Navigation
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageMargin,
                        AppSpacing.gutterLg,
                        AppSpacing.pageMargin,
                        AppSpacing.gutterMd,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SafePlateCircleIconButton(
                            icon: Icons.arrow_back,
                            tooltip: 'Go back',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          Text(
                            'Food Safety Result',
                            style: AppTypography.titleLg(),
                          ),
                          SafePlateCircleIconButton(
                            icon: isBookmarked
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            iconColor: isBookmarked
                                ? AppColors.emeraldText
                                : AppColors.onSurface,
                            tooltip: 'Bookmark food guide',
                            onPressed: () {
                              widget.state.toggleBookmarkGuide(_guide);
                              setState(() {
                                _guide = _guide.copyWith(
                                  isBookmarked: !isBookmarked,
                                );
                              });
                            },
                          ),
                        ],
                      ),
                    ),

                    // Scrollable Body
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageMargin,
                          0,
                          AppSpacing.pageMargin,
                          AppSpacing.section,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Meal Header & Verdict Banner
                            Text(
                              _guide.dishTitle,
                              style: AppTypography.headlineLg(),
                            ),
                            const SizedBox(height: AppSpacing.gutterMd),
                            Wrap(
                              spacing: AppSpacing.gutterSm,
                              runSpacing: AppSpacing.gutterSm,
                              children: [
                                VerdictBadge(
                                  verdict: _guide.verdict,
                                  expandedBanner: true,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.gutterMd,
                                    vertical: AppSpacing.gutterXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.full),
                                    border:
                                        Border.all(color: AppColors.outline),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.local_fire_department_outlined,
                                        size: 16,
                                        color: AppColors.warning,
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterXs,
                                      ),
                                      Text(
                                        '~${_guide.caloriesKcal} kcal • ${_guide.portionLabel}',
                                        style: AppTypography.labelMd(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            // Card 1: The Dos
                            SemanticAccentCard(
                              backgroundColor: AppColors.primaryTint,
                              accentColor: AppColors.freshEmerald,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        size: 22,
                                        color: AppColors.onPrimaryTint,
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterSm,
                                      ),
                                      Expanded(
                                        child: Text(
                                          'The Dos (How to make it safer)',
                                          style: AppTypography.titleMd(
                                            color: AppColors.onPrimaryTint,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  ..._guide.dos.map(
                                    (tip) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.gutterSm,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '• ',
                                            style: AppTypography.bodyMd(
                                              color: AppColors.emeraldText,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text.rich(
                                              TextSpan(
                                                text: '${tip.boldLead} ',
                                                style: AppTypography.bodyMd()
                                                    .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: tip.detail,
                                                    style:
                                                        AppTypography.bodyMd(),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            // Card 2: The Don'ts
                            SemanticAccentCard(
                              backgroundColor: AppColors.dangerTint,
                              accentColor: AppColors.danger,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.warning,
                                        size: 22,
                                        color: AppColors.onDangerTint,
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterSm,
                                      ),
                                      Expanded(
                                        child: Text(
                                          "The Don'ts (Triggers for ${_guide.conditions.join(' & ')})",
                                          style: AppTypography.titleMd(
                                            color: AppColors.onDangerTint,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  ..._guide.donts.map(
                                    (tip) => Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.gutterSm,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '• ',
                                            style: AppTypography.bodyMd(
                                              color: AppColors.onDangerTint,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text.rich(
                                              TextSpan(
                                                text: '${tip.boldLead} ',
                                                style: AppTypography.bodyMd()
                                                    .copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: tip.detail,
                                                    style:
                                                        AppTypography.bodyMd(),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            // Card 3: Local Smart Swap
                            SafePlateCard(
                              borderColor: AppColors.freshEmerald,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _guide.smartSwap.savingsLabel,
                                    style: AppTypography.labelMd(
                                      color: AppColors.emeraldText,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  Text(
                                    _guide.smartSwap.title,
                                    style: AppTypography.titleLg(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Text(
                                    _guide.smartSwap.description,
                                    style: AppTypography.bodyMd(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  Wrap(
                                    spacing: AppSpacing.gutterXs,
                                    runSpacing: AppSpacing.gutterXs,
                                    children: _guide.smartSwap.ingredients
                                        .map(
                                          (ing) => Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.gutterSm,
                                              vertical: AppSpacing.gutterXs,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.surfaceVariant,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadii.full,
                                              ),
                                            ),
                                            child: Text(
                                              ing,
                                              style: AppTypography.labelSm(
                                                color:
                                                    AppColors.onSurfaceVariant,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            // Card 3.5: Ingredients & How to Cook It
                            SafePlateCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.restaurant_menu_outlined,
                                        size: 20,
                                        color: AppColors.emeraldText,
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterSm,
                                      ),
                                      Expanded(
                                        child: Text(
                                          'Ingredients & How to Cook It',
                                          style: AppTypography.titleMd(),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  Text(
                                    'Ingredients',
                                    style: AppTypography.labelMd(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Wrap(
                                    spacing: AppSpacing.gutterXs,
                                    runSpacing: AppSpacing.gutterXs,
                                    children: _guide.ingredients
                                        .map(
                                          (ing) => Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppSpacing.gutterSm,
                                              vertical: AppSpacing.gutterXs,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.primaryTint,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadii.full,
                                              ),
                                            ),
                                            child: Text(
                                              ing,
                                              style: AppTypography.labelSm(
                                                color: AppColors.onPrimaryTint,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  Text(
                                    'How to Cook It',
                                    style: AppTypography.labelMd(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  ..._guide.cookingSteps.asMap().entries.map(
                                        (entry) => Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: AppSpacing.gutterSm,
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                width: 20,
                                                height: 20,
                                                margin: const EdgeInsets.only(
                                                  top: 2,
                                                ),
                                                decoration: const BoxDecoration(
                                                  color: AppColors.primaryTint,
                                                  shape: BoxShape.circle,
                                                ),
                                                alignment: Alignment.center,
                                                child: Text(
                                                  '${entry.key + 1}',
                                                  style: AppTypography.labelSm(
                                                    color:
                                                        AppColors.onPrimaryTint,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.gutterSm,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  entry.value,
                                                  style: AppTypography.bodyMd(),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            // Card 4: Check a Side Dish
                            SafePlateCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Check a Side Dish or Drink',
                                    style: AppTypography.titleMd(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  Text(
                                    "Enter a side dish name to see if it's safe or needs moderation.",
                                    style: AppTypography.bodySm(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _sideDishController,
                                          style: AppTypography.bodyMd(),
                                          onSubmitted: (_) => _checkSideDish(),
                                          decoration: safePlateInputDecoration(
                                            hintText:
                                                'e.g., Steamed Rice, Buko Juice, Chili Dip',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterSm,
                                      ),
                                      ElevatedButton(
                                        onPressed: _checkSideDish,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              AppColors.freshEmerald,
                                          foregroundColor:
                                              AppColors.onFreshEmerald,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppSpacing.gutterLg,
                                            vertical: 14,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              AppRadii.md,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          'Check',
                                          style: AppTypography.labelMd(
                                            color: AppColors.onFreshEmerald,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (_sideDishResult != null) ...[
                                    const SizedBox(height: AppSpacing.gutterSm),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(
                                        AppSpacing.gutterMd,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _sideDishIsTrigger
                                            ? AppColors.warningTint
                                            : AppColors.primaryTint,
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.md,
                                        ),
                                      ),
                                      child: Text.rich(
                                        TextSpan(
                                          text: _sideDishIsTrigger
                                              ? 'MODERATION / LIMIT: '
                                              : 'SAFE TO PAIR: ',
                                          style: AppTypography.bodySm(
                                            color: _sideDishIsTrigger
                                                ? AppColors.onWarningTint
                                                : AppColors.onPrimaryTint,
                                          ).copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: _sideDishResult,
                                              style: AppTypography.bodySm(
                                                color: _sideDishIsTrigger
                                                    ? AppColors.onWarningTint
                                                    : AppColors.onPrimaryTint,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom Action Bar
                    Container(
                      decoration: const BoxDecoration(
                        color: AppColors.surface,
                        border: Border(
                          top: BorderSide(color: AppColors.outline),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageMargin,
                        vertical: AppSpacing.gutterMd,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: SafePlateSecondaryButton(
                              label: 'Regenerate',
                              icon: Icons.refresh,
                              fullWidth: true,
                              onPressed: () {
                                setState(() {
                                  _guide = widget.state.analyzeFood(
                                    dishName: _guide.dishTitle,
                                  );
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterMd),
                          Expanded(
                            child: SafePlatePrimaryButton(
                              label: 'Save Guide Offline',
                              icon: Icons.download_for_offline_outlined,
                              onPressed: () {
                                widget.state.saveGuideOffline(_guide);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Guide saved offline to your library.',
                                    ),
                                    backgroundColor: AppColors.onPrimaryTint,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
