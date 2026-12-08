import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import '../widgets/safeplate_widgets.dart';
import 'food_safety_result_screen.dart';

class SafeMealIdeasScreen extends StatelessWidget {
  const SafeMealIdeasScreen({
    super.key,
    required this.state,
    required this.category,
  });

  final SafePlateState state;
  final String category;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final ideas = state.mealIdeasForCategory(category);
    final activeConds = state.activeConditions.map((c) {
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
                              category,
                              style: AppTypography.headlineMd(
                                color: p.onBackground,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterXs),
                            Text(
                              'Choose a dish to see ingredients & how to cook it.',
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
                        // Active profile pill
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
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
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_outlined,
                                  size: 16,
                                  color: p.onPrimaryTint,
                                ),
                                const SizedBox(width: AppSpacing.gutterXs),
                                Flexible(
                                  child: Text(
                                    'Safe for: ${activeConds.isEmpty ? 'General' : activeConds} • ${state.veggiePreference.shortLabel}',
                                    style: AppTypography.labelSm(
                                      color: p.onPrimaryTint,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gutterLg),

                        // List of selectable safe meal ideas
                        ...ideas.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.gutterMd,
                            ),
                            child: SafePlateCard(
                              onTap: () async {
                                final guide = await state.analyzeFoodAsync(
                                  dishName: item.dishName,
                                  sideDish: item.sideDish,
                                );
                                if (!context.mounted) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => FoodSafetyResultScreen(
                                      state: state,
                                      initialGuide: guide,
                                    ),
                                  ),
                                );
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.dishName,
                                          style: AppTypography.titleMd(
                                            color: p.onSurface,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: AppSpacing.gutterSm,
                                      ),
                                      const VerdictBadge(
                                        verdict: SafetyVerdict.safe,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  Text(
                                    item.description,
                                    style: AppTypography.bodySm(
                                      color: p.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: AppSpacing.gutterSm,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: p.surfaceVariant,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  AppRadii.full,
                                                ),
                                              ),
                                              child: Text(
                                                item.caloriesLabel,
                                                style: AppTypography.labelSm(
                                                  color: p.onSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AppSpacing.gutterSm,
                                            ),
                                            Expanded(
                                              child: Text(
                                                '+ ${item.sideDish}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: AppTypography.bodySm(
                                                  color: p.textSecondary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Icon(
                                        Icons.chevron_right,
                                        size: 20,
                                        color: p.accentText,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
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
        ),
      ),
    );
  }
}
