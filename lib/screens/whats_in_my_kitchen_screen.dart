import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import '../widgets/safeplate_widgets.dart';
import 'safe_market_list_screen.dart';

class WhatsInMyKitchenScreen extends StatefulWidget {
  const WhatsInMyKitchenScreen({super.key, required this.state});

  final SafePlateState state;

  @override
  State<WhatsInMyKitchenScreen> createState() => _WhatsInMyKitchenScreenState();
}

class _WhatsInMyKitchenScreenState extends State<WhatsInMyKitchenScreen> {
  final _ingredientController = TextEditingController();

  @override
  void dispose() {
    _ingredientController.dispose();
    super.dispose();
  }

  void _addIngredient() {
    if (_ingredientController.text.trim().isEmpty) return;
    widget.state.addKitchenIngredient(_ingredientController.text);
    _ingredientController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final recipe = widget.state.currentKitchenRecipe;
        final activeText = widget.state.activeConditions.map((c) {
          return c.startsWith('Acidic') ? 'Acidic' : c;
        }).join(' + ');

        return Scaffold(
          backgroundColor: p.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    // Top Header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageMargin,
                        AppSpacing.gutterLg,
                        AppSpacing.pageMargin,
                        AppSpacing.gutterMd,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SafePlateCircleIconButton(
                            icon: Icons.arrow_back,
                            tooltip: 'Go back',
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          const SizedBox(width: AppSpacing.gutterMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "What's in My Kitchen?",
                                  style: AppTypography.headlineMd(
                                    color: p.onBackground,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.gutterXs),
                                Text(
                                  'Build a safe meal from ingredients you already have.',
                                  style: AppTypography.bodySm(
                                    color: p.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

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
                            // Ingredient Input Card
                            SafePlateCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: _ingredientController,
                                          onSubmitted: (_) => _addIngredient(),
                                          style: AppTypography.bodyMd(
                                            color: p.onSurface,
                                          ),
                                          decoration: safePlateInputDecoration(
                                            context,
                                            hintText:
                                                'Add an ingredient (e.g., Eggs, Chicken, Garlic)',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterSm,
                                      ),
                                      SizedBox(
                                        width: 44,
                                        height: 44,
                                        child: ElevatedButton(
                                          onPressed: _addIngredient,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: p.primary,
                                            foregroundColor: p.onPrimary,
                                            elevation: 0,
                                            padding: EdgeInsets.zero,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadii.md,
                                              ),
                                            ),
                                          ),
                                          child: const Icon(Icons.add, size: 22),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  Wrap(
                                    spacing: AppSpacing.gutterSm,
                                    runSpacing: AppSpacing.gutterSm,
                                    children: widget.state.kitchenIngredients
                                        .map(
                                          (ing) => Container(
                                            padding: const EdgeInsets.only(
                                              left: AppSpacing.gutterMd,
                                              right: AppSpacing.gutterSm,
                                              top: 6,
                                              bottom: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: p.primaryTint,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppRadii.full,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  ing,
                                                  style: AppTypography.labelMd(
                                                    color: p.onPrimaryTint,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: AppSpacing.gutterXs,
                                                ),
                                                InkWell(
                                                  onTap: () => widget.state
                                                      .removeKitchenIngredient(
                                                    ing,
                                                  ),
                                                  customBorder:
                                                      const CircleBorder(),
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.all(2),
                                                    child: Icon(
                                                      Icons.close,
                                                      size: 14,
                                                      color: p.onPrimaryTint,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSpacing.gutterMd,
                                      vertical: AppSpacing.gutterXs,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.surfaceVariant,
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.full,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.verified_outlined,
                                          size: 16,
                                          color: p.accentText,
                                        ),
                                        const SizedBox(
                                          width: AppSpacing.gutterXs,
                                        ),
                                        Flexible(
                                          child: Text(
                                            'Respecting: ${activeText.isEmpty ? 'General' : activeText} • ${widget.state.veggiePreference.shortLabel}',
                                            style: AppTypography.labelSm(
                                              color: p.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  SafePlatePrimaryButton(
                                    label: widget.state.isAnalyzing
                                        ? 'Generating Safe Recipe...'
                                        : 'Generate Safe Recipe & Calories',
                                    icon: Icons.soup_kitchen_outlined,
                                    onPressed: widget.state.isAnalyzing
                                        ? null
                                        : widget.state.generateKitchenRecipeAsync,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            // Generated Recipe Header & Ingredients Card
                            SafePlateCard(
                              borderColor: p.primary,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: AppSpacing.gutterSm,
                                    runSpacing: AppSpacing.gutterSm,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.gutterMd,
                                          vertical: AppSpacing.gutterXs,
                                        ),
                                        decoration: BoxDecoration(
                                          color: p.primaryTint,
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.full,
                                          ),
                                        ),
                                        child: Text(
                                          recipe.badgeLabel,
                                          style: AppTypography.labelSm(
                                            color: p.onPrimaryTint,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.gutterMd,
                                          vertical: AppSpacing.gutterXs,
                                        ),
                                        decoration: BoxDecoration(
                                          color: p.surfaceVariant,
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.full,
                                          ),
                                        ),
                                        child: Text(
                                          recipe.caloriesLabel,
                                          style: AppTypography.labelSm(
                                            color: p.onSurfaceVariant,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Text(
                                    recipe.title,
                                    style: AppTypography.titleLg(
                                      color: p.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.shopping_basket_outlined,
                                        size: 18,
                                        color: p.accentText,
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterXs,
                                      ),
                                      Text(
                                        'Ingredients',
                                        style: AppTypography.titleMd(
                                          color: p.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Wrap(
                                    spacing: AppSpacing.gutterXs,
                                    runSpacing: AppSpacing.gutterXs,
                                    children: recipe.ingredients
                                        .map(
                                          (ing) => Container(
                                            padding: const EdgeInsets.symmetric(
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

                            // Separate How to Cook It Card (Complete Step-by-Step)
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
                                          'How to Cook It',
                                          style: AppTypography.titleMd(
                                            color: p.onSurface,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  ...recipe.steps.asMap().entries.map(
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
                                                  style: AppTypography.labelSm(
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
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  SafePlateSecondaryButton(
                                    label:
                                        '+ Add Missing Items to Market List',
                                    icon: Icons.add_shopping_cart_outlined,
                                    fullWidth: true,
                                    onPressed: () {
                                      for (final item in recipe.missingItems) {
                                        widget.state.addMarketItem(item);
                                      }
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) => SafeMarketListScreen(
                                            state: widget.state,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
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
          ),
        );
      },
    );
  }
}
