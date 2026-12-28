import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';

/// Presentation-only data for a single dashboard statistic card.
///
/// Callers pass already-computed dashboard values; this class never
/// calculates or fetches business data.
class DashboardStatItem {
  const DashboardStatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;
}

/// Compact statistic card: tinted icon chip, wrapped label and a large,
/// semantically colored value on a white surface.
class DashboardStatCard extends StatelessWidget {
  const DashboardStatCard({super.key, required this.item});

  final DashboardStatItem item;

  @override
  Widget build(BuildContext context) {
    final valueLabel = intl.NumberFormat.decimalPattern(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(item.value);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: item.color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.small),
                  ),
                  child: Icon(item.icon, size: 15, color: item.color),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: Text(
                      item.label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              valueLabel,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: item.color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Responsive statistics grid: two columns on phones (one below 340dp),
/// three from 600dp and five from 960dp. Every row uses equal-width,
/// equal-height cards, and additional rows appear automatically when a
/// role has more statistics than fit one row.
class DashboardStatsGrid extends StatelessWidget {
  const DashboardStatsGrid({super.key, required this.items});

  final List<DashboardStatItem> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 960
            ? 5
            : constraints.maxWidth >= 600
            ? 3
            : constraints.maxWidth < 300
            ? 1
            : 2;
        final rows = <List<DashboardStatItem>>[];
        for (var index = 0; index < items.length; index += columns) {
          final end = index + columns < items.length
              ? index + columns
              : items.length;
          rows.add(items.sublist(index, end));
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (rowIndex, row) in rows.indexed)
              Padding(
                padding: EdgeInsets.only(
                  bottom: rowIndex == rows.length - 1 ? 0 : 10,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var slot = 0; slot < columns; slot++) ...[
                      if (slot > 0) const SizedBox(width: 10),
                      if (slot < row.length)
                        Expanded(child: DashboardStatCard(item: row[slot]))
                      else
                        const Expanded(child: SizedBox()),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Compact dashboard section header: optional tinted icon chip, title,
/// optional subtitle and optional trailing action. Receives display strings
/// only.
class DashboardSectionHeader extends StatelessWidget {
  const DashboardSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    );
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppTheme.avatarBackground,
              borderRadius: BorderRadius.circular(AppRadius.small),
            ),
            child: Icon(icon, size: 16, color: AppTheme.navy),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(child: heading),
        if (trailing != null) ...[
          const SizedBox(width: AppSpacing.sm),
          trailing!,
        ],
      ],
    );
  }
}

/// Compact welcome section: the existing avatar, greeting, subtitle and the
/// optional existing action (for example Create task). Receives display
/// strings and the existing callback only.
class DashboardWelcomeHeader extends StatelessWidget {
  const DashboardWelcomeHeader({
    super.key,
    required this.greeting,
    required this.userName,
    required this.subtitle,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final String greeting;
  final String userName;
  final String subtitle;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final showAction = onAction != null && actionLabel != null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        AppUserAvatar(name: userName, radius: 20),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.secondaryText,
                ),
              ),
            ],
          ),
        ),
        if (showAction) ...[
          const SizedBox(width: AppSpacing.sm),
          FilledButton.icon(
            onPressed: onAction,
            icon: Icon(actionIcon ?? Icons.add_task, size: 18),
            label: Text(actionLabel!),
          ),
        ],
      ],
    );
  }
}

/// Compact task preview tile: title, status and priority badges, optional due
/// label and a direction-aware chevron. Every string, tone and flag is
/// supplied by the caller.
class DashboardTaskTile extends StatelessWidget {
  const DashboardTaskTile({
    super.key,
    required this.title,
    required this.statusLabel,
    required this.statusTone,
    required this.priorityLabel,
    required this.priorityTone,
    required this.dueLabel,
    required this.overdue,
    required this.onTap,
  });

  final String title;
  final String statusLabel;
  final AppTaskStatusTone statusTone;
  final String priorityLabel;
  final AppTaskPriorityTone priorityTone;
  final String? dueLabel;
  final bool overdue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                AppStatusBadge(label: statusLabel, tone: statusTone),
                AppPriorityBadge(label: priorityLabel, tone: priorityTone),
              ],
            ),
            if (dueLabel != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    overdue ? Icons.warning_amber_rounded : Icons.event_outlined,
                    size: 15,
                    color: overdue ? AppTheme.error : AppTheme.secondaryText,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      dueLabel!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: overdue
                            ? AppTheme.error
                            : AppTheme.secondaryText,
                        fontWeight: overdue
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      trailing: Icon(
        Directionality.of(context) == TextDirection.rtl
            ? Icons.chevron_left
            : Icons.chevron_right,
      ),
      onTap: onTap,
    );
  }
}
