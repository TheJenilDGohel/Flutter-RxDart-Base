import 'package:material_ui/material_ui.dart';
import 'package:{{project_name}}/l10n/generated/app_localizations.dart';
import 'package:{{project_name}}/resources/res_colors.dart';

/// Centered loading indicator using the design-token primary color.
class AppLoadingState extends StatelessWidget {
  const AppLoadingState({super.key, this.semanticLabel});

  /// Optional localized purpose for a specific loading operation.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        liveRegion: true,
        child: CircularProgressIndicator(
          color: ResColors.primary,
          semanticsLabel: semanticLabel ??
              AppLocalizations.of(context)?.loadingStatus ??
              'Loading',
        ),
      ),
    );
  }
}
