import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/safeplate_models.dart';
import '../state/safeplate_state.dart';
import '../theme/safeplate_theme.dart';
import '../widgets/safeplate_widgets.dart';
import 'food_safety_result_screen.dart';
import 'safe_market_list_screen.dart';
import 'safe_meal_ideas_screen.dart';
import 'whats_in_my_kitchen_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.state});

  final SafePlateState state;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _dishController = TextEditingController();
  final _sideController = TextEditingController();
  final _detailsController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _dishController.dispose();
    _sideController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  void _openMealIdeas(String category) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SafeMealIdeasScreen(
          state: widget.state,
          category: category,
        ),
      ),
    );
  }

  Future<void> _scanFoodPhoto(ImageSource source) async {
    final p = context.palette;
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      final bytes = await picked.readAsBytes();
      final lowerName = picked.name.toLowerCase();
      final mimeType = lowerName.endsWith('.png') ? 'image/png' : 'image/jpeg';

      final guide = await widget.state.analyzeImageAsync(
        imageBytes: bytes,
        mimeType: mimeType,
      );
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => FoodSafetyResultScreen(
            state: widget.state,
            initialGuide: guide,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not open camera or gallery on this device.',
            style: AppTypography.bodyMd(color: p.onWarningTint),
          ),
          backgroundColor: p.warningTint,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _showScanPickerSheet() async {
    final p = context.palette;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: p.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.xl),
        ),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gutterXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Scan Label, Menu or Stall',
                style: AppTypography.titleLg(color: p.onSurface),
              ),
              const SizedBox(height: AppSpacing.gutterXs),
              Text(
                'Snap or upload a photo of a nutrition label, menu, or food stall to check hidden triggers.',
                style: AppTypography.bodySm(color: p.textSecondary),
              ),
              const SizedBox(height: AppSpacing.gutterLg),
              SafePlatePrimaryButton(
                label: 'Take Photo (Camera)',
                icon: Icons.photo_camera_outlined,
                onPressed: () => Navigator.pop(context, ImageSource.camera),
              ),
              const SizedBox(height: AppSpacing.gutterSm),
              SafePlateSecondaryButton(
                label: 'Choose from Gallery',
                icon: Icons.photo_library_outlined,
                fullWidth: true,
                onPressed: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
    if (source != null) {
      await _scanFoodPhoto(source);
    }
  }

  Future<void> _checkFood({String? presetDish, String? presetSide}) async {
    final guide = await widget.state.analyzeFoodAsync(
      dishName: presetDish ?? _dishController.text,
      sideDish: presetSide ?? _sideController.text,
      details: _detailsController.text,
    );
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FoodSafetyResultScreen(
          state: widget.state,
          initialGuide: guide,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final glasses = widget.state.hydrationGlasses;
        final target = widget.state.hydrationTarget;
        final ml = glasses * 250;
        final progress = (glasses / target).clamp(0.0, 1.0);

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
                // Top Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: p.primaryTint,
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                            child: Image.asset(
                              'assets/images/logo.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.eco,
                                color: p.accentText,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.gutterSm),
                        Text(
                          'SafePlate',
                          style: AppTypography.headlineMd(color: p.onBackground),
                        ),
                      ],
                    ),
                    Flexible(
                      child: Material(
                        color: p.surface,
                        shape: StadiumBorder(
                          side: BorderSide(color: p.outline),
                        ),
                        child: InkWell(
                          onTap: () => widget.state.setTabIndex(3),
                          customBorder: const StadiumBorder(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.gutterMd,
                              vertical: 6,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    widget.state.profileSummaryPill,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.labelSm(
                                      color: p.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.gutterXs),
                                Icon(
                                  Icons.edit_outlined,
                                  size: 14,
                                  color: p.accentText,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterSm),

                // Location Sub-header
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: p.accentText,
                    ),
                    const SizedBox(width: AppSpacing.gutterXs),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          text: 'Local ingredients set to: ',
                          style: AppTypography.bodySm(color: p.textSecondary),
                          children: [
                            TextSpan(
                              text: widget.state.shortLocation,
                              style: AppTypography.bodySm(color: p.onSurface)
                                  .copyWith(fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                if (widget.state.isOffline) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: AppSpacing.gutterSm,
                    ),
                    decoration: BoxDecoration(
                      color: p.warningTint,
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.cloud_off_outlined,
                          size: 18,
                          color: p.onWarningTint,
                        ),
                        const SizedBox(width: AppSpacing.gutterSm),
                        Expanded(
                          child: Text(
                            'Offline Mode — Using local food rules & saved guides',
                            style: AppTypography.bodySm(
                              color: p.onWarningTint,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: widget.state.checkConnectivity,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.gutterSm,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text(
                            'Retry',
                            style: AppTypography.labelSm(
                              color: p.onWarningTint,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.gutterLg),
                ],

                // Hero Input Card
                SafePlateCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.state.uiText(
                          'What do you want to eat?',
                          'Ano ang gusto mong kainin?',
                        ),
                        style: AppTypography.titleLg(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Text(
                        widget.state.uiText('Dish Name', 'Pangalan ng Ulam'),
                        style: AppTypography.labelMd(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      TextField(
                        controller: _dishController,
                        style: AppTypography.bodyMd(color: p.onSurface),
                        decoration: safePlateInputDecoration(
                          context,
                          hintText: 'e.g., Spicy Fried Chicken',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      Text(
                        'Side Dish / Drink (Optional)',
                        style: AppTypography.labelMd(color: p.onSurface),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      TextField(
                        controller: _sideController,
                        style: AppTypography.bodyMd(color: p.onSurface),
                        decoration: safePlateInputDecoration(
                          context,
                          hintText:
                              'e.g., Iced Coffee, Steamed Rice, Calamansi Dip',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      TextField(
                        controller: _detailsController,
                        maxLines: 2,
                        style: AppTypography.bodyMd(color: p.onSurface),
                        decoration: safePlateInputDecoration(
                          context,
                          hintText:
                              'Extra details (e.g., extra spicy, deep-fried, no veggies)...',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Text(
                        'Portion Size',
                        style: AppTypography.labelMd(color: p.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.gutterXs),
                      Wrap(
                        spacing: AppSpacing.gutterSm,
                        runSpacing: AppSpacing.gutterSm,
                        children: PortionSize.values
                            .map(
                              (portion) => SafePlateFilterChip(
                                label: portion.label,
                                compact: true,
                                selected:
                                    widget.state.selectedPortion == portion,
                                onTap: () => widget.state.setPortion(portion),
                              ),
                            )
                            .toList(),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      SafePlatePrimaryButton(
                        label: widget.state.isAnalyzing
                            ? widget.state.uiText(
                                'Analyzing with SafePlate...',
                                'Sinusuri ng SafePlate...',
                              )
                            : widget.state.uiText(
                                "Check Dos, Don'ts & Calories",
                                "Suriin ang Dos, Don'ts & Calories",
                              ),
                        icon: Icons.verified_user_outlined,
                        onPressed:
                            widget.state.isAnalyzing ? null : () => _checkFood(),
                      ),
                      const SizedBox(height: AppSpacing.gutterSm),
                      SafePlateSecondaryButton(
                        label: widget.state.uiText(
                          'Scan Label, Menu or Stall',
                          'I-scan ang Label, Menu o Tindahan',
                        ),
                        icon: Icons.document_scanner_outlined,
                        fullWidth: true,
                        onPressed: widget.state.isAnalyzing
                            ? null
                            : _showScanPickerSheet,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Multi-Condition Active Banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.gutterMd,
                    vertical: AppSpacing.gutterSm,
                  ),
                  decoration: BoxDecoration(
                    color: p.primaryTint,
                    borderRadius: BorderRadius.circular(AppRadii.full),
                    border: Border.all(
                      color: p.primary.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.filter_alt_outlined,
                        size: 18,
                        color: p.onPrimaryTint,
                      ),
                      const SizedBox(width: AppSpacing.gutterSm),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: 'Conflict Filter Active: ',
                            style: AppTypography.bodySm(color: p.onPrimaryTint)
                                .copyWith(fontWeight: FontWeight.w600),
                            children: [
                              TextSpan(
                                text: widget.state.conflictBannerText,
                                style: AppTypography.bodySm(
                                  color: p.onPrimaryTint,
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

                // Daily Hydration Card
                SafePlateCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Daily Hydration (UTI & Kidney Support)',
                              style: AppTypography.titleMd(color: p.onSurface),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gutterSm),
                          Flexible(
                            child: Text(
                              '$glasses / $target glasses (${_formatNumber(ml)} ml)',
                              textAlign: TextAlign.right,
                              style: AppTypography.labelMd(color: p.accentText),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.full),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          backgroundColor: p.surfaceVariant,
                          valueColor: AlwaysStoppedAnimation<Color>(p.primary),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.gutterMd),
                      Wrap(
                        spacing: AppSpacing.gutterSm,
                        runSpacing: AppSpacing.gutterSm,
                        children: [
                          SafePlateActionChip(
                            label: '+1 Water',
                            icon: Icons.water_drop_outlined,
                            onTap: () => widget.state.addHydration(1),
                          ),
                          SafePlateActionChip(
                            label: '+1 Buko Juice',
                            icon: Icons.local_drink_outlined,
                            onTap: () => widget.state.addHydration(1),
                          ),
                          SafePlateActionChip(
                            label: 'Log Coffee/Soda',
                            icon: Icons.warning_amber_rounded,
                            warningStyle: true,
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Logged trigger drink — pair with 1 extra glass of plain water.',
                                    style: AppTypography.bodyMd(
                                      color: p.onWarningTint,
                                    ),
                                  ),
                                  backgroundColor: p.warningTint,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Quick Ideas Section
                Text(
                  widget.state.uiText(
                    'Need safe meal ideas?',
                    'Kailangan ng ligtas na ideya?',
                  ),
                  style: AppTypography.titleMd(color: p.onBackground),
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.gutterMd,
                  crossAxisSpacing: AppSpacing.gutterMd,
                  childAspectRatio: widget.state.textScale > 1.2 ? 0.95 : 1.25,
                  children: [
                    _QuickIdeaTile(
                      icon: Icons.wb_sunny_outlined,
                      title: 'Safe Breakfast',
                      subtitle: 'Oats, eggs, bananas',
                      onTap: () => _openMealIdeas('Safe Breakfast'),
                    ),
                    _QuickIdeaTile(
                      icon: Icons.lunch_dining_outlined,
                      title: 'Light Lunch',
                      subtitle: 'Grilled fish & rice',
                      onTap: () => _openMealIdeas('Light Lunch'),
                    ),
                    _QuickIdeaTile(
                      icon: Icons.dinner_dining_outlined,
                      title: 'Gentle Dinner',
                      subtitle: 'Steamed chicken',
                      onTap: () => _openMealIdeas('Gentle Dinner'),
                    ),
                    _QuickIdeaTile(
                      icon: Icons.bakery_dining_outlined,
                      title: 'Soothing Snacks',
                      subtitle: 'Crackers & buko',
                      onTap: () => _openMealIdeas('Soothing Snacks'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.gutterLg),

                // Kitchen & Market Quick Tools
                Text(
                  'Local Kitchen & Market Tools',
                  style: AppTypography.titleMd(color: p.onBackground),
                ),
                const SizedBox(height: AppSpacing.gutterMd),
                Row(
                  children: [
                    Expanded(
                      child: SafePlateCard(
                        padding: const EdgeInsets.all(AppSpacing.gutterLg),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WhatsInMyKitchenScreen(
                                state: widget.state,
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: p.primaryTint,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              child: Icon(
                                Icons.kitchen_outlined,
                                color: p.onPrimaryTint,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'My Kitchen',
                                    style: AppTypography.labelLg(
                                      color: p.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'Use pantry items',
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
                    ),
                    const SizedBox(width: AppSpacing.gutterMd),
                    Expanded(
                      child: SafePlateCard(
                        padding: const EdgeInsets.all(AppSpacing.gutterLg),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SafeMarketListScreen(
                                state: widget.state,
                              ),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: p.primaryTint,
                                borderRadius:
                                    BorderRadius.circular(AppRadii.md),
                              ),
                              child: Icon(
                                Icons.shopping_basket_outlined,
                                color: p.onPrimaryTint,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.gutterSm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Market List',
                                    style: AppTypography.labelLg(
                                      color: p.onSurface,
                                    ),
                                  ),
                                  Text(
                                    'Offline checklist',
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
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatNumber(int value) {
    final s = value.toString();
    if (s.length <= 3) return s;
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }
}

class _QuickIdeaTile extends StatelessWidget {
  const _QuickIdeaTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SafePlateCard(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: p.primaryTint,
              borderRadius: BorderRadius.circular(AppRadii.md),
            ),
            child: Icon(
              icon,
              size: 20,
              color: p.onPrimaryTint,
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTypography.titleMd(color: p.onSurface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: AppTypography.bodySm(color: p.textSecondary),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
