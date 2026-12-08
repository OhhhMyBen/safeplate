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
    final p = context.palette;
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final savedMatch = widget.state.savedGuides
            .where((g) => g.id == _guide.id)
            .firstOrNull;
        final isBookmarked = savedMatch?.isBookmarked ?? _guide.isBookmarked;

        return Scaffold(
          backgroundColor: p.background,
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
                          const SizedBox(width: AppSpacing.gutterSm),
                          Expanded(
                            child: Text(
                              _guide.isQuickItem
                                  ? widget.state.uiText(
                                      'Quick Fruit / Snack Check',
                                      'Mabilisang Pagsusuri',
                                    )
                                  : widget.state.uiText(
                                      'Food Safety Result',
                                      'Resulta ng Kaligtasan sa Pagkain',
                                    ),
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.titleLg(
                                color: p.onBackground,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          SafePlateCircleIconButton(
                            icon: isBookmarked
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                            iconColor:
                                isBookmarked ? p.accentText : p.onSurface,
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
                              style: AppTypography.headlineLg(
                                color: p.onBackground,
                              ),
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
                                    color: p.surface,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.full),
                                    border: Border.all(color: p.outline),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.local_fire_department_outlined,
                                        size: 16,
                                        color: p.warning,
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterXs,
                                      ),
                                      Flexible(
                                        child: Text(
                                          '~${_guide.caloriesKcal} kcal • ${_guide.portionLabel}',
                                          style: AppTypography.labelMd(
                                            color: p.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.gutterMd,
                                    vertical: AppSpacing.gutterXs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: p.surfaceVariant,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.full),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        widget.state.lastAnalysisUsedAi
                                            ? Icons.auto_awesome
                                            : Icons.offline_pin_outlined,
                                        size: 14,
                                        color: p.accentText,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        widget.state.lastAnalysisUsedAi
                                            ? 'Gemini AI'
                                            : 'Offline Rules',
                                        style: AppTypography.labelSm(
                                          color: p.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            if (_guide.isQuickItem &&
                                _guide.safePortionTip.isNotEmpty) ...[
                              SafePlateCard(
                                borderColor: p.primary,
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: p.primaryTint,
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.md,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.tips_and_updates_outlined,
                                        size: 20,
                                        color: p.onPrimaryTint,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.gutterMd),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'SAFE PORTION TIP',
                                            style: AppTypography.labelSm(
                                              color: p.accentText,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            _guide.safePortionTip,
                                            style: AppTypography.titleMd(
                                              color: p.onSurface,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.gutterLg),
                            ],

                            // Card 1: The Dos
                            SemanticAccentCard(
                              backgroundColor: p.primaryTint,
                              accentColor: p.primary,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        size: 22,
                                        color: p.onPrimaryTint,
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterSm,
                                      ),
                                      Expanded(
                                        child: Text(
                                          widget.state.uiText(
                                            'The Dos (How to make it safer)',
                                            'Mga Dapat Gawin (Para mas ligtas)',
                                          ),
                                          style: AppTypography.titleMd(
                                            color: p.onPrimaryTint,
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
                                              color: p.onPrimaryTint,
                                            ).copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                          Expanded(
                                            child: Text.rich(
                                              TextSpan(
                                                text: '${tip.boldLead} ',
                                                style: AppTypography.bodyMd(
                                                  color: p.onPrimaryTint,
                                                ).copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: tip.detail,
                                                    style: AppTypography.bodyMd(
                                                      color: p.onPrimaryTint,
                                                    ),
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
                              backgroundColor: p.dangerTint,
                              accentColor: p.danger,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.warning,
                                        size: 22,
                                        color: p.onDangerTint,
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterSm,
                                      ),
                                      Expanded(
                                        child: Text(
                                          widget.state.uiText(
                                            "The Don'ts (Triggers for ${_guide.conditions.join(' & ')})",
                                            "Mga Dapat Iwasan (${_guide.conditions.join(' & ')})",
                                          ),
                                          style: AppTypography.titleMd(
                                            color: p.onDangerTint,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  ..._guide.donts.map((tip) {
                                    final tagStyle = _dontTagStyle(
                                      p,
                                      tip.conditionTag,
                                    );
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.gutterMd,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (tip.conditionTag.isNotEmpty) ...[
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: AppSpacing.gutterSm,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: tagStyle.bg,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadii.full,
                                                ),
                                                border: Border.all(
                                                  color: tagStyle.border,
                                                ),
                                              ),
                                              child: Text(
                                                tip.conditionTag,
                                                style: AppTypography.labelSm(
                                                  color: tagStyle.fg,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(
                                              height: AppSpacing.gutterXs,
                                            ),
                                          ],
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '• ',
                                                style: AppTypography.bodyMd(
                                                  color: p.onDangerTint,
                                                ).copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Expanded(
                                                child: Text(
                                                  tip.text,
                                                  style: AppTypography.bodyMd(
                                                    color: p.onDangerTint,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            // Card 3: Local Smart Swap
                            SafePlateCard(
                              borderColor: p.primary,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _guide.smartSwap.savingsLabel,
                                    style: AppTypography.labelMd(
                                      color: p.accentText,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  Text(
                                    _guide.smartSwap.title,
                                    style: AppTypography.titleLg(
                                      color: p.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Text(
                                    _guide.smartSwap.description,
                                    style: AppTypography.bodyMd(
                                      color: p.textSecondary,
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
                                              color: p.surfaceVariant,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadii.full,
                                              ),
                                            ),
                                            child: Text(
                                              ing,
                                              style: AppTypography.labelSm(
                                                color: p.onSurfaceVariant,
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

                            if (!_guide.isQuickItem) ...[
                              // Card 3.5: Ingredients (Separate Card)
                              SafePlateCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.shopping_basket_outlined,
                                          size: 20,
                                          color: p.accentText,
                                        ),
                                        const SizedBox(
                                          width: AppSpacing.gutterSm,
                                        ),
                                        Expanded(
                                          child: Text(
                                            widget.state.uiText(
                                              'Ingredients',
                                              'Mga Sangkap',
                                            ),
                                            style: AppTypography.titleMd(
                                              color: p.onSurface,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.gutterMd),
                                    Wrap(
                                      spacing: AppSpacing.gutterXs,
                                      runSpacing: AppSpacing.gutterXs,
                                      children: _guide.ingredients
                                          .map(
                                            (ing) => Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: AppSpacing.gutterSm,
                                                vertical: AppSpacing.gutterXs,
                                              ),
                                              decoration: BoxDecoration(
                                                color: p.primaryTint,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadii.full,
                                                ),
                                              ),
                                              child: Text(
                                                ing,
                                                style: AppTypography.labelSm(
                                                  color: p.onPrimaryTint,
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

                              // Card 3.6: How to Cook It (Separate Card, Step-by-Step)
                              SafePlateCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.soup_kitchen_outlined,
                                          size: 20,
                                          color: p.accentText,
                                        ),
                                        const SizedBox(
                                          width: AppSpacing.gutterSm,
                                        ),
                                        Expanded(
                                          child: Text(
                                            widget.state.uiText(
                                              'How to Cook It',
                                              'Paano Lutuin',
                                            ),
                                            style: AppTypography.titleMd(
                                              color: p.onSurface,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.gutterMd),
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
                                                  width: 22,
                                                  height: 22,
                                                  margin: const EdgeInsets.only(
                                                    top: 1,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: p.primaryTint,
                                                    shape: BoxShape.circle,
                                                  ),
                                                  alignment: Alignment.center,
                                                  child: Text(
                                                    '${entry.key + 1}',
                                                    style:
                                                        AppTypography.labelSm(
                                                      color: p.onPrimaryTint,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.gutterSm,
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    entry.value.replaceFirst(
                                                      RegExp(r'^\d+\.\s*'),
                                                      '',
                                                    ),
                                                    style: AppTypography.bodyMd(
                                                      color: p.onSurface,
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
                            ],

                            // Card 4: Check a Side Dish
                            SafePlateCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Check a Side Dish or Drink',
                                    style: AppTypography.titleMd(
                                      color: p.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  Text(
                                    "Enter a side dish name to see if it's safe or needs moderation.",
                                    style: AppTypography.bodySm(
                                      color: p.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _sideDishController,
                                          style: AppTypography.bodyMd(
                                            color: p.onSurface,
                                          ),
                                          onSubmitted: (_) => _checkSideDish(),
                                          decoration: safePlateInputDecoration(
                                            context,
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
                                          backgroundColor: p.primary,
                                          foregroundColor: p.onPrimary,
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
                                            color: p.onPrimary,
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
                                            ? p.warningTint
                                            : p.primaryTint,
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
                                                ? p.onWarningTint
                                                : p.onPrimaryTint,
                                          ).copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: _sideDishResult,
                                              style: AppTypography.bodySm(
                                                color: _sideDishIsTrigger
                                                    ? p.onWarningTint
                                                    : p.onPrimaryTint,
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
                      decoration: BoxDecoration(
                        color: p.surface,
                        border: Border(
                          top: BorderSide(color: p.outline),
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
                              label: widget.state.isAnalyzing
                                  ? 'Updating...'
                                  : 'Regenerate',
                              icon: Icons.refresh,
                              fullWidth: true,
                              onPressed: widget.state.isAnalyzing
                                  ? null
                                  : () async {
                                      final updated = await widget.state
                                          .analyzeFoodAsync(
                                        dishName: _guide.dishTitle,
                                      );
                                      if (!mounted) return;
                                      setState(() => _guide = updated);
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
                                  SnackBar(
                                    content: Text(
                                      'Guide saved offline to your library.',
                                      style: AppTypography.bodyMd(
                                        color: p.onPrimaryTint,
                                      ),
                                    ),
                                    backgroundColor: p.primaryTint,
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

  ({Color bg, Color fg, Color border}) _dontTagStyle(
    SafePlatePalette p,
    String tag,
  ) {
    final lower = tag.toLowerCase();
    if (lower.contains('high blood pressure') || lower.contains('sodium')) {
      return (
        bg: p.danger.withValues(alpha: 0.20),
        fg: p.onDangerTint,
        border: p.danger.withValues(alpha: 0.45),
      );
    }
    if (lower.contains('gerd') ||
        lower.contains('acid') ||
        lower.contains('fat')) {
      return (
        bg: p.warningTint,
        fg: p.onWarningTint,
        border: p.warning.withValues(alpha: 0.5),
      );
    }
    if (lower.contains('kidney') || lower.contains('oxalate')) {
      return (
        bg: p.surface,
        fg: p.onSurface,
        border: p.outline,
      );
    }
    return (
      bg: p.danger.withValues(alpha: 0.14),
      fg: p.onDangerTint,
      border: p.danger.withValues(alpha: 0.35),
    );
  }
}
