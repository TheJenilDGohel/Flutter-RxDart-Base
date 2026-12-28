import 'package:material_ui/material_ui.dart';
import 'package:adaptive_units/adaptive_units.dart';
import 'package:{{project_name}}/l10n/generated/app_localizations.dart';
import 'package:{{project_name}}/resources/app_typography.dart';
import 'package:{{project_name}}/resources/res_colors.dart';

/// Production-ready standardized button supporting:
/// - Built-in [loading] indicator (disables taps and shows spinner)
/// - [enabled] state
/// - Decorative [prefix] and [suffix] icon widgets; independent actions live beside the button
/// - ScreenUtil responsive scaling
class CommonButton extends StatelessWidget {
  const CommonButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.prefix,
    this.suffix,
    this.width,
    this.height,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.borderRadius,
    this.padding,
    this.textStyle,
    this.loading = false,
    this.enabled = true,
  });

  final String text;
  final VoidCallback? onPressed;
  final Widget? prefix;
  final Widget? suffix;
  final double? width;
  final double? height;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? borderRadius;
  final EdgeInsetsGeometry? padding;
  final TextStyle? textStyle;
  final bool loading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final isInteractive = enabled && !loading && onPressed != null;
    final effectiveBg = !enabled
        ? ResColors.disabled
        : (backgroundColor ?? ResColors.primary);
    final effectiveText = textColor ?? ResColors.white;
    final radius = BorderRadius.circular(borderRadius ?? 12.r);
    final loadingStatus =
        AppLocalizations.of(context)?.loadingStatus ?? 'Loading';

    return SizedBox(
      width: width ?? double.infinity,
      height: height ?? 50.h,
      child: ElevatedButton(
        onPressed: isInteractive ? onPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveBg,
          foregroundColor: effectiveText,
          disabledBackgroundColor: ResColors.disabled,
          disabledForegroundColor: ResColors.textDisabled,
          padding: padding ?? EdgeInsets.symmetric(horizontal: 16.w),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: borderColor != null
                ? BorderSide(color: borderColor!)
                : BorderSide.none,
          ),
          elevation: 0,
        ),
        child: loading
            ? Semantics(
                label: text,
                value: loadingStatus,
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: 22.r,
                    height: 22.r,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(effectiveText),
                    ),
                  ),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (prefix != null) ...[
                    prefix!,
                    SizedBox(width: 8.w),
                  ],
                  Flexible(
                    child: Text(
                      text,
                      style: textStyle ??
                          AppTypography.button().copyWith(color: effectiveText),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (suffix != null) ...[
                    SizedBox(width: 8.w),
                    suffix!,
                  ],
                ],
              ),
      ),
    );
  }
}
