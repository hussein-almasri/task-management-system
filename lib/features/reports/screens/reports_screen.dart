import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';
import 'package:task_system_management_frontend/l10n/localized_error.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../auth/models/auth_user.dart';
import '../../departments/data/department_repository.dart';
import '../../departments/models/department.dart';
import '../../tasks/models/task.dart';
import '../../users/data/user_management_repository.dart';
import '../../users/models/managed_user.dart';
import '../data/reports_repository.dart';
import '../models/reports_filters.dart';
import '../models/reports_report.dart';
import '../state/reports_controller.dart';
import 'reports_department_details_screen.dart';
import 'reports_department_list_screen.dart';
import 'reports_employee_list_screen.dart';
import 'reports_shared_widgets.dart';
import 'reports_transitions_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.userManagementRepository,
    required this.onLogout,
    this.departmentRepository,
  });

  final AuthUser user;
  final ReportsRepository repository;
  final DepartmentRepository? departmentRepository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final ReportsController _controller;
  late ReportsFilters _draftFilters;
  List<Department> _departments = const [];
  List<ManagedUser> _users = const [];
  bool _isLoadingFilterOptions = false;
  String? _filterOptionsError;
  bool _logoutForExpiredSessionStarted = false;

  bool get _isAdmin => widget.user.role == AppRole.admin;
  bool get _canFilterEmployees =>
      widget.user.role == AppRole.admin ||
      widget.user.role == AppRole.departmentManager;

  @override
  void initState() {
    super.initState();
    _draftFilters = ReportsFilters.forUser(widget.user);
    _controller = ReportsController(
      widget.repository,
      initialFilters: _draftFilters,
    )..addListener(_handleControllerState);
    unawaited(_controller.load());
    if (_canFilterEmployees) {
      unawaited(_loadFilterOptions());
    }
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleControllerState)
      ..dispose();
    super.dispose();
  }

  void _handleControllerState() {
    if (_controller.state.sessionExpired && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  Future<void> _loadFilterOptions() async {
    setState(() {
      _isLoadingFilterOptions = true;
      _filterOptionsError = null;
    });

    try {
      final departments = _isAdmin
          ? await widget.departmentRepository!.getDepartments()
          : const <Department>[];
      final users = await widget.userManagementRepository.getUsers();
      if (!mounted) {
        return;
      }
      setState(() {
        _departments = departments;
        _users = users.where((user) => user.roleName == 'employee').toList();
        _isLoadingFilterOptions = false;
      });
    } on ApiException catch (exception) {
      _setFilterOptionsError(localizedError(context, exception.message, statusCode: exception.statusCode));
      if (exception.statusCode == 401) {
        _logoutForExpiredSessionStarted = true;
        unawaited(widget.onLogout());
      }
    } on AppException catch (exception) {
      _setFilterOptionsError(localizedError(context, exception.message));
    } on FormatException {
      _setFilterOptionsError(AppLocalizations.of(context).unknownError);
    }
  }

  void _setFilterOptionsError(String message) {
    if (!mounted) {
      return;
    }
    setState(() {
      _filterOptionsError = message;
      _isLoadingFilterOptions = false;
    });
  }

  void _updateDraft(ReportsFilters filters) {
    setState(() => _draftFilters = filters);
  }

  Future<void> _chooseDate({required bool isFrom}) async {
    final current = isFrom ? _draftFilters.from : _draftFilters.to;
    final other = isFrom ? _draftFilters.to : _draftFilters.from;
    final selected = await showDatePicker(
      context: context,
      initialDate: current ?? other ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected == null || !mounted) {
      return;
    }
    final date = DateTime(selected.year, selected.month, selected.day);
    _updateDraft(
      isFrom
          ? _draftFilters.copyWith(from: date)
          : _draftFilters.copyWith(to: date),
    );
  }

  Future<void> _applyFilters() async {
    await _controller.applyFilters(_draftFilters);
  }

  Future<void> _resetFilters() async {
    setState(() => _draftFilters = ReportsFilters.forUser(widget.user));
    await _controller.resetFilters();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final state = _controller.state;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              AppLocalizations.of(context)
                  .fromEnglishSource('Reports & Analytics'),
            ),
            actions: [
              IconButton(
                tooltip: AppLocalizations.of(context)
                    .fromEnglishSource('Sign out'),
                onPressed: widget.onLogout,
                icon: const Icon(Icons.logout),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(child: _buildBody(state)),
        );
      },
    );
  }

  Widget _buildBody(ReportsState state) {
    if (state.status == ReportsStatus.loading && state.report == null) {
      return Center(child: CircularProgressIndicator());
    }
    if (state.status == ReportsStatus.error || state.report == null) {
      return RefreshIndicator(
        onRefresh: _controller.load,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 100),
            _ErrorNotice(
              message: localizedError(context, state.errorMessage ?? AppLocalizations.of(context).unknownError),
              onRetry: _controller.load,
            ),
          ],
        ),
      );
    }

    final report = state.report!;
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: _controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    AppLocalizations.of(context)
                        .fromEnglishSource('Task reports'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppLocalizations.of(context).snapshotMetricDescription,
                    style: TextStyle(color: AppTheme.mutedText, height: 1.4),
                  ),
                  if (state.isRefreshing) ...[
                    const SizedBox(height: 14),
                    const LinearProgressIndicator(),
                  ],
                  if (state.errorMessage != null) ...[
                    const SizedBox(height: 14),
                    _ErrorNotice(
                      message: state.errorMessage!,
                      onRetry: _controller.load,
                    ),
                  ],
                  const SizedBox(height: 20),
                  _buildFilters(state),
                  const SizedBox(height: 20),
                  ReportSectionCard(
                    title: l10n.completion,
                    child: _completionSection(report.overview),
                  ),
                  const SizedBox(height: 16),
                  ReportSectionCard(
                    title: l10n.fromEnglishSource('Overview'),
                    child: ReportKpiGrid(
                      items: _overviewItems(report.overview),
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
                            count: _statusCount(
                              report.statusDistribution,
                              status,
                            ),
                            color: reportStatusColor(status),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ReportSectionCard(
                    title: l10n.reportPriorityDistribution,
                    child: ReportDistributionList(
                      rows: [
                        for (final priority in TaskPriority.values)
                          ReportDistributionRow(
                            label: l10n.taskPriority(priority),
                            count: _priorityCount(
                              report.priorityDistribution,
                              priority,
                            ),
                            color: reportPriorityColor(priority),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ReportSectionCard(
                    title: l10n.completionTransitions,
                    subtitle: l10n.completionTransitionsDescription,
                    child: _TransitionNavRow(
                      onTap: _openTransitionsScreen,
                      trendCount: report.completionTrend.length,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _drillDownRows(report),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters(ReportsState state) {
    return ReportSectionCard(
      title: AppLocalizations.of(context).fromEnglishSource('Filters'),
      trailing: TextButton.icon(
        onPressed: state.isRefreshing ? null : _resetFilters,
        icon: const Icon(Icons.restart_alt),
        label: Text(AppLocalizations.of(context).fromEnglishSource('Clear')),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_isLoadingFilterOptions) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
          ],
          if (_filterOptionsError != null) ...[
            _ErrorNotice(
              message: _filterOptionsError!,
              onRetry: _loadFilterOptions,
            ),
            const SizedBox(height: 12),
          ],
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth > 620
                  ? (constraints.maxWidth - 12) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  SizedBox(
                    width: width,
                    child: _DateFilterButton(
                      label: AppLocalizations.of(context)
                          .fromEnglishSource('From date'),
                      date: _draftFilters.from,
                      onPressed: () => _chooseDate(isFrom: true),
                      onClear: _draftFilters.from == null
                          ? null
                          : () => _updateDraft(
                              _draftFilters.copyWith(clearFrom: true),
                            ),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _DateFilterButton(
                      label: AppLocalizations.of(context)
                          .fromEnglishSource('To date'),
                      date: _draftFilters.to,
                      onPressed: () => _chooseDate(isFrom: false),
                      onClear: _draftFilters.to == null
                          ? null
                          : () => _updateDraft(
                              _draftFilters.copyWith(clearTo: true),
                            ),
                    ),
                  ),
                  if (_isAdmin)
                    SizedBox(
                      key: const ValueKey('reports-department-filter'),
                      width: width,
                      child: DropdownButtonFormField<int?>(
                        key: ValueKey(
                          'department-${_draftFilters.departmentId}',
                        ),
                        initialValue: _draftFilters.departmentId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Department'),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(
                              AppLocalizations.of(context)
                                  .fromEnglishSource('All departments'),
                            ),
                          ),
                          for (final department in _departments)
                            DropdownMenuItem<int?>(
                              value: department.id,
                              child: Text(
                                department.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (id) => _updateDraft(
                          _draftFilters.copyWith(
                            departmentId: id,
                            clearDepartment: id == null,
                            clearEmployee: true,
                          ),
                        ),
                      ),
                    )
                  else if (widget.user.role == AppRole.departmentManager)
                    SizedBox(
                      width: width,
                      child: InputDecorator(
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Department'),
                        ),
                        child: Text(
                          widget.user.department?.name ?? AppLocalizations.of(context).notAssigned,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  if (_canFilterEmployees)
                    SizedBox(
                      key: const ValueKey('reports-employee-filter'),
                      width: width,
                      child: DropdownButtonFormField<int?>(
                        key: ValueKey('employee-${_draftFilters.employeeId}'),
                        initialValue: _draftFilters.employeeId,
                        isExpanded: true,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)
                              .fromEnglishSource('Employee'),
                        ),
                        items: [
                          DropdownMenuItem(
                            value: null,
                            child: Text(
                              AppLocalizations.of(context)
                                  .fromEnglishSource('All employees'),
                            ),
                          ),
                          for (final employee in _availableEmployees)
                            DropdownMenuItem<int?>(
                              value: employee.id,
                              child: Text(
                                employee.displayName,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: (id) => _updateDraft(
                          _draftFilters.copyWith(
                            employeeId: id,
                            clearEmployee: id == null,
                          ),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: width,
                    child: DropdownButtonFormField<TaskStatus?>(
                      key: ValueKey(
                        'status-${_draftFilters.status?.apiValue ?? 'all'}',
                      ),
                      initialValue: _draftFilters.status,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .fromEnglishSource('Status'),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(
                            AppLocalizations.of(context)
                                .fromEnglishSource('All statuses'),
                          ),
                        ),
                        for (final status in TaskStatus.values)
                          DropdownMenuItem<TaskStatus?>(
                            value: status,
                            child: Text(AppLocalizations.of(context).taskStatus(status)),
                          ),
                      ],
                      onChanged: (status) => _updateDraft(
                        _draftFilters.copyWith(
                          status: status,
                          clearStatus: status == null,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: DropdownButtonFormField<TaskPriority?>(
                      key: ValueKey(
                        'priority-${_draftFilters.priority?.apiValue ?? 'all'}',
                      ),
                      initialValue: _draftFilters.priority,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .fromEnglishSource('Priority'),
                      ),
                      items: [
                        DropdownMenuItem(
                          value: null,
                          child: Text(
                            AppLocalizations.of(context)
                                .fromEnglishSource('All priorities'),
                          ),
                        ),
                        for (final priority in TaskPriority.values)
                          DropdownMenuItem<TaskPriority?>(
                            value: priority,
                            child: Text(AppLocalizations.of(context).taskPriority(priority)),
                          ),
                      ],
                      onChanged: (priority) => _updateDraft(
                        _draftFilters.copyWith(
                          priority: priority,
                          clearPriority: priority == null,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: DropdownButtonFormField<ReportInterval>(
                      key: ValueKey(
                        'interval-${_draftFilters.interval.apiValue}',
                      ),
                      initialValue: _draftFilters.interval,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)
                            .fromEnglishSource('Trend interval'),
                      ),
                      items: [
                        for (final interval in ReportInterval.values)
                          DropdownMenuItem<ReportInterval>(
                            value: interval,
                            child: Text(AppLocalizations.of(context).reportInterval(interval)),
                          ),
                      ],
                      onChanged: (interval) {
                        if (interval != null) {
                          _updateDraft(
                            _draftFilters.copyWith(interval: interval),
                          );
                        }
                      },
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: state.isRefreshing ? null : _applyFilters,
            icon: const Icon(Icons.filter_alt_outlined),
            label: Text(
              AppLocalizations.of(context).fromEnglishSource('Apply filters'),
            ),
          ),
        ],
      ),
    );
  }

  List<ManagedUser> get _availableEmployees {
    final departmentId = _isAdmin
        ? _draftFilters.departmentId
        : widget.user.department?.id;
    return _users
        .where(
          (employee) =>
              departmentId == null || employee.departmentId == departmentId,
        )
        .toList(growable: false);
  }

  /// Completion section of the overview: the donut ratio is derived from the
  /// existing overview counts (completed/total with a zero guard) using the
  /// same completed/total logic the report exposes as `completion_rate`.
  Widget _completionSection(ReportsOverview overview) {
    final l10n = AppLocalizations.of(context);
    final ratio = overview.totalTasks == 0
        ? 0.0
        : overview.completedTasks / overview.totalTasks;
    return Row(
      children: [
        ReportDonut(
          value: ratio,
          color: AppTheme.statusCompleted,
          size: 124,
          child: Text(
            '${(ratio * 100).toStringAsFixed(0)}%',
            style: const TextStyle(
              color: AppTheme.navy,
              fontSize: 22,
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
                l10n.totalTasksMetric(overview.totalTasks),
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.statusMetric(overview.completedTasks, l10n.completed),
                style: const TextStyle(
                  color: AppTheme.statusCompleted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.overdueTasksMetric(overview.overdueTasks),
                style: TextStyle(
                  color: overview.overdueTasks > 0
                      ? AppTheme.error
                      : AppTheme.mutedText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// The overview KPI tiles with semantic colors (green completed, orange
  /// pending/waiting, blue in-progress, red overdue).
  List<ReportKpiItem> _overviewItems(ReportsOverview overview) {
    final l10n = AppLocalizations.of(context);
    return [
      ReportKpiItem(
        label: l10n.totalTasks,
        value: overview.totalTasks,
        icon: Icons.assignment_outlined,
      ),
      ReportKpiItem(
        label: l10n.completed,
        value: overview.completedTasks,
        icon: Icons.task_alt,
        color: AppTheme.statusCompleted,
      ),
      ReportKpiItem(
        label: l10n.pending,
        value: overview.pendingTasks,
        icon: Icons.schedule,
        color: AppTheme.warning,
      ),
      ReportKpiItem(
        label: l10n.inProgress,
        value: overview.inProgressTasks,
        icon: Icons.autorenew,
        color: AppTheme.statusInProgress,
      ),
      ReportKpiItem(
        label: l10n.onHold,
        value: overview.onHoldTasks,
        icon: Icons.pause_circle_outline,
        color: AppTheme.statusOnHold,
      ),
      ReportKpiItem(
        label: l10n.cancelled,
        value: overview.cancelledTasks,
        icon: Icons.cancel_outlined,
        color: AppTheme.statusCancelled,
      ),
      ReportKpiItem(
        label: l10n.overdue,
        value: overview.overdueTasks,
        icon: Icons.warning_amber,
        color: AppTheme.error,
      ),
    ];
  }

  /// Navigation entries to the department and employee drill-down levels.
  /// The department row is shown only when the report actually contains
  /// department statistics (the existing visibility rule); the employee row
  /// is always shown because the report has always displayed employee
  /// statistics for every role.
  Widget _drillDownRows(ReportsReport report) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (report.departmentStatistics != null) ...[
          ReportNavRow(
            icon: Icons.apartment,
            title: l10n.departmentStatistics,
            subtitle: l10n.fromEnglishSource(
              'Department totals and completion',
            ),
            onTap: _openDepartmentReports,
          ),
          const SizedBox(height: 12),
        ],
        ReportNavRow(
          icon: Icons.groups_outlined,
          title: l10n.employeeStatistics,
          subtitle: l10n.currentAssignmentsOnly,
          onTap: _openEmployeeReports,
        ),
      ],
    );
  }

  /// Departments the current user is allowed to browse. The report data is
  /// already scoped by the backend; for a department manager this additionally
  /// restricts the presentation to the authorized department so no other
  /// department can ever be shown.
  List<DepartmentStatistics> get _visibleDepartments {
    final departments =
        _controller.state.report?.departmentStatistics ??
        const <DepartmentStatistics>[];
    if (widget.user.role != AppRole.departmentManager) {
      return departments;
    }
    final authorizedDepartmentId = widget.user.department?.id;
    return departments
        .where(
          (department) => department.departmentId == authorizedDepartmentId,
        )
        .toList(growable: false);
  }

  /// Employee count per department derived from the already-loaded user list
  /// (the same source the existing employee filter uses). Empty while the
  /// user list is unavailable, in which case no count is displayed.
  Map<int, int> get _employeeCounts {
    if (_users.isEmpty) {
      return const {};
    }
    final counts = <int, int>{};
    for (final user in _users) {
      final departmentId = user.departmentId;
      if (departmentId != null) {
        counts[departmentId] = (counts[departmentId] ?? 0) + 1;
      }
    }
    return counts;
  }

  /// Employees of one department from the already-loaded user list.
  List<ManagedUser> _membersOf(int departmentId) => _users
      .where((user) => user.departmentId == departmentId)
      .toList(growable: false);

  void _openDepartmentReports() {
    final report = _controller.state.report;
    if (report?.departmentStatistics == null) {
      return;
    }
    final counts = _employeeCounts;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportsDepartmentListScreen(
          departments: _visibleDepartments,
          employeeCounts: counts.isEmpty ? null : counts,
          onOpenDepartment: _openDepartmentDetails,
        ),
      ),
    );
  }

  void _openTransitionsScreen() {
    final report = _controller.state.report;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (builderContext) => ReportsTransitionsScreen(
          completionTrend: report?.completionTrend ?? const [],
          user: widget.user,
          repository: widget.repository,
        ),
      ),
    );
  }

  void _openDepartmentDetails(DepartmentStatistics department) {
    final report = _controller.state.report;
    if (report == null) {
      return;
    }
    final counts = _employeeCounts;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ReportsDepartmentDetailsScreen(
          department: department,
          employeeCount: counts[department.departmentId],
          memberEmployees: _membersOf(department.departmentId),
          employeeStatistics: report.employeeStatistics,
        ),
      ),
    );
  }

  void _openEmployeeReports() {
    final report = _controller.state.report;
    if (report == null) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ReportsEmployeeListScreen(employees: report.employeeStatistics),
      ),
    );
  }
}

class _CompletionTrend extends StatelessWidget {
  const _CompletionTrend({required this.points});

  final List<CompletionTrendPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return Text(
        AppLocalizations.of(context).noCompletionTransitions,
        style: TextStyle(color: AppTheme.mutedText),
      );
    }
    final maxCount = points.fold<int>(
      0,
      (maximum, point) =>
          point.completionCount > maximum ? point.completionCount : maximum,
    );
    return Column(
      children: [
        for (final point in points) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  point.period,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                formatReportNumber(context, point.completionCount),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 7),
          LinearProgressIndicator(
            value: maxCount == 0 ? 0 : point.completionCount / maxCount,
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: AppTheme.border,
          ),
          const SizedBox(height: 14),
        ],
      ],
    );
  }
}

class _DateFilterButton extends StatelessWidget {
  const _DateFilterButton({
    required this.label,
    required this.date,
    required this.onPressed,
    this.onClear,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onPressed;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateText = date == null
        ? AppLocalizations.of(context).anyDate
        : intl.DateFormat.yMMMd(locale).format(date!.toLocal());
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onPressed,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  dateText,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.navy),
                ),
              ),
            ),
          ),
          if (onClear != null)
            IconButton(
              tooltip: AppLocalizations.of(context).clearDate(label),
              visualDensity: VisualDensity.compact,
              onPressed: onClear,
              icon: const Icon(Icons.close, size: 18),
            ),
          IconButton(
            tooltip: 'Choose $label',
            visualDensity: VisualDensity.compact,
            onPressed: onPressed,
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
          ),
        ],
      ),
    );
  }
}

class _ErrorNotice extends StatelessWidget {
  const _ErrorNotice({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.errorBackground,
        borderRadius: BorderRadius.circular(AppRadius.control),
        border: Border.all(color: AppTheme.errorBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: const TextStyle(color: AppTheme.navy)),
          ),
          TextButton(
            onPressed: onRetry,
            child: Text(
              AppLocalizations.of(context).fromEnglishSource('Retry'),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact navigation row for the Task Status Transitions section in the
/// reports overview. Tapping opens the dedicated transitions screen.
class _TransitionNavRow extends StatelessWidget {
  const _TransitionNavRow({
    required this.onTap,
    required this.trendCount,
  });

  final VoidCallback onTap;
  final int trendCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                child: Icon(
                  Icons.trending_up,
                  color: AppTheme.navy,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.completionTransitions,
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      trendCount > 0
                          ? l10n.fromEnglishSource('Recorded completion transitions')
                          : l10n.noCompletionTransitions,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(
                isRtl ? Icons.chevron_left : Icons.chevron_right,
                color: AppTheme.mutedText,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

int _statusCount(List<StatusDistribution> distribution, TaskStatus status) {
  for (final item in distribution) {
    if (item.status == status) {
      return item.count;
    }
  }
  return 0;
}

int _priorityCount(
  List<PriorityDistribution> distribution,
  TaskPriority priority,
) {
  for (final item in distribution) {
    if (item.priority == priority) {
      return item.count;
    }
  }
  return 0;
}
