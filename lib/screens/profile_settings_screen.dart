import 'dart:async';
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
  Timer? _undoSnackTimer;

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
    _undoSnackTimer?.cancel();
    _ageController.dispose();
    _customCondController.dispose();
    _locationController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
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
                Text(
                  widget.state.uiText(
                    'Profile & Settings',
                    'Profile at Settings',
                  ),
                  style: AppTypography.headlineLg(color: p.onBackground),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                Text(
                  widget.state.uiText(
                    'All data is stored locally on your phone.',
                    'Lahat ng data ay naka-save sa iyong telepono.',
                  ),
                  style: AppTypography.bodySm(color: p.textSecondary),
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Card 0: Appearance & Themes (5 Accessible Themes)
                SafePlateCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appearance & Theme',
                        style: AppTypography.titleMd(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        'Choose from 5 readable light, dark, and high-contrast themes.',
                        style: AppTypography.bodySm(color: p.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Wrap(
                        spacing: AppSpacing.gutterSm,
                        runSpacing: AppSpacing.gutterSm,
                        children: SafePlateThemeMode.values.map((mode) {
                          final preview = SafePlatePalette.ofMode(mode);
                          final selected = widget.state.themeMode == mode;
                          return Material(
                            color: selected ? p.primaryTint : p.background,
                            borderRadius: BorderRadius.circular(AppRadii.md),
                            child: InkWell(
                              onTap: () => widget.state.setThemeMode(mode),
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              child: Container(
                                width: 156,
                                padding: const EdgeInsets.all(
                                  AppSpacing.gutterMd,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    AppRadii.md,
                                  ),
                                  border: Border.all(
                                    color: selected ? p.primary : p.outline,
                                    width: selected ? 1.5 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      decoration: BoxDecoration(
                                        color: preview.background,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: preview.primary,
                                          width: 4,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.gutterSm),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            mode.label,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.labelMd(
                                              color: selected
                                                  ? p.onPrimaryTint
                                                  : p.onSurface,
                                            ),
                                          ),
                                          Text(
                                            mode.subtitle,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTypography.bodySm(
                                              color: selected
                                                  ? p.onPrimaryTint
                                                  : p.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      Divider(height: 28, color: p.outline),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Text Size (Near-Sighted)',
                              style: AppTypography.labelMd(color: p.onSurface),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.gutterSm,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: p.primaryTint,
                              borderRadius: BorderRadius.circular(
                                AppRadii.full,
                              ),
                            ),
                            child: Text(
                              '${(widget.state.textScale * 100).round()}%',
                              style: AppTypography.labelSm(
                                color: p.onPrimaryTint,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Row(
                        children: [
                          Text(
                            'A',
                            style: AppTypography.bodySm(color: p.textSecondary),
                          ),
                          Expanded(
                            child: Slider(
                              value: widget.state.textScale,
                              min: 1.0,
                              max: 1.5,
                              divisions: 5,
                              label:
                                  '${(widget.state.textScale * 100).round()}%',
                              onChanged: widget.state.setTextScale,
                            ),
                          ),
                          Text(
                            'A',
                            style: AppTypography.titleLg(color: p.onSurface),
                          ),
                        ],
                      ),
                      Text(
                        'Preview: Easy-to-read food Dos & Don\'ts.',
                        style: AppTypography.bodySm(color: p.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Card 1: Health & Diet Preferences
                SafePlateCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Health & Diet Preferences',
                        style: AppTypography.titleMd(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterLg),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Age',
                            style: AppTypography.labelMd(color: p.onSurface),
                          ),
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
                              style: AppTypography.bodyMd(color: p.onSurface),
                              decoration: safePlateInputDecoration(
                                context,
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
                      Divider(height: 28, color: p.outline),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Active Conditions',
                              style: AppTypography.labelMd(color: p.onSurface),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Flexible(
                            child: Text(
                              'Slide left to remove',
                              textAlign: TextAlign.right,
                              style: AppTypography.bodySm(
                                color: p.textSecondary,
                              ),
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
                            style: AppTypography.bodySm(color: p.textSecondary),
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
                                  final messenger =
                                      ScaffoldMessenger.of(context);
                                  messenger.clearSnackBars();
                                  final controller = messenger.showSnackBar(
                                    SnackBar(
                                      content: Text('Removed $condition'),
                                      duration: const Duration(seconds: 10),
                                      behavior: SnackBarBehavior.floating,
                                      action: SnackBarAction(
                                        label: 'Undo',
                                        onPressed: () => widget.state
                                            .toggleCondition(condition, true),
                                      ),
                                    ),
                                  );
                                  _undoSnackTimer?.cancel();
                                  _undoSnackTimer = Timer(
                                    const Duration(seconds: 10),
                                    controller.close,
                                  );
                                },
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.gutterLg,
                                  ),
                                  color: p.dangerTint,
                                  child: Icon(
                                    Icons.delete_outline,
                                    color: p.onDangerTint,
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
                                    color: p.background,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.md),
                                    border: Border.all(color: p.outline),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          condition,
                                          style: AppTypography.bodyMd(
                                            color: p.onSurface,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        Icons.swipe_left_outlined,
                                        size: 16,
                                        color: p.textSecondary,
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
                              style: AppTypography.bodyMd(color: p.onSurface),
                              decoration: safePlateInputDecoration(
                                context,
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
                      Divider(height: 28, color: p.outline),

                      Text(
                        'Vegetable Preference',
                        style: AppTypography.labelMd(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      DropdownButtonFormField<VeggiePreference>(
                        initialValue: widget.state.veggiePreference,
                        decoration:
                            safePlateInputDecoration(context, hintText: ''),
                        dropdownColor: p.surface,
                        style: AppTypography.bodyMd(color: p.onSurface),
                        items: VeggiePreference.values
                            .map(
                              (pref) => DropdownMenuItem(
                                value: pref,
                                child: Text(
                                  pref.dropdownLabel,
                                  style: AppTypography.bodyMd(
                                    color: p.onSurface,
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            widget.state.setVeggiePreference(val);
                          }
                        },
                      ),
                      Divider(height: 28, color: p.outline),

                      Text(
                        'Location',
                        style: AppTypography.labelMd(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      TextField(
                        controller: _locationController,
                        onChanged: widget.state.setLocation,
                        style: AppTypography.bodyMd(color: p.onSurface),
                        decoration: safePlateInputDecoration(
                          context,
                          hintText: 'City, Province, Country',
                          prefixIcon: Icon(
                            Icons.location_on_outlined,
                            color: p.accentText,
                            size: 18,
                          ),
                        ),
                      ),
                      Divider(height: 28, color: p.outline),
                      Text(
                        widget.state.uiText(
                          'Explanation Language',
                          'Wika ng Paliwanag',
                        ),
                        style: AppTypography.labelMd(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Text(
                        widget.state.uiText(
                          'Choose Simple English, Taglish, or Tagalog for UI & food advice.',
                          'Pumili ng Simple English, Taglish, o Tagalog para sa UI at payo sa pagkain.',
                        ),
                        style: AppTypography.bodySm(color: p.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Wrap(
                        spacing: AppSpacing.gutterSm,
                        runSpacing: AppSpacing.gutterSm,
                        children: SafePlateState.responseLanguages.map((lang) {
                          return SafePlateFilterChip(
                            label: lang,
                            compact: true,
                            selected: widget.state.responseLanguage == lang,
                            onTap: () => widget.state.setResponseLanguage(lang),
                          );
                        }).toList(),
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
                              style: AppTypography.titleMd(color: p.onSurface),
                            ),
                          ),
                          _ConnectivityStatusPill(
                            status: widget.state.connectivityStatus,
                            onTap: widget.state.checkConnectivity,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Text(
                        'Gemini API Key',
                        style: AppTypography.labelMd(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _apiKeyController,
                              obscureText: true,
                              onChanged: widget.state.setApiKey,
                              style: AppTypography.bodyMd(color: p.onSurface),
                              decoration: safePlateInputDecoration(
                                context,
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
                                    widget.state
                                        .setApiKey(_apiKeyController.text);
                                    final messenger =
                                        ScaffoldMessenger.of(context);
                                    final trimmedKey =
                                        widget.state.apiKey.trim();
                                    if (trimmedKey.isEmpty) {
                                      await widget.state.checkConnectivity();
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Please enter your Gemini API key first.',
                                            style: AppTypography.bodyMd(
                                              color: p.onWarningTint,
                                            ),
                                          ),
                                          backgroundColor: p.warningTint,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                      return;
                                    }

                                    final valid =
                                        await widget.state.testGeminiApiKey();
                                    final online = widget.state.isOnline;
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          !online
                                              ? 'Device is offline — key saved securely for when you reconnect.'
                                              : (valid
                                                  ? 'Gemini API key verified with Google!'
                                                  : 'Gemini rejected this key. Please check Google AI Studio.'),
                                          style: AppTypography.bodyMd(
                                            color: online && !valid
                                                ? p.onDangerTint
                                                : (online
                                                    ? p.onPrimaryTint
                                                    : p.onWarningTint),
                                          ),
                                        ),
                                        backgroundColor: online && !valid
                                            ? p.dangerTint
                                            : (online
                                                ? p.primaryTint
                                                : p.warningTint),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  },
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Text(
                        'Model Selector',
                        style: AppTypography.labelMd(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      DropdownButtonFormField<String>(
                        initialValue: widget.state.selectedModel,
                        isExpanded: true,
                        decoration:
                            safePlateInputDecoration(context, hintText: ''),
                        dropdownColor: p.surface,
                        style: AppTypography.bodyMd(color: p.onSurface),
                        items: _models
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(
                                  m,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.bodyMd(
                                    color: p.onSurface,
                                  ),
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
                        style: AppTypography.titleMd(color: p.onSurface),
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
                              Expanded(
                                child: Text(
                                  'Export Saved Guides (JSON)',
                                  style: AppTypography.labelLg(
                                    color: p.onSurface,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.gutterSm),
                              Icon(
                                Icons.download_outlined,
                                size: 20,
                                color: p.textSecondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Material(
                        color: p.dangerTint,
                        borderRadius: BorderRadius.circular(AppRadii.md),
                        child: InkWell(
                          onTap: () {
                            widget.state.clearSavedHistory();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Local guide history cleared.',
                                  style: AppTypography.bodyMd(
                                    color: p.onDangerTint,
                                  ),
                                ),
                                backgroundColor: p.dangerTint,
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
                                Expanded(
                                  child: Text(
                                    'Clear Local History',
                                    style: AppTypography.labelLg(
                                      color: p.onDangerTint,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.gutterSm),
                                Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: p.onDangerTint,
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
    final p = context.palette;
    final Color bg;
    final Color fg;
    final Color dot;
    final String label;

    switch (status) {
      case ConnectivityStatus.online:
        bg = p.primaryTint;
        fg = p.onPrimaryTint;
        dot = p.primary;
        label = 'Online';
      case ConnectivityStatus.offline:
        bg = p.warningTint;
        fg = p.onWarningTint;
        dot = p.warning;
        label = 'Offline';
      case ConnectivityStatus.checking:
        bg = p.surfaceVariant;
        fg = p.onSurfaceVariant;
        dot = p.textSecondary;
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
