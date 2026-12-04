import 'package:flutter/material.dart';
import '../models/safeplate_models.dart';
import '../theme/safeplate_theme.dart';

/// Elevated card matching the active theme's surface, radius, and shadow.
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
    final p = context.palette;
    final effectiveBorder = borderColor ??
        (p == SafePlatePalette.highContrast ? p.outline : null);
    final decoration = BoxDecoration(
      color: p.surface,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      border: effectiveBorder != null ? Border.all(color: effectiveBorder) : null,
      boxShadow: p.cardShadow,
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

/// Primary CTA button matching `12px` radius and active theme primary/onPrimary.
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
    final p = context.palette;
    final btn = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        disabledBackgroundColor: p.surfaceVariant,
        disabledForegroundColor: p.textSecondary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterXl,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        textStyle: AppTypography.labelLg(color: p.onPrimary),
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

/// Secondary outlined button (`1px` primary border, accentText ink).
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
    final p = context.palette;
    final btn = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: p.surface,
        foregroundColor: p.accentText,
        side: BorderSide(color: p.primary),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.gutterLg,
          vertical: 12,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        textStyle: AppTypography.labelLg(color: p.accentText),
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

/// Circular 40x40 icon button with 1px outline border.
class SafePlateCircleIconButton extends StatelessWidget {
  const SafePlateCircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Tooltip(
      message: tooltip ?? '',
      child: Material(
        color: p.surface,
        shape: CircleBorder(
          side: BorderSide(color: p.outline),
        ),
        child: InkWell(
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, size: 20, color: iconColor ?? p.onSurface),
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
    final p = context.palette;
    return Material(
      color: selected ? p.primary : p.surface,
      shape: StadiumBorder(
        side: selected ? BorderSide.none : BorderSide(color: p.outline),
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
              color: selected ? p.onPrimary : p.onSurface,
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
    final p = context.palette;
    final bg = warningStyle ? p.warningTint : p.primaryTint;
    final fg = warningStyle ? p.onWarningTint : p.onPrimaryTint;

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
    final p = context.palette;
    final Color bg;
    final Color fg;
    final String text;
    final IconData icon;

    switch (verdict) {
      case SafetyVerdict.safe:
        bg = expandedBanner ? p.primary : p.primaryTint;
        fg = expandedBanner ? p.onPrimary : p.onPrimaryTint;
        text = expandedBanner ? 'SAFE TO EAT' : 'SAFE';
        icon = Icons.check_circle_outline;
      case SafetyVerdict.moderation:
        bg = expandedBanner ? p.warning : p.warningTint;
        fg = expandedBanner ? p.onWarning : p.onWarningTint;
        text = expandedBanner ? 'EAT IN MODERATION' : 'MODERATION';
        icon = Icons.warning_amber_rounded;
      case SafetyVerdict.avoid:
        bg = expandedBanner ? p.danger : p.dangerTint;
        fg = expandedBanner ? p.onDanger : p.onDangerTint;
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

/// Standard SafePlate text input decoration (`12px` radius, theme-aware borders & text).
InputDecoration safePlateInputDecoration(
  BuildContext context, {
  required String hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
  Color? fillColor,
}) {
  final p = context.palette;
  return InputDecoration(
    hintText: hintText,
    hintStyle: AppTypography.bodyMd(color: p.textSecondary),
    filled: true,
    fillColor: fillColor ?? p.background,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.gutterMd,
      vertical: 12,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
      borderSide: BorderSide(color: p.outline),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
      borderSide: BorderSide(color: p.outline),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.md),
      borderSide: BorderSide(color: p.primary, width: 1.5),
    ),
  );
}
