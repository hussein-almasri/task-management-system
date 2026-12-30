import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/english_source_lookup.dart';
import '../../../l10n/localized_values.dart';
import '../../tasks/models/task.dart';
import '../models/reports_report.dart';
import 'reports_shared_widgets.dart';

/// Employee detail level of the reports drill-down: every value the report
/// already exposes for one [EmployeeStatistics] entry — identity, assigned
/// and responsible counts, overdue assignments, the completion ratio, and
/// the full status distribution. The completion ratio is completed/assigned
/// with a zero guard, the same completed/total logic the report exposes as
/// `completion_rate` for departments. No existing employee report value is
/// removed, and no new statistic is invented.
class ReportsEmployeeDetailsScreen extends StatelessWidget {
  const ReportsEmployeeDetailsScreen({super.key, required this.employee});

  final EmployeeStatistics employee;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final assigned = employee.assignedTaskCount;
    final completed = employee.statusCounts[TaskStatus.completed] ?? 0;
    final completionRatio = assigned == 0 ? 0.0 : completed / assigned;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.fromEnglishSource('Employee details'))),
      body: SafeArea(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AppUserAvatar(name: employee.employeeName, radius: 26),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        employee.employeeName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ReportSectionCard(
                  title: l10n.overview,
                  child: ReportKpiGrid(
                    items: [
                      ReportKpiItem(
                        label: l10n.assignedTasks,
                        value: assigned,
                        icon: Icons.assignment_outlined,
                      ),
                      ReportKpiItem(
                        label: l10n.responsible,
                        value: employee.responsibleTaskCount,
                        icon: Icons.how_to_reg_outlined,
                      ),
                      ReportKpiItem(
                        label: l10n.overdue,
                        value: employee.overdueAssignedTasks,
                        icon: Icons.warning_amber,
                        color: employee.overdueAssignedTasks > 0
                            ? AppTheme.error
                            : AppTheme.mutedText,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ReportSectionCard(
                  title: l10n.completion,
                  child: Row(
                    children: [
                      ReportDonut(
                        value: completionRatio,
                        color: AppTheme.statusCompleted,
                        size: 120,
                        child: Text(
                          '${(completionRatio * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.assignedTasksMetric(assigned),
                              style: const TextStyle(
                                color: AppTheme.navy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.responsibleTasksMetric(
                                employee.responsibleTaskCount,
                              ),
                              style: const TextStyle(
                                color: AppTheme.navy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.statusMetric(completed, l10n.completed),
                              style: const TextStyle(
                                color: AppTheme.statusCompleted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.overdueAssignedTasksMetric(
                                employee.overdueAssignedTasks,
                              ),
                              style: TextStyle(
                                color: employee.overdueAssignedTasks > 0
                                    ? AppTheme.error
                                    : AppTheme.mutedText,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ReportSectionCard(
                  title: l10n.reportStatusDistribution,
                  child: ReportDistributionList(
                    rows: [
                      for (final status in TaskStatus.values)
                        ReportDistributionRow(
                          label: l10n.taskStatus(status),
                          count: employee.statusCounts[status] ?? 0,
                          color: reportStatusColor(status),
                        ),
                    ],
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
