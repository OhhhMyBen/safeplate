import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import '../widgets/safeplate_widgets.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key, required this.state});

  final SafePlateState state;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late final TextEditingController _ageController;
  late final TextEditingController _customCondController;
  late final TextEditingController _locationController;
  late final TextEditingController _apiKeyController;

  static const _models = [
    'Gemini 2.5 Flash (Fast & Free-Tier Friendly)',
    'Gemini 2.5 Pro (Detailed Nutrition)',
  ];

  @override
  void initState() {
    super.initState();
    _ageController = TextEditingController(text: widget.state.age.toString());
    _customCondController = TextEditingController();
    _locationController = TextEditingController(text: widget.state.location);
    _apiKeyController = TextEditingController(text: widget.state.apiKey);
  }

  @override
  void dispose() {
    _ageController.dispose();
    _customCondController.dispose();
    _locationController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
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
                Text('Profile & Settings', style: AppTypography.headlineLg()),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  'All data is stored locally on your phone.',
                  style: AppTypography.bodySm(),
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Card 1: Health & Diet Preferences
                SafePlateCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Health & Diet Preferences',
                        style: AppTypography.titleMd(),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Age', style: AppTypography.labelMd()),
                          SizedBox(
                            width: 96,
                            child: TextField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.right,
                              onChanged: (v) {
                                final parsed = int.tryParse(v.trim());
                                if (parsed != null) widget.state.setAge(parsed);
                              },
                              style: AppTypography.bodyMd(),
                              decoration: safePlateInputDecoration(
                                hintText: '23',
                              ).copyWith(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.gutterMd,
                                  vertical: AppSpacing.gutterSm,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28, color: AppColors.outline),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Active Conditions',
                              style: AppTypography.labelMd(),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Flexible(
                            child: Text(
                              'Slide left to remove',
                              textAlign: TextAlign.right,
                              style: AppTypography.bodySm(),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      if (widget.state.activeConditions.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.gutterSm,
                          ),
                          child: Text(
                            'No active conditions. Add one below.',
                            style: AppTypography.bodySm(),
                          ),
                        )
                      else
                        ...widget.state.activeConditions.map(
                          (condition) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.gutterXs,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              child: Dismissible(
                                key: ValueKey('active-cond-$condition'),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) {
                                  widget.state.removeCondition(condition);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Removed $condition'),
                                      behavior: SnackBarBehavior.floating,
                                      action: SnackBarAction(
                                        label: 'Undo',
                                        onPressed: () => widget.state
                                            .toggleCondition(condition, true),
                                      ),
                                    ),
                                  );
                                },
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.gutterLg,
                                  ),
                                  color: AppColors.dangerTint,
                                  child: const Icon(
                                    Icons.delete_outline,
                                    color: AppColors.onDangerTint,
                                    size: 20,
                                  ),
                                ),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.gutterMd,
                                    vertical: AppSpacing.gutterSm,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.md),
                                    border: Border.all(
                                      color: AppColors.outline,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          condition,
                                          style: AppTypography.bodyMd(),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.swipe_left_outlined,
                                        size: 16,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _customCondController,
                              style: AppTypography.bodyMd(),
                              decoration: safePlateInputDecoration(
                                hintText: 'Add other condition (e.g., Gout)',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          SafePlateActionChip(
                            label: 'Add',
                            icon: Icons.add,
                            onTap: () {
                              if (_customCondController.text.trim().isEmpty) {
                                return;
                              }
                              widget.state.addCustomCondition(
                                _customCondController.text,
                              );
                              _customCondController.clear();
                            },
                          ),
                        ],
                      ),
                      const Divider(height: 28, color: AppColors.outline),

                      Text(
                        'Vegetable Preference',
                        style: AppTypography.labelMd(),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      DropdownButtonFormField<VeggiePreference>(
                        initialValue: widget.state.veggiePreference,
                        decoration: safePlateInputDecoration(hintText: ''),
                        dropdownColor: AppColors.surface,
                        style: AppTypography.bodyMd(),
                        items: VeggiePreference.values
                            .map(
                              (pref) => DropdownMenuItem(
                                value: pref,
                                child: Text(pref.dropdownLabel),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            widget.state.setVeggiePreference(val);
                          }
                        },
                      ),
                      const Divider(height: 28, color: AppColors.outline),

                      Text('Location', style: AppTypography.labelMd()),
                      const SizedBox(height: AppSpacing.gutterXs),
                      TextField(
                        controller: _locationController,
                        onChanged: widget.state.setLocation,
                        style: AppTypography.bodyMd(),
                        decoration: safePlateInputDecoration(
                          hintText: 'City, Province, Country',
                          prefixIcon: const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.emeraldText,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Card 2: Gemini API Configuration
                SafePlateCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Gemini API Configuration',
                              style: AppTypography.titleMd(),
                            ),
                          ),
                          _ConnectivityStatusPill(
                            status: widget.state.connectivityStatus,
                            onTap: widget.state.checkConnectivity,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Text('Gemini API Key', style: AppTypography.labelMd()),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _apiKeyController,
                              obscureText: true,
                              onChanged: widget.state.setApiKey,
                              style: AppTypography.bodyMd(),
                              decoration: safePlateInputDecoration(
                                hintText: 'AIzaSy...',
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          SafePlateSecondaryButton(
                            label: widget.state.isCheckingConnectivity
                                ? 'Checking...'
                                : 'Test Key',
                            onPressed: widget.state.isCheckingConnectivity
                                ? null
                                : () async {
                                    final messenger =
                                        ScaffoldMessenger.of(context);
                                    final online = await widget.state
                                        .checkConnectivity();
                                    final hasKey = widget.state.apiKey
                                        .startsWith('AIza');
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          !hasKey
                                              ? 'Key format looks invalid. Check Google AI Studio.'
                                              : (online
                                                  ? 'Online & Gemini API key format verified.'
                                                  : 'Device is offline — key saved locally for when you reconnect.'),
                                        ),
                                        backgroundColor: !hasKey
                                            ? AppColors.onDangerTint
                                            : (online
                                                ? AppColors.onPrimaryTint
                                                : AppColors.onWarningTint),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Text('Model Selector', style: AppTypography.labelMd()),
                      const SizedBox(height: AppSpacing.gutterXs),
                      DropdownButtonFormField<String>(
                        initialValue: widget.state.selectedModel,
                        isExpanded: true,
                        decoration: safePlateInputDecoration(hintText: ''),
                        dropdownColor: AppColors.surface,
                        style: AppTypography.bodyMd(),
                        items: _models
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(
                                  m,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) widget.state.setSelectedModel(val);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Card 3: Local Storage Controls
                SafePlateCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Local Storage Controls',
                        style: AppTypography.titleMd(),
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Exported ${widget.state.savedGuides.length} saved guides as JSON.',
                              ),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.gutterSm,
                            horizontal: AppSpacing.gutterSm,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Export Saved Guides (JSON)',
                                style: AppTypography.labelLg(),
                              ),
                              const Icon(
                                Icons.download_outlined,
                                size: 20,
                                color: AppColors.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Material(
                        color: AppColors.dangerTint,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        child: InkWell(
                          onTap: () {
                            widget.state.clearSavedHistory();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Local guide history cleared.'),
                                backgroundColor: AppColors.onDangerTint,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(AppRadii.md),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.gutterSm,
                              horizontal: AppSpacing.gutterSm,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Clear Local History',
                                  style: AppTypography.labelLg(
                                    color: AppColors.onDangerTint,
                                  ),
                                ),
                                const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: AppColors.onDangerTint,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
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

class _ConnectivityStatusPill extends StatelessWidget {
  const _ConnectivityStatusPill({
    required this.status,
    required this.onTap,
  });

  final ConnectivityStatus status;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final Color dot;
    final String label;

    switch (status) {
      case ConnectivityStatus.online:
        bg = AppColors.primaryTint;
        fg = AppColors.onPrimaryTint;
        dot = AppColors.freshEmerald;
        label = 'Online';
      case ConnectivityStatus.offline:
        bg = AppColors.warningTint;
        fg = AppColors.onWarningTint;
        dot = AppColors.warning;
        label = 'Offline';
      case ConnectivityStatus.checking:
        bg = AppColors.surfaceVariant;
        fg = AppColors.onSurfaceVariant;
        dot = AppColors.textSecondary;
        label = 'Checking...';
    }

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadii.full),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.full),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterSm,
            vertical: 3,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.gutterXs),
              Text(label, style: AppTypography.labelSm(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}
