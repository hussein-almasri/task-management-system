import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/english_source_lookup.dart';
import '../../users/models/managed_user.dart';
import '../models/reports_report.dart';
import 'reports_employee_details_screen.dart';
import 'reports_shared_widgets.dart';

/// Screen 4 of the reports drill-down: only the employees belonging to the
/// selected department, rendered efficiently with [ListView.builder].
/// Members come from the already-loaded user list (the same source the
/// existing employee filter uses) and are joined with the already-fetched
/// report statistics by employee id; nothing new is fetched. Employees
/// without report statistics keep their identity row but cannot open a
/// detail screen, and no company-wide employee list is ever shown here.
class ReportsDepartmentEmployeesScreen extends StatelessWidget {
  const ReportsDepartmentEmployeesScreen({
    super.key,
    required this.departmentName,
    required this.members,
    required this.statistics,
  });

  final String departmentName;
  final List<ManagedUser> members;
  final List<EmployeeStatistics> statistics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statisticsByEmployee = {
      for (final entry in statistics) entry.employeeId: entry,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.fromEnglishSource('Department employees')),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Text(
                departmentName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Expanded(
              child: members.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          l10n.employeeStatsEmpty,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.mutedText),
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                      itemCount: members.length,
                      itemBuilder: (context, index) {
                        final member = members[index];
                        final employeeStatistics =
                            statisticsByEmployee[member.id];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ReportEmployeeRow(
                            name: member.displayName,
                            statistics: employeeStatistics,
                            onTap: employeeStatistics == null
                                ? null
                                : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) =>
                                            ReportsEmployeeDetailsScreen(
                                              employee: employeeStatistics,
                                            ),
                                      ),
                                    );
                                  },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
