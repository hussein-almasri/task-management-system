import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/english_source_lookup.dart';
import '../../../l10n/localized_values.dart';
import '../../tasks/models/task.dart';
import '../../users/models/managed_user.dart';
import '../models/reports_report.dart';
import 'reports_department_employees_screen.dart';
import 'reports_shared_widgets.dart';

/// Screen 3 of the reports drill-down: the selected department's existing
/// statistics ([DepartmentStatistics]) organized into a header, a KPI
/// summary, the completion rate, the status distribution, and a primary
/// action that opens the department's employee list. No new calculations
/// are introduced: the completion value is the existing `completionRate`.
/// The priority distribution is not shown here because the report only
/// provides it for the whole filtered scope (it stays on the overview).
class ReportsDepartmentDetailsScreen extends StatelessWidget {
  const ReportsDepartmentDetailsScreen({
    super.key,
    required this.department,
    this.employeeCount,
    this.memberEmployees = const [],
    this.employeeStatistics = const [],
  });

  final DepartmentStatistics department;
  final int? employeeCount;
  final List<ManagedUser> memberEmployees;
  final List<EmployeeStatistics> employeeStatistics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final completed = department.statusCounts[TaskStatus.completed] ?? 0;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.departmentDetails)),
      body: SafeArea(
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        department.departmentName,
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      if (employeeCount != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          l10n.fromEnglishSource('Employees: $employeeCount'),
                          style: const TextStyle(color: AppTheme.mutedText),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ReportSectionCard(
                  title: l10n.overview,
                  child: ReportKpiGrid(
                    items: [
                      ReportKpiItem(
                        label: l10n.totalTasks,
                        value: department.totalTasks,
                        icon: Icons.assignment_outlined,
                      ),
                      for (final status in TaskStatus.values)
                        ReportKpiItem(
                          label: l10n.taskStatus(status),
                          value: department.statusCounts[status] ?? 0,
                          icon: _statusIcon(status),
                          color: reportStatusColor(status),
                        ),
                      ReportKpiItem(
                        label: l10n.overdue,
                        value: department.overdueTasks,
                        icon: Icons.warning_amber,
                        color: AppTheme.error,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ReportSectionCard(
                  title: l10n.completionRateLabel,
                  child: Row(
                    children: [
                      ReportDonut(
                        value: department.completionRate / 100,
                        color: AppTheme.statusCompleted,
                        size: 120,
                        child: Text(
                          '${department.completionRate.toStringAsFixed(2)}%',
                          style: const TextStyle(
                            color: AppTheme.navy,
                            fontSize: 18,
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
                              l10n.completionRate(
                                department.completionRate.toStringAsFixed(2),
                              ),
                              style: const TextStyle(
                                color: AppTheme.navy,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              l10n.totalTasksMetric(department.totalTasks),
                              style: const TextStyle(color: AppTheme.mutedText),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.statusMetric(completed, l10n.completed),
                              style: const TextStyle(
                                color: AppTheme.statusCompleted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.overdueTasksMetric(department.overdueTasks),
                              style: TextStyle(
                                color: department.overdueTasks > 0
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
                          count: department.statusCounts[status] ?? 0,
                          color: reportStatusColor(status),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ReportsDepartmentEmployeesScreen(
                          departmentName: department.departmentName,
                          members: memberEmployees,
                          statistics: employeeStatistics,
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.groups_outlined),
                  label: Text(
                    l10n.fromEnglishSource('View department employees'),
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

IconData _statusIcon(TaskStatus status) => switch (status) {
  TaskStatus.pending => Icons.schedule,
  TaskStatus.inProgress => Icons.autorenew,
  TaskStatus.onHold => Icons.pause_circle_outline,
  TaskStatus.completed => Icons.task_alt,
  TaskStatus.cancelled => Icons.cancel_outlined,
};
