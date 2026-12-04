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
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final recipe = widget.state.currentKitchenRecipe;
        final activeText = widget.state.activeConditions.map((c) {
          return c.startsWith('Acidic') ? 'Acidic' : c;
        }).join(' + ');

        return Scaffold(
          backgroundColor: AppColors.background,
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
                                  style: AppTypography.headlineMd(),
                                ),
                                const SizedBox(height: AppSpacing.gutterXs),
                                Text(
                                  'Build a safe meal from ingredients you already have.',
                                  style: AppTypography.bodySm(),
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
                                          style: AppTypography.bodyMd(),
                                          decoration: safePlateInputDecoration(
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
                                            backgroundColor:
                                                AppColors.freshEmerald,
                                            foregroundColor:
                                                AppColors.onFreshEmerald,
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
                                              color: AppColors.primaryTint,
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
                                                    color:
                                                        AppColors.onPrimaryTint,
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
                                                  child: const Padding(
                                                    padding: EdgeInsets.all(2),
                                                    child: Icon(
                                                      Icons.close,
                                                      size: 14,
                                                      color: AppColors
                                                          .onPrimaryTint,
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
                                      color: AppColors.surfaceVariant,
                                      borderRadius: BorderRadius.circular(
                                        AppRadii.full,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.verified_outlined,
                                          size: 16,
                                          color: AppColors.emeraldText,
                                        ),
                                        const SizedBox(
                                          width: AppSpacing.gutterXs,
                                        ),
                                        Flexible(
                                          child: Text(
                                            'Respecting: $activeText • ${widget.state.veggiePreference.shortLabel}',
                                            style: AppTypography.labelSm(
                                              color: AppColors.onSurfaceVariant,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  SafePlatePrimaryButton(
                                    label: 'Generate Safe Recipe & Calories',
                                    icon: Icons.soup_kitchen_outlined,
                                    onPressed:
                                        widget.state.generateKitchenRecipe,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterLg),

                            // Generated Recipe Output Card
                            SafePlateCard(
                              borderColor: AppColors.freshEmerald,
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
                                          color: AppColors.primaryTint,
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.full,
                                          ),
                                        ),
                                        child: Text(
                                          recipe.badgeLabel,
                                          style: AppTypography.labelSm(
                                            color: AppColors.onPrimaryTint,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AppSpacing.gutterMd,
                                          vertical: AppSpacing.gutterXs,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.surfaceVariant,
                                          borderRadius: BorderRadius.circular(
                                            AppRadii.full,
                                          ),
                                        ),
                                        child: Text(
                                          recipe.caloriesLabel,
                                          style: AppTypography.labelSm(),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Text(
                                    recipe.title,
                                    style: AppTypography.titleLg(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  Text(
                                    'Ingredients',
                                    style: AppTypography.labelMd(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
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
