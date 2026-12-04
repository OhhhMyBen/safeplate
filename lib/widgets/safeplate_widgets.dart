import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../theme/safeplate_theme.dart';

/// Elevated card (`#FFFFFF`, 16px radius, soft ambient shadow, no harsh border).
class SafePlateCard extends StatelessWidget {
  const SafePlateCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.gutterXl),
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      border: borderColor != null ? Border.all(color: borderColor!) : null,
      boxShadow: AppShadows.card,
    );

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: Ink(
            decoration: decoration,
            padding: padding,
            child: child,
          ),
        ),
      );
    }

    return Container(
      decoration: decoration,
      padding: padding,
      child: child,
    );
  }
}

/// Semantic tinted container with a 4px left accent bar (Dos / Don'ts).
class SemanticAccentCard extends StatelessWidget {
  const SemanticAccentCard({
    super.key,
    required this.backgroundColor,
    required this.accentColor,
    required this.child,
  });

  final Color backgroundColor;
  final Color accentColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border(
          left: BorderSide(color: accentColor, width: 4),
        ),
      ),
      padding: const EdgeInsets.all(AppSpacing.gutterXl),
      child: child,
    );
  }
}

/// Primary CTA button matching `12px` radius, `#10B981` fill, `#002113` ink.
class SafePlatePrimaryButton extends StatelessWidget {
  const SafePlatePrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final btn = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.freshEmerald,
        foregroundColor: AppColors.onFreshEmerald,
        disabledBackgroundColor: AppColors.surfaceVariant,
        disabledForegroundColor: AppColors.textSecondary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterXl,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        textStyle: AppTypography.labelLg(color: AppColors.onFreshEmerald),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20),
            const SizedBox(width: AppSpacing.gutterSm),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

/// Secondary outlined button (`1px` `#10B981` border, `#006C49` text).
class SafePlateSecondaryButton extends StatelessWidget {
  const SafePlateSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final btn = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.emeraldText,
        side: const BorderSide(color: AppColors.freshEmerald),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterLg,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        textStyle: AppTypography.labelLg(color: AppColors.emeraldText),
      ),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            const SizedBox(width: AppSpacing.gutterXs),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    return fullWidth ? SizedBox(width: double.infinity, child: btn) : btn;
  }
}

/// Circular 40x40 icon button with 1px `#E2E8F0` border.
class SafePlateCircleIconButton extends StatelessWidget {
  const SafePlateCircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.iconColor = AppColors.onSurface,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(
          side: BorderSide(color: AppColors.outline),
        ),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: iconColor),
          ),
        ),
      ),
    );
  }
}

/// Selectable filter/condition/portion chip.
class SafePlateFilterChip extends StatelessWidget {
  const SafePlateFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.freshEmerald : AppColors.surface,
      shape: StadiumBorder(
        side: selected
            ? BorderSide.none
            : const BorderSide(color: AppColors.outline),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? AppSpacing.gutterMd : AppSpacing.gutterLg,
            vertical: compact ? 6 : AppSpacing.gutterSm,
          ),
          child: Text(
            label,
            style: AppTypography.labelMd(
              color: selected ? AppColors.onFreshEmerald : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

/// Tinted action pill (e.g., "+ Add Other", "+ Add Condition").
class SafePlateActionChip extends StatelessWidget {
  const SafePlateActionChip({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.warningStyle = false,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool warningStyle;

  @override
  Widget build(BuildContext context) {
    final bg = warningStyle ? AppColors.warningTint : AppColors.primaryTint;
    final fg =
        warningStyle ? AppColors.onWarningTint : AppColors.onPrimaryTint;

    return Material(
      color: bg,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: AppSpacing.gutterSm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: AppSpacing.gutterXs),
              ],
              Text(
                label,
                style: AppTypography.labelMd(color: fg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Verdict badge pill (`SAFE`, `MODERATION`, `AVOID`).
class VerdictBadge extends StatelessWidget {
  const VerdictBadge({
    super.key,
    required this.verdict,
    this.expandedBanner = false,
  });

  final SafetyVerdict verdict;
  final bool expandedBanner;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final String text;
    final IconData icon;

    switch (verdict) {
      case SafetyVerdict.safe:
        bg = expandedBanner ? AppColors.freshEmerald : AppColors.primaryTint;
        fg = expandedBanner
            ? AppColors.onFreshEmerald
            : AppColors.onPrimaryTint;
        text = expandedBanner ? 'SAFE TO EAT' : 'SAFE';
        icon = Icons.check_circle_outline;
      case SafetyVerdict.moderation:
        bg = expandedBanner ? AppColors.warning : AppColors.warningTint;
        fg = expandedBanner ? AppColors.onWarning : AppColors.onWarningTint;
        text = expandedBanner ? 'EAT IN MODERATION' : 'MODERATION';
        icon = Icons.warning_amber_rounded;
      case SafetyVerdict.avoid:
        bg = expandedBanner ? AppColors.danger : AppColors.dangerTint;
        fg = expandedBanner ? AppColors.surface : AppColors.onDangerTint;
        text = expandedBanner ? 'AVOID FOR NOW' : 'AVOID';
        icon = Icons.block;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterMd,
        vertical: AppSpacing.gutterXs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (expandedBanner) ...[
            Icon(icon, size: 16, color: fg),
            const SizedBox(width: AppSpacing.gutterXs),
          ],
          Text(
            text,
            style: expandedBanner
                ? AppTypography.labelMd(color: fg)
                : AppTypography.labelSm(color: fg),
          ),
        ],
      ),
    );
  }
}

/// Standard SafePlate text input decoration (`12px` radius, `#E2E8F0` border, `#10B981` focus).
InputDecoration safePlateInputDecoration({
  required String hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
  Color fillColor = AppColors.background,
}) {
  return InputDecoration(
    hintText: hintText,
    hintStyle: AppTypography.bodyMd(color: AppColors.textSecondary),
    filled: true,
    fillColor: fillColor,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.gutterMd,
      vertical: 12,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
      borderSide: const BorderSide(color: AppColors.outline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
      borderSide: const BorderSide(color: AppColors.outline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
      borderSide: const BorderSide(color: AppColors.freshEmerald, width: 1.5),
    ),
  );
}
