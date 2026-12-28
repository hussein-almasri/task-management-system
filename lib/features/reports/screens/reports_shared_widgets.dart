import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../tasks/models/task.dart';
import '../models/reports_report.dart';

/// Locale-aware number formatting shared by the report screens.
String formatReportNumber(BuildContext context, num value) =>
    intl.NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(value);

/// Semantic status colors used by report bars and tiles: green for
/// completed/positive, blue for in-progress, orange for pending/waiting,
/// gray for cancelled. Values come from the existing theme tokens so the
/// reports match the status badges used elsewhere in the app.
Color reportStatusColor(TaskStatus status) => switch (status) {
  TaskStatus.completed => AppTheme.statusCompleted,
  TaskStatus.inProgress => AppTheme.statusInProgress,
  TaskStatus.pending => AppTheme.warning,
  TaskStatus.onHold => AppTheme.statusOnHold,
  TaskStatus.cancelled => AppTheme.statusCancelled,
};

/// Semantic priority colors from the existing theme tokens (red urgent,
/// orange high, blue medium, gray low).
Color reportPriorityColor(TaskPriority priority) => switch (priority) {
  TaskPriority.low => AppTheme.priorityLow,
  TaskPriority.medium => AppTheme.priorityMedium,
  TaskPriority.high => AppTheme.priorityHigh,
  TaskPriority.urgent => AppTheme.priorityUrgent,
};

/// White card with a navy section title and optional subtitle/trailing —
/// the same section container the reports overview has always used, now
/// shared with the drill-down screens.
class ReportSectionCard extends StatelessWidget {
  const ReportSectionCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: const TextStyle(
                  color: AppTheme.mutedText,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

/// One label/count/color triple for [ReportDistributionList].
class ReportDistributionRow {
  const ReportDistributionRow({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;
}

/// Compact distribution rows with semantic horizontal bars, used by the
/// overview, department details, and employee details screens.
class ReportDistributionList extends StatelessWidget {
  const ReportDistributionList({super.key, required this.rows});

  final List<ReportDistributionRow> rows;

  @override
  Widget build(BuildContext context) {
    final maxCount = rows.fold<int>(
      0,
      (maximum, row) => row.count > maximum ? row.count : maximum,
    );
    return Column(
      children: [
        for (final row in rows) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  row.label,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                formatReportNumber(context, row.count),
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: maxCount == 0 ? 0 : row.count / maxCount,
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: AppTheme.border,
            color: row.color,
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

/// Thin semantic progress bar (0..1) with a guarded value.
class ReportProgressBar extends StatelessWidget {
  const ReportProgressBar({
    super.key,
    required this.value,
    this.color = AppTheme.statusCompleted,
    this.minHeight = 6,
  });

  final double value;
  final Color color;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final ratio = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    return LinearProgressIndicator(
      value: ratio,
      minHeight: minHeight,
      borderRadius: BorderRadius.circular(8),
      backgroundColor: AppTheme.border,
      color: color,
    );
  }
}

/// Compact donut for completion percentages. [value] is a ratio (0..1)
/// built from values that already exist in the report.
class ReportDonut extends StatelessWidget {
  const ReportDonut({
    super.key,
    required this.value,
    required this.color,
    required this.child,
    this.size = 120,
  });

  final double value;
  final Color color;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ratio = value.isFinite ? value.clamp(0.0, 1.0) : 0.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: ratio,
              strokeWidth: 10,
              strokeCap: StrokeCap.round,
              backgroundColor: AppTheme.border,
              color: color,
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// One KPI tile value for [ReportKpiGrid].
class ReportKpiItem {
  const ReportKpiItem({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color? color;
}

/// Responsive KPI grid: two columns on narrow screens, more on wide ones.
class ReportKpiGrid extends StatelessWidget {
  const ReportKpiGrid({super.key, required this.items});

  final List<ReportKpiItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 820
            ? 4
            : constraints.maxWidth >= 520
            ? 3
            : 2;
        final itemWidth = (constraints.maxWidth - (columns - 1) * 10) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final item in items)
              SizedBox(
                width: itemWidth,
                child: _ReportKpiTile(item: item),
              ),
          ],
        );
      },
    );
  }
}

class _ReportKpiTile extends StatelessWidget {
  const _ReportKpiTile({required this.item});

  final ReportKpiItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 100),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.inputFill,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, color: item.color ?? AppTheme.navy, size: 20),
          const SizedBox(height: 10),
          Text(
            formatReportNumber(context, item.value),
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            item.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

/// Tappable navigation row used by the reports overview to reach the
/// department and employee drill-down levels.
class ReportNavRow extends StatelessWidget {
  const ReportNavRow({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final radius = BorderRadius.circular(AppRadius.control);
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: radius,
        border: Border.all(color: AppTheme.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.avatarBackground,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Icon(icon, color: AppTheme.navy, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.mutedText,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                isRtl ? Icons.chevron_left : Icons.chevron_right,
                color: AppTheme.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact employee row shared by the employee lists: identity with an
/// initials avatar, the statistics the report already provides, a compact
/// progress bar, and a chevron when a detail screen can open. The
/// completion ratio uses completed/assigned with a zero guard — the same
/// completed/total logic the report exposes as `completion_rate`.
class ReportEmployeeRow extends StatelessWidget {
  const ReportEmployeeRow({
    super.key,
    required this.name,
    required this.onTap,
    this.statistics,
  });

  final String name;
  final EmployeeStatistics? statistics;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final stats = statistics;
    final completed = stats?.statusCounts[TaskStatus.completed] ?? 0;
    final assigned = stats?.assignedTaskCount ?? 0;
    final completionRatio = assigned == 0 ? 0.0 : completed / assigned;
    final canOpen = stats != null && onTap != null;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final radius = BorderRadius.circular(AppRadius.control);
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: radius,
        border: Border.all(color: AppTheme.border),
      ),
      child: InkWell(
        onTap: canOpen ? onTap : null,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              AppUserAvatar(name: name, radius: 20),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.navy,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (canOpen) ...[
                          const SizedBox(width: AppSpacing.xs),
                          Icon(
                            isRtl ? Icons.chevron_left : Icons.chevron_right,
                            size: 18,
                            color: AppTheme.mutedText,
                          ),
                        ],
                      ],
                    ),
                    if (stats != null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.assignedTasksMetric(assigned),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.mutedText,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            l10n.statusMetric(completed, l10n.completed),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.mutedText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ReportProgressBar(value: completionRatio),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${(completionRatio * 100).toStringAsFixed(0)}%',
                            style: const TextStyle(
                              color: AppTheme.navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
