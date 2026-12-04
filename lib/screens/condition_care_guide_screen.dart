import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import '../widgets/safeplate_widgets.dart';

class ConditionCareGuideScreen extends StatelessWidget {
  const ConditionCareGuideScreen({super.key, required this.state});

  final SafePlateState state;

  Future<void> _showAddConditionDialog(BuildContext context) async {
    final p = context.palette;
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        title: Text(
          'Add Condition Guide',
          style: AppTypography.titleLg(color: p.onSurface),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: AppTypography.bodyMd(color: p.onSurface),
          decoration: safePlateInputDecoration(
            context,
            hintText: 'e.g., Gout, Gastritis',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTypography.labelLg(color: p.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: p.primary,
              foregroundColor: p.onPrimary,
              elevation: 0,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      state.addCustomCondition(result);
      state.selectCareCondition(result.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final care = state.currentCareGuide;
        final tabs = state.careConditionTabs;
        final activeTab = tabs.contains(state.selectedCareCondition)
            ? state.selectedCareCondition
            : (tabs.isNotEmpty ? tabs.first : '');
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageMargin,
              AppSpacing.gutterLg,
              AppSpacing.pageMargin,
              AppSpacing.section,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Condition Care Guide',
                            style: AppTypography.headlineLg(
                              color: p.onBackground,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          Text(
                            'Tailored to Age ${state.age} • ${state.veggiePreference.shortLabel} • ${state.shortLocation}',
                            style: AppTypography.bodySm(color: p.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    SafePlateCircleIconButton(
                      icon: Icons.refresh,
                      tooltip: 'Refresh condition guide',
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        final online = await state.checkConnectivity();
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              online
                                  ? 'Online — care guide synced & ready offline.'
                                  : 'Offline mode — using saved local care guide.',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Condition Switcher Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ...tabs.map(
                        (cond) => Padding(
                          padding: const EdgeInsets.only(
                            right: AppSpacing.gutterSm,
                          ),
                          child: SafePlateFilterChip(
                            label: cond,
                            selected: activeTab == cond,
                            onTap: () => state.selectCareCondition(cond),
                          ),
                        ),
                      ),
                      SafePlateActionChip(
                        label: '+ Add Condition',
                        onTap: () => _showAddConditionDialog(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterMd),

                if (care == null)
                  SafePlateCard(
                    child: Column(
                      children: [
                        Icon(
                          Icons.medical_information_outlined,
                          size: 32,
                          color: p.textSecondary,
                        ),
                        const SizedBox(height: AppSpacing.gutterSm),
                        Text(
                          'No active conditions selected',
                          style: AppTypography.titleMd(color: p.onSurface),
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'Tap + Add Condition above or add one in Settings to view tailored Dos, Don’ts, and recovery habits.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm(color: p.textSecondary),
                        ),
                      ],
                    ),
                  )
                else ...[
                  // Offline Status Strip
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.gutterMd,
                        vertical: AppSpacing.gutterXs,
                      ),
                      decoration: BoxDecoration(
                        color: p.primaryTint,
                        borderRadius: BorderRadius.circular(AppRadii.full),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.offline_pin_outlined,
                            size: 16,
                            color: p.onPrimaryTint,
                          ),
                          const SizedBox(width: AppSpacing.gutterXs),
                          Flexible(
                            child: Text(
                              state.isOffline
                                  ? 'Offline Mode • Using saved local guide'
                                  : 'Saved Offline • Ready anytime without internet',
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

                  // Section 1: Dos
                  SemanticAccentCard(
                    backgroundColor: p.primaryTint,
                    accentColor: p.primary,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 20,
                              color: p.onPrimaryTint,
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Expanded(
                              child: Text(
                                'Dos: Safe Everyday Foods',
                                style: AppTypography.titleMd(
                                  color: p.onPrimaryTint,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        ...care.dos.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.gutterSm,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  item.icon,
                                  size: 18,
                                  color: p.onPrimaryTint,
                                ),
                                const SizedBox(width: AppSpacing.gutterSm),
                                Expanded(
                                  child: Text(
                                    item.text,
                                    style: AppTypography.bodyMd(
                                      color: p.onPrimaryTint,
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

                  // Section 2: Don'ts
                  SemanticAccentCard(
                    backgroundColor: p.dangerTint,
                    accentColor: p.danger,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.block,
                              size: 20,
                              color: p.onDangerTint,
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Expanded(
                              child: Text(
                                "Don'ts: Foods & Drinks to Cut Out",
                                style: AppTypography.titleMd(
                                  color: p.onDangerTint,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        ...care.donts.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.gutterSm,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  item.icon,
                                  size: 18,
                                  color: p.onDangerTint,
                                ),
                                const SizedBox(width: AppSpacing.gutterSm),
                                Expanded(
                                  child: Text(
                                    item.text,
                                    style: AppTypography.bodyMd(
                                      color: p.onDangerTint,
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

                  // Section 3: Recovery Habits
                  SafePlateCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Recovery Habits',
                          style: AppTypography.titleMd(color: p.onSurface),
                        ),
                        const SizedBox(height: AppSpacing.gutterMd),
                        ...care.recoveryHabits.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.gutterSm,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  item.icon,
                                  size: 18,
                                  color: p.accentText,
                                ),
                                const SizedBox(width: AppSpacing.gutterSm),
                                Expanded(
                                  child: Text(
                                    item.text,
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

                  // Section 4: Red-Flag Medical Warning Card
                  Container(
                    decoration: BoxDecoration(
                      color: p.dangerTint,
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      border: Border.all(color: p.dangerBorder),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.gutterXl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.emergency,
                              size: 22,
                              color: p.onDangerTint,
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Expanded(
                              child: Text(
                                'When to See a Doctor Immediately',
                                style: AppTypography.titleMd(
                                  color: p.onDangerTint,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.gutterSm),
                        Text(
                          care.redFlagIntro,
                          style: AppTypography.bodySm(color: p.onDangerTint),
                        ),
                        const SizedBox(height: AppSpacing.gutterSm),
                        ...care.redFlags.map(
                          (flag) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.gutterXs,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '• ',
                                  style: AppTypography.bodyMd(
                                    color: p.onDangerTint,
                                  ).copyWith(fontWeight: FontWeight.w700),
                                ),
                                Expanded(
                                  child: Text(
                                    flag,
                                    style: AppTypography.bodyMd(
                                      color: p.onDangerTint,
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
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
