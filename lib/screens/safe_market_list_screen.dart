import 'package:flutter/material.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import '../widgets/safeplate_widgets.dart';

class SafeMarketListScreen extends StatelessWidget {
  const SafeMarketListScreen({super.key, required this.state});

  final SafePlateState state;

  Future<void> _showAddItemDialog(BuildContext context) async {
    final p = context.palette;
    final controller = TextEditingController();
    String selectedCategory = 'Pantry Staples';
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.lg),
          ),
          title: Text(
            'Add Safe Market Item',
            style: AppTypography.titleLg(color: p.onSurface),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                style: AppTypography.bodyMd(color: p.onSurface),
                decoration: safePlateInputDecoration(
                  context,
                  hintText: 'e.g., Fresh ginger, Oatmeal',
                ),
              ),
              const SizedBox(height: AppSpacing.gutterMd),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: safePlateInputDecoration(context, hintText: ''),
                dropdownColor: p.surface,
                style: AppTypography.bodyMd(color: p.onSurface),
                items: [
                  DropdownMenuItem(
                    value: 'Proteins',
                    child: Text(
                      'Proteins',
                      style: AppTypography.bodyMd(color: p.onSurface),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Drinks & Hydration',
                    child: Text(
                      'Drinks & Hydration',
                      style: AppTypography.bodyMd(color: p.onSurface),
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'Pantry Staples',
                    child: Text(
                      'Pantry Staples',
                      style: AppTypography.bodyMd(color: p.onSurface),
                    ),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setDialogState(() => selectedCategory = v);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: AppTypography.labelLg(color: p.textSecondary),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: p.primary,
                foregroundColor: p.onPrimary,
                elevation: 0,
              ),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
    if (result == true && controller.text.trim().isNotEmpty) {
      state.addMarketItem(controller.text, category: selectedCategory);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final categories = [
          'Proteins',
          'Drinks & Hydration',
          'Pantry Staples',
        ];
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
                                  'Safe Market List',
                                  style: AppTypography.headlineMd(
                                    color: p.onBackground,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.gutterXs),
                                Text(
                                  'Offline grocery checklist for ${state.shortLocation}',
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
                          AppSpacing.gutterLg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: categories.map((cat) {
                            final items = state.marketItems
                                .where((i) => i.category == cat)
                                .toList();
                            if (items.isEmpty) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.gutterLg,
                              ),
                              child: SafePlateCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cat,
                                      style: AppTypography.titleMd(
                                        color: p.onSurface,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.gutterSm),
                                    ...items.map(
                                      (item) => InkWell(
                                        onTap: () =>
                                            state.toggleMarketItem(item.id),
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.sm,
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: AppSpacing.gutterXs,
                                          ),
                                          child: Row(
                                            children: [
                                              Checkbox(
                                                value: item.checked,
                                                onChanged: (_) => state
                                                    .toggleMarketItem(item.id),
                                              ),
                                              const SizedBox(
                                                width: AppSpacing.gutterSm,
                                              ),
                                              Expanded(
                                                child: Text(
                                                  item.name,
                                                  style: AppTypography.bodyMd(
                                                    color: item.checked
                                                        ? p.textSecondary
                                                        : p.onSurface,
                                                  ).copyWith(
                                                    decoration: item.checked
                                                        ? TextDecoration
                                                            .lineThrough
                                                        : null,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageMargin,
                        AppSpacing.gutterSm,
                        AppSpacing.pageMargin,
                        AppSpacing.gutterLg,
                      ),
                      child: SafePlatePrimaryButton(
                        label: 'Add Custom Item',
                        icon: Icons.add,
                        onPressed: () => _showAddItemDialog(context),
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
