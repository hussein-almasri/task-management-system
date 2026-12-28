import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../models/reports_report.dart';
import 'reports_employee_details_screen.dart';
import 'reports_shared_widgets.dart';

/// Employee reports level reached from the overview: exactly the report's
/// existing [EmployeeStatistics] rows (the same data the overview used to
/// render inline), now browsable and tappable into the employee detail
/// screen. Nothing is fetched here — the list is a snapshot of the
/// already-fetched report.
class ReportsEmployeeListScreen extends StatelessWidget {
  const ReportsEmployeeListScreen({super.key, required this.employees});

  final List<EmployeeStatistics> employees;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.employeeStatistics)),
      body: SafeArea(
        child: employees.isEmpty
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
                itemCount: employees.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        l10n.currentAssignmentsOnly,
                        style: const TextStyle(
                          color: AppTheme.mutedText,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    );
                  }
                  final employee = employees[index - 1];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReportEmployeeRow(
                      name: employee.employeeName,
                      statistics: employee,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => ReportsEmployeeDetailsScreen(
                              employee: employee,
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
