import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import '../widgets/safeplate_widgets.dart';

class FirstTimeSetupScreen extends StatefulWidget {
  const FirstTimeSetupScreen({super.key, required this.state});

  final SafePlateState state;

  @override
  State<FirstTimeSetupScreen> createState() => _FirstTimeSetupScreenState();
}

class _FirstTimeSetupScreenState extends State<FirstTimeSetupScreen> {
  late final TextEditingController _ageController;
  late final TextEditingController _locationController;
  late final TextEditingController _apiKeyController;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _ageController = TextEditingController(text: widget.state.age.toString());
    _locationController = TextEditingController(text: widget.state.location);
    _apiKeyController = TextEditingController(text: widget.state.apiKey);
  }

  @override
  void dispose() {
    _ageController.dispose();
    _locationController.dispose();
    _apiKeyController.dispose();
    super.dispose();
  }

  Future<void> _showAddConditionDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        title: Text(
          'Add Health Condition',
          style: AppTypography.titleLg(),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: safePlateInputDecoration(
            hintText: 'e.g., Gout, Diabetes, Gastritis',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: AppTypography.labelLg(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.freshEmerald,
              foregroundColor: AppColors.onFreshEmerald,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result != null && result.trim().isNotEmpty) {
      widget.state.addCustomCondition(result);
    }
  }

  void _saveAndContinue() {
    final parsedAge = int.tryParse(_ageController.text.trim());
    if (parsedAge != null) {
      widget.state.setAge(parsedAge);
    }
    widget.state.setLocation(_locationController.text);
    widget.state.setApiKey(_apiKeyController.text);
    widget.state.completeSetup();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final veggiePref = widget.state.veggiePreference;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.pageMargin,
                          AppSpacing.section,
                          AppSpacing.pageMargin,
                          AppSpacing.gutterLg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top Header
                            Column(
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryTint,
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.lg),
                                    boxShadow: AppShadows.card,
                                  ),
                                  child: const Icon(
                                    Icons.eco,
                                    color: AppColors.emeraldText,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.gutterSm),
                                Text(
                                  'Welcome to SafePlate',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.displayLgMobile(),
                                ),
                                const SizedBox(height: AppSpacing.gutterXs),
                                ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(maxWidth: 300),
                                  child: Text(
                                    "Personalized food Dos & Don'ts stored privately on your device.",
                                    textAlign: TextAlign.center,
                                    style: AppTypography.bodyMd(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.section),

                            // Card 1: Health Profile
                            SafePlateCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Health Profile',
                                    style: AppTypography.titleMd(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterLg),
                                  Text(
                                    'Your Age',
                                    style: AppTypography.labelMd(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  TextField(
                                    controller: _ageController,
                                    keyboardType: TextInputType.number,
                                    style: AppTypography.bodyMd(),
                                    decoration: safePlateInputDecoration(
                                      hintText: '23',
                                      fillColor: AppColors.surface,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterLg),
                                  Text(
                                    'Health Conditions',
                                    style: AppTypography.labelMd(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Wrap(
                                    spacing: AppSpacing.gutterSm,
                                    runSpacing: AppSpacing.gutterSm,
                                    children: [
                                      ...widget.state.conditions.entries.map(
                                        (entry) => SafePlateFilterChip(
                                          label: entry.key,
                                          selected: entry.value,
                                          onTap: () => widget.state
                                              .toggleCondition(entry.key),
                                        ),
                                      ),
                                      SafePlateActionChip(
                                        label: '+ Add Other',
                                        onTap: _showAddConditionDialog,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.gutterLg),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Vegetable Preference',
                                        style: AppTypography.labelMd(),
                                      ),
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
                                          veggiePref.shortLabel,
                                          style: AppTypography.labelSm(
                                            color: AppColors.onPrimaryTint,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Slider(
                                    value: veggiePref.index.toDouble(),
                                    min: 0,
                                    max: 2,
                                    divisions: 2,
                                    onChanged: (val) {
                                      widget.state.setVeggiePreference(
                                        VeggiePreference.values[val.round()],
                                      );
                                    },
                                  ),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: VeggiePreference.values
                                        .map(
                                          (pref) => GestureDetector(
                                            onTap: () => widget.state
                                                .setVeggiePreference(pref),
                                            child: Text(
                                              pref.shortLabel,
                                              style: AppTypography.labelSm(
                                                color: pref == veggiePref
                                                    ? AppColors.emeraldText
                                                    : AppColors.textSecondary,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterXl),

                            // Card 2: Local Availability
                            SafePlateCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Local Availability',
                                    style: AppTypography.titleMd(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  Text(
                                    'Your City / Location',
                                    style: AppTypography.labelMd(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  TextField(
                                    controller: _locationController,
                                    style: AppTypography.bodyMd(),
                                    decoration: safePlateInputDecoration(
                                      hintText:
                                          'e.g., Virac, Catanduanes, Philippines',
                                      fillColor: AppColors.surface,
                                      prefixIcon: const Icon(
                                        Icons.location_on_outlined,
                                        color: AppColors.emeraldText,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  Text(
                                    'Used to check local ingredient availability.',
                                    style: AppTypography.bodySm(),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.gutterXl),

                            // Card 3: AI Engine
                            SafePlateCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'AI Engine',
                                    style: AppTypography.titleMd(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterMd),
                                  Text(
                                    'Gemini API Key',
                                    style: AppTypography.labelMd(),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterXs),
                                  TextField(
                                    controller: _apiKeyController,
                                    obscureText: _obscureKey,
                                    style: AppTypography.bodyMd(),
                                    decoration: safePlateInputDecoration(
                                      hintText: 'AIzaSy...',
                                      fillColor: AppColors.surface,
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscureKey
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          color: AppColors.textSecondary,
                                          size: 20,
                                        ),
                                        onPressed: () => setState(
                                          () => _obscureKey = !_obscureKey,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.gutterSm),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'Get a free key from Google AI Studio',
                                          style: AppTypography.bodySm(
                                            color: AppColors.emeraldText,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.open_in_new,
                                        size: 14,
                                        color: AppColors.emeraldText,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Bottom Sticky CTA
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.pageMargin,
                        AppSpacing.gutterSm,
                        AppSpacing.pageMargin,
                        AppSpacing.gutterLg,
                      ),
                      child: Column(
                        children: [
                          SafePlatePrimaryButton(
                            label: 'Start Checking Food',
                            onPressed: _saveAndContinue,
                          ),
                          const SizedBox(height: AppSpacing.gutterXs),
                          TextButton(
                            onPressed: () => widget.state.completeSetup(),
                            child: Text(
                              'Skip for now',
                              style: AppTypography.labelMd(
                                color: AppColors.textSecondary,
                              ),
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
}
