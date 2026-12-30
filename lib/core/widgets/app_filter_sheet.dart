import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// One titled group of filter controls inside an [AppFilterSheet].
class AppFilterSection {
  const AppFilterSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;
}

/// Shared modal bottom sheet that hosts a screen's existing filter controls.
///
/// The sheet is presentation only: it receives already-built controls (the
/// screen keeps ownership of every filter value and of the code that applies
/// them), groups them under section titles, and exposes Apply/Reset actions.
/// Theme, RTL alignment, scrolling, and keyboard insets are handled here so
/// every screen gets the same compact filter experience.
class AppFilterSheet extends StatelessWidget {
  const AppFilterSheet({
    super.key,
    required this.title,
    required this.sections,
    required this.onApply,
    required this.onReset,
  });

  final String title;
  final List<AppFilterSection> sections;
  final VoidCallback onApply;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.only(
          start: AppSpacing.lg,
          end: AppSpacing.lg,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.navy,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final section in sections) ...[
                      Text(
                        section.title,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(
                              color: AppTheme.secondaryText,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ...section.children,
                      const SizedBox(height: AppSpacing.lg),
                    ],
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onReset,
                    child: Text(
                      l10n.clearFilters,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: onApply,
                    child: Text(
                      l10n.applyFilters,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
