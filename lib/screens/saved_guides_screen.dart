import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import '../widgets/safeplate_widgets.dart';
import 'food_safety_result_screen.dart';

class SavedGuidesScreen extends StatefulWidget {
  const SavedGuidesScreen({super.key, required this.state});

  final SafePlateState state;

  @override
  State<SavedGuidesScreen> createState() => _SavedGuidesScreenState();
}

class _SavedGuidesScreenState extends State<SavedGuidesScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'All';

  static const _filters = [
    'All',
    'Safe',
    'Moderation',
    'Avoid',
    'UTI',
    'Acidic',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FoodSafetyGuide> _filteredGuides(List<FoodSafetyGuide> all) {
    final q = _searchController.text.trim().toLowerCase();
    return all.where((guide) {
      final matchesQuery =
          q.isEmpty || guide.dishTitle.toLowerCase().contains(q);
      final matchesFilter = switch (_selectedFilter) {
        'All' => true,
        'Safe' => guide.verdict == SafetyVerdict.safe,
        'Moderation' => guide.verdict == SafetyVerdict.moderation,
        'Avoid' => guide.verdict == SafetyVerdict.avoid,
        _ => guide.conditions.any(
            (c) => c.toLowerCase().contains(_selectedFilter.toLowerCase()),
          ),
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final guides = _filteredGuides(widget.state.savedGuides);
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
                Text(
                  'Saved Guides',
                  style: AppTypography.headlineLg(color: p.onBackground),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'Offline library — zero API calls needed',
                  style: AppTypography.bodySm(color: p.textSecondary),
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Search Bar
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    boxShadow: p.cardShadow,
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: AppTypography.bodyMd(color: p.onSurface),
                    decoration: safePlateInputDecoration(
                      context,
                      hintText: 'Search checked foods...',
                      fillColor: p.surface,
                      prefixIcon: Icon(
                        Icons.search,
                        color: p.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterMd),

                // Filter Pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _filters
                        .map(
                          (f) => Padding(
                            padding: const EdgeInsets.only(
                              right: AppSpacing.gutterSm,
                            ),
                            child: SafePlateFilterChip(
                              label: f,
                              compact: true,
                              selected: _selectedFilter == f,
                              onTap: () => setState(() => _selectedFilter = f),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Saved Food Cards List
                if (guides.isEmpty)
                  SafePlateCard(
                    child: Column(
                      children: [
                        Icon(
                          Icons.bookmarks_outlined,
                          size: 32,
                          color: p.textSecondary,
                        ),
                        const SizedBox(height: AppSpacing.gutterSm),
                        Text(
                          'No matching guides found',
                          style: AppTypography.titleMd(color: p.onSurface),
                        ),
                        const SizedBox(height: AppSpacing.gutterXs),
                        Text(
                          'Check a dish on Home and save it offline to build your library.',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm(color: p.textSecondary),
                        ),
                      ],
                    ),
                  )
                else
                  ...guides.map(
                    (guide) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppSpacing.gutterMd,
                      ),
                      child: SafePlateCard(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => FoodSafetyResultScreen(
                                state: widget.state,
                                initialGuide: guide,
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    guide.dishTitle,
                                    style: AppTypography.titleMd(
                                      color: p.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.gutterSm),
                                VerdictBadge(verdict: guide.verdict),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.gutterSm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.gutterSm,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: p.surfaceVariant,
                                        borderRadius: BorderRadius.circular(
                                          AppRadii.full,
                                        ),
                                      ),
                                      child: Text(
                                        '${guide.caloriesKcal} kcal',
                                        style: AppTypography.labelSm(
                                          color: p.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.gutterSm),
                                    Text(
                                      guide.conditions.join(' • '),
                                      style: AppTypography.bodySm(
                                        color: p.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  guide.dateLabel,
                                  style: AppTypography.bodySm(
                                    color: p.textSecondary,
                                  ),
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
        );
      },
    );
  }
}
