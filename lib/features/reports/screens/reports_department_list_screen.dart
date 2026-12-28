import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/english_source_lookup.dart';
import '../models/reports_report.dart';
import 'reports_shared_widgets.dart';

/// Screen 2 of the reports drill-down: a clean, scrollable list with one
/// summary row per department. Every value comes directly from the
/// already-fetched [DepartmentStatistics] (total tasks, completion rate);
/// the employee count is derived from the already-loaded user list and is
/// hidden when it is unavailable. Navigation to the details screen is
/// delegated to [onOpenDepartment] so the reports screen keeps control of
/// what data each level receives.
class ReportsDepartmentListScreen extends StatelessWidget {
  const ReportsDepartmentListScreen({
    super.key,
    required this.departments,
    required this.onOpenDepartment,
    this.employeeCounts,
  });

  final List<DepartmentStatistics> departments;
  final Map<int, int>? employeeCounts;
  final void Function(DepartmentStatistics department) onOpenDepartment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.fromEnglishSource('Department statistics')),
      ),
      body: SafeArea(
        child: departments.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Text(
                    l10n.noDepartmentStatistics,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppTheme.mutedText),
                  ),
                ),
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                itemCount: departments.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  final department = departments[index];
                  return _DepartmentReportRow(
                    department: department,
                    employeeCount: employeeCounts?[department.departmentId],
                    onTap: () => onOpenDepartment(department),
                  );
                },
              ),
      ),
    );
  }
}

class _DepartmentReportRow extends StatelessWidget {
  const _DepartmentReportRow({
    required this.department,
    required this.onTap,
    this.employeeCount,
  });

  final DepartmentStatistics department;
  final int? employeeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final completionRate = department.completionRate;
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
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            department.departmentName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.navy,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '${completionRate.toStringAsFixed(2)}%',
                          style: const TextStyle(
                            color: AppTheme.statusCompleted,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ReportProgressBar(value: completionRate / 100),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.totalTasksMetric(department.totalTasks),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.mutedText,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (employeeCount != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            l10n.fromEnglishSource('Employees: $employeeCount'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.mutedText,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
                color: AppTheme.mutedText,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
