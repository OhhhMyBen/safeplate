import 'package:flutter/material.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import 'condition_care_guide_screen.dart';
import 'home_screen.dart';
import 'profile_settings_screen.dart';
import 'saved_guides_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.state});

  final SafePlateState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final index = state.selectedTabIndex;
        return Scaffold(
          backgroundColor: p.background,
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: IndexedStack(
                index: index,
                children: [
                  HomeScreen(state: state),
                  ConditionCareGuideScreen(state: state),
                  SavedGuidesScreen(state: state),
                  ProfileSettingsScreen(state: state),
                ],
              ),
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: p.surface,
              border: Border(
                top: BorderSide(color: p.outline),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 480,
                    minHeight: 64,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        _NavTabItem(
                          icon: index == 0 ? Icons.home : Icons.home_outlined,
                          label: state.uiText('Home', 'Tahanan'),
                          selected: index == 0,
                          onTap: () => state.setTabIndex(0),
                        ),
                        _NavTabItem(
                          icon: index == 1
                              ? Icons.medical_information
                              : Icons.medical_information_outlined,
                          label: state.uiText('Condition Guide', 'Gabay'),
                          selected: index == 1,
                          onTap: () => state.setTabIndex(1),
                        ),
                        _NavTabItem(
                          icon: index == 2
                              ? Icons.bookmarks
                              : Icons.bookmarks_outlined,
                          label: state.uiText('Saved', 'Naka-save'),
                          selected: index == 2,
                          onTap: () => state.setTabIndex(2),
                        ),
                        _NavTabItem(
                          icon: index == 3
                              ? Icons.settings
                              : Icons.settings_outlined,
                          label: 'Settings',
                          selected: index == 3,
                          onTap: () => state.setTabIndex(3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = selected ? p.accentText : p.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.labelSm(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
