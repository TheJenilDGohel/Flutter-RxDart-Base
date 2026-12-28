import 'package:material_ui/material_ui.dart';
import 'package:adaptive_units/adaptive_units.dart';
import 'package:{{project_name}}/resources/res_colors.dart';

/// Reusable card container with standardized borders, shadows, and padding.
/// An actionable card represents one action; keep secondary controls in a
/// non-actionable card or beside it, not nested in the actionable InkWell.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius,
    this.boxShadow,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderRadius;
  final List<BoxShadow>? boxShadow;
  final VoidCallback? onTap;

  /// Optional name when the actionable child has no meaningful text or label.
  /// Leave null when the child already supplies the accessible name.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius ?? 16.r);
    final padding = this.padding ?? EdgeInsets.all(16.w);

    final Widget content = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? ResColors.cardBackground,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? ResColors.border,
          width: 1,
        ),
        boxShadow: boxShadow ??
            [
              BoxShadow(
                color: ResColors.black.withValues(alpha: 0.04),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              ),
      ),
    );

    if (onTap != null) {
      return Semantics(
        button: true,
        enabled: true,
        label: semanticLabel,
        child: content,
      );
    }

    return content;
  }
}
