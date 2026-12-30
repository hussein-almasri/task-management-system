import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../core/widgets/app_filter_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_values.dart';
import '../../../l10n/localized_error.dart';
import '../../auth/models/auth_user.dart';
import '../../users/data/user_management_repository.dart';
import '../../users/models/managed_user.dart';
import '../data/task_management_repository.dart';
import '../models/task.dart';
import 'task_details_screen.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.userManagementRepository,
    required this.onLogout,
  });

  final AuthUser user;
  final TaskManagementRepository repository;
  final UserManagementRepository userManagementRepository;
  final Future<void> Function() onLogout;

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final _searchController = TextEditingController();
  List<ManagedTask> _tasks = const [];
  TaskPage? _taskPage;
  TaskStatus? _status;
  TaskPriority? _priority;
  List<ManagedUser> _employees = const [];
  int? _assignedTo;
  bool? _overdue;
  String? _sortBy;
  String? _sortDirection;
  bool _isLoading = true;
  String? _errorMessage;
  bool _logoutForExpiredSessionStarted = false;

  @override
  void initState() {
    super.initState();
    // The assignee filter is only offered to roles allowed to call
    // GET /api/users (admin and department manager). Employees would
    // only receive a 403, so the request is skipped for them.
    if (canManageTasks(widget.user)) {
      unawaited(_loadEmployees());
    }
    unawaited(_load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({int page = 1}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final pageResult = await widget.repository.getTasks(
        page: page,
        perPage: 15,
        search: _searchController.text.trim().isEmpty
            ? null
            : _searchController.text.trim(),
        status: _status,
        priority: _priority,
        assignedTo: _assignedTo,
        overdue: _overdue,
        sortBy: _sortBy,
        sortDirection: _sortDirection,
      );
      if (mounted) {
        setState(() {
          _taskPage = pageResult;
          _tasks = pageResult.tasks;
          _isLoading = false;
        });
      }
    } on ApiException catch (exception) {
      _handleSessionExpiry(exception);
      if (mounted) {
        setState(() {
          _errorMessage = localizedError(
            context,
            exception.message,
            statusCode: exception.statusCode,
          );
          _isLoading = false;
        });
      }
    } on AppException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = localizedError(context, exception.message);
          _isLoading = false;
        });
      }
    } on FormatException catch (exception) {
      if (mounted) {
        setState(() {
          _errorMessage = localizedError(context, exception.message);
          _isLoading = false;
        });
      }
    }
  }

  void _handleSessionExpiry(ApiException exception) {
    if (exception.statusCode == 401 && !_logoutForExpiredSessionStarted) {
      _logoutForExpiredSessionStarted = true;
      unawaited(widget.onLogout());
    }
  }

  Future<void> _loadEmployees() async {
    try {
      final employees = await widget.userManagementRepository.getUsers();
      if (mounted) {
        setState(() {
          _employees = employees
              .where((user) => user.roleName == AppRole.employee.apiName)
              .toList();
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _employees = const [];
        });
      }
    }
  }

  Future<void> _loadNextPage() async {
    if (_taskPage == null || !_taskPage!.hasNextPage || _isLoading) return;
    await _load(page: _taskPage!.currentPage + 1);
  }

  Future<void> _loadPreviousPage() async {
    if (_taskPage == null || !_taskPage!.hasPreviousPage || _isLoading) return;
    await _load(page: _taskPage!.currentPage - 1);
  }

  /// Number of non-default filter values currently applied. Search text is
  /// not counted because it has its own visible field and clear action.
  int get _activeFilterCount {
    var count = 0;
    if (_status != null) count++;
    if (_priority != null) count++;
    if (_assignedTo != null) count++;
    if (_overdue != null) count++;
    if (_sortBy != null) count++;
    if (_sortDirection != null) count++;
    return count;
  }

  /// Opens the organized filter bottom sheet.
  ///
  /// The sheet only edits local draft values that mirror the previous inline
  /// dropdowns (including the rule that changing a criteria filter resets
  /// sorting). Nothing is requested until Apply commits the draft through the
  /// existing [_load] mechanism; Reset restores the exact default filter
  /// state inside the sheet.
  Future<void> _openFilterSheet() async {
    final l10n = AppLocalizations.of(context);
    final applied = (_status, _priority, _assignedTo, _overdue, _sortBy, _sortDirection);
    var status = _status;
    var priority = _priority;
    var assignedTo = _assignedTo;
    var overdue = _overdue;
    var sortBy = _sortBy;
    var sortDirection = _sortDirection;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return AppFilterSheet(
              title: l10n.filters,
              sections: [
                AppFilterSection(
                  title: l10n.filterSectionStatusPriority,
                  children: [
                    DropdownButtonFormField<TaskStatus?>(
                      initialValue: status,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.statusLabel),
                      items: [
                        DropdownMenuItem<TaskStatus?>(
                          value: null,
                          child: Text(l10n.allStatuses),
                        ),
                        ...TaskStatus.values.map(
                          (value) => DropdownMenuItem<TaskStatus?>(
                            value: value,
                            child: Text(l10n.taskStatus(value)),
                          ),
                        ),
                      ],
                      onChanged: (value) => setSheetState(() {
                        status = value;
                        sortBy = null;
                        sortDirection = null;
                      }),
                    ),
                    DropdownButtonFormField<TaskPriority?>(
                      initialValue: priority,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.priorityLabel),
                      items: [
                        DropdownMenuItem<TaskPriority?>(
                          value: null,
                          child: Text(l10n.allPriorities),
                        ),
                        ...TaskPriority.values.map(
                          (value) => DropdownMenuItem<TaskPriority?>(
                            value: value,
                            child: Text(l10n.taskPriority(value)),
                          ),
                        ),
                      ],
                      onChanged: (value) => setSheetState(() {
                        priority = value;
                        sortBy = null;
                        sortDirection = null;
                      }),
                    ),
                  ],
                ),
                AppFilterSection(
                  title: l10n.filterSectionAssignment,
                  children: [
                    DropdownButtonFormField<int?>(
                      initialValue: assignedTo,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.assignedToLabel),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(l10n.allEmployees),
                        ),
                        ..._employees.map(
                          (employee) => DropdownMenuItem<int?>(
                            value: employee.id,
                            child: Text(employee.displayName),
                          ),
                        ),
                      ],
                      onChanged: (value) => setSheetState(() {
                        assignedTo = value;
                        sortBy = null;
                        sortDirection = null;
                      }),
                    ),
                    DropdownButtonFormField<bool?>(
                      initialValue: overdue,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.overdue),
                      items: [
                        DropdownMenuItem<bool?>(
                          value: null,
                          child: Text(l10n.allStatuses),
                        ),
                        DropdownMenuItem<bool?>(
                          value: true,
                          child: Text(l10n.overdue),
                        ),
                        DropdownMenuItem<bool?>(
                          value: false,
                          child: Text(l10n.notOverdueTasks),
                        ),
                      ],
                      onChanged: (value) => setSheetState(() {
                        overdue = value;
                        sortBy = null;
                        sortDirection = null;
                      }),
                    ),
                  ],
                ),
                AppFilterSection(
                  title: l10n.filterSectionSorting,
                  children: [
                    DropdownButtonFormField<String?>(
                      initialValue: sortBy,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.sortByLabel),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.noSorting),
                        ),
                        DropdownMenuItem<String?>(
                          value: 'created_at',
                          child: Text(l10n.sortCreatedAt),
                        ),
                        DropdownMenuItem<String?>(
                          value: 'due_date',
                          child: Text(l10n.sortDueDate),
                        ),
                        DropdownMenuItem<String?>(
                          value: 'priority',
                          child: Text(l10n.sortPriority),
                        ),
                        DropdownMenuItem<String?>(
                          value: 'status',
                          child: Text(l10n.sortStatus),
                        ),
                        DropdownMenuItem<String?>(
                          value: 'title',
                          child: Text(l10n.sortTitle),
                        ),
                      ],
                      onChanged: (value) => setSheetState(() {
                        sortBy = value;
                        sortDirection ??= 'asc';
                      }),
                    ),
                    DropdownButtonFormField<String?>(
                      initialValue: sortDirection,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.sortDirectionLabel),
                      items: [
                        DropdownMenuItem<String?>(
                          value: 'asc',
                          child: Text(l10n.ascending),
                        ),
                        DropdownMenuItem<String?>(
                          value: 'desc',
                          child: Text(l10n.descending),
                        ),
                      ],
                      onChanged: (value) => setSheetState(() {
                        sortDirection = value;
                      }),
                    ),
                  ],
                ),
              ],
              onReset: () => setSheetState(() {
                status = null;
                priority = null;
                assignedTo = null;
                overdue = null;
                sortBy = null;
                sortDirection = null;
              }),
              onApply: () {
                Navigator.of(sheetContext).pop();
                final draft = (status, priority, assignedTo, overdue, sortBy, sortDirection);
                if (draft == applied) return; // no change: avoid a duplicate request
                _applyFilters(
                  status: status,
                  priority: priority,
                  assignedTo: assignedTo,
                  overdue: overdue,
                  sortBy: sortBy,
                  sortDirection: sortDirection,
                );
              },
            );
          },
        );
      },
    );
  }

  /// Commits the draft filter values and reloads through the existing
  /// mechanism (same query parameters, same page reset, same handling).
  void _applyFilters({
    required TaskStatus? status,
    required TaskPriority? priority,
    required int? assignedTo,
    required bool? overdue,
    required String? sortBy,
    required String? sortDirection,
  }) {
    if (!mounted) return;
    setState(() {
      _status = status;
      _priority = priority;
      _assignedTo = assignedTo;
      _overdue = overdue;
      _sortBy = sortBy;
      _sortDirection = sortDirection;
    });
    unawaited(_load());
  }

  Future<void> _openTask(ManagedTask task) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskDetailsScreen(
          taskId: task.id,
          user: widget.user,
          repository: widget.repository,
          userManagementRepository: widget.userManagementRepository,
          onLogout: widget.onLogout,
        ),
      ),
    );
    await _load();
  }

  Future<void> _createTask() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => TaskFormScreen(
          user: widget.user,
          repository: widget.repository,
          userManagementRepository: widget.userManagementRepository,
          onLogout: widget.onLogout,
        ),
      ),
    );
    if (created == true) {
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTasks = filterTasks(
      _tasks,
      query: _searchController.text,
      status: _status,
      priority: _priority,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).tasks),
        actions: [
          if (canCreateTasks(widget.user))
            Tooltip(
              message: AppLocalizations.of(context).createTaskTooltip,
              child: FilledButton.icon(
                // White surface on the navy app bar keeps the action visible
                // while preserving the same callback and label.
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.surface,
                  foregroundColor: AppTheme.navy,
                ),
                onPressed: _createTask,
                icon: const Icon(Icons.add_task, size: 18),
                label: Text(AppLocalizations.of(context).createTask),
              ),
            ),
          IconButton(
            tooltip: AppLocalizations.of(context).refreshTasks,
            onPressed: _isLoading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                  child: Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context).searchTasks,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: AppLocalizations.of(context)
                                      .clearSearch,
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _status = null;
                                      _priority = null;
                                      _assignedTo = null;
                                      _overdue = null;
                                      _sortBy = null;
                                      _sortDirection = null;
                                    });
                                    unawaited(_load());
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                        onChanged: (_) => setState(() {
                          _status = null;
                          _priority = null;
                          _assignedTo = null;
                          _overdue = null;
                          _sortBy = null;
                          _sortDirection = null;
                          unawaited(_load());
                        }),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FilledButton.icon(
                          onPressed: _openFilterSheet,
                          icon: const Icon(Icons.tune, size: 18),
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(AppLocalizations.of(context).filters),
                              if (_activeFilterCount > 0) ...[
                                const SizedBox(width: AppSpacing.sm),
                                Badge(
                                  backgroundColor: AppTheme.surface,
                                  textColor: AppTheme.navy,
                                  label: Text('$_activeFilterCount'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      if (_status != null ||
                          _priority != null ||
                          _assignedTo != null ||
                          _overdue != null ||
                          _sortBy != null ||
                          _sortDirection != null ||
                          _searchController.text.trim().isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (_status case final status?)
                                InputChip(
                                  label: Text(
                                    AppLocalizations.of(context).statusFilter(
                                      AppLocalizations.of(context)
                                          .taskStatus(status),
                                    ),
                                  ),
                                  onDeleted: () {
                                    setState(() => _status = null);
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  },
                                ),
                              if (_priority case final priority?)
                                InputChip(
                                  label: Text(
                                    AppLocalizations.of(context).priorityFilter(
                                      AppLocalizations.of(context)
                                          .taskPriority(priority),
                                    ),
                                  ),
                                  onDeleted: () {
                                    setState(() => _priority = null);
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  },
                                ),
                              if (_assignedTo case final assignedTo?)
                                InputChip(
                                  label: Text(
                                    _employees.firstWhere(
                                      (e) => e.id == assignedTo,
                                      orElse: () => ManagedUser(
                                        id: assignedTo,
                                        name: AppLocalizations.of(context).unnamedUser,
                                        email: '',
                                        status: UserStatus.active,
                                        roleId: 3,
                                        roleName: 'employee',
                                        departmentId: null,
                                        departmentName: null,
                                      ),
                                    ).displayName,
                                  ),
                                  onDeleted: () {
                                    setState(() => _assignedTo = null);
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  },
                                ),
                              if (_overdue case final overdue?)
                                InputChip(
                                  label: Text(
                                    overdue
                                        ? AppLocalizations.of(context)
                                            .overdue
                                        : AppLocalizations.of(context)
                                            .notOverdueTasks,
                                  ),
                                  onDeleted: () {
                                    setState(() => _overdue = null);
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  },
                                ),
                              if (_searchController.text.trim().isNotEmpty)
                                InputChip(
                                  label: Text(
                                    '${AppLocalizations.of(context).search}: ${_searchController.text.trim()}',
                                  ),
                                  onDeleted: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                ),
                              TextButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _status = null;
                                    _priority = null;
                                    _assignedTo = null;
                                    _overdue = null;
                                    _sortBy = null;
                                    _sortDirection = null;
                                    unawaited(_load());
                                  });
                                },
                                child: Text(
                                  AppLocalizations.of(context).clearAll,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Expanded(child: _buildBody(filteredTasks)),
                if (_taskPage != null && _taskPage!.total > 0)
                  _PaginationControls(
                    currentPage: _taskPage!.currentPage,
                    lastPage: _taskPage!.lastPage,
                    total: _taskPage!.total,
                    perPage: _taskPage!.perPage,
                    onPreviousPage: _taskPage!.hasPreviousPage
                        ? _loadPreviousPage
                        : null,
                    onNextPage: _taskPage!.hasNextPage ? _loadNextPage : null,
                    isLoading: _isLoading,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<ManagedTask> tasks) {
    if (_isLoading && _tasks.isEmpty) {
      return AppLoadingState();
    }
    final errorMessage = _errorMessage;
    if (errorMessage != null && _tasks.isEmpty) {
      return AppRefreshableState(
        onRefresh: _load,
        child: AppErrorState(
          message: errorMessage,
          actionLabel: AppLocalizations.of(context).tryAgain,
          onRetry: () => unawaited(_load()),
        ),
      );
    }
    if (tasks.isEmpty) {
      final hasFilters =
          _searchController.text.trim().isNotEmpty ||
          _status != null ||
          _priority != null ||
          _assignedTo != null ||
          _overdue != null;
      return AppRefreshableState(
        onRefresh: _load,
        child: AppEmptyState(
          title: hasFilters
              ? AppLocalizations.of(context).searchTaskEmpty
              : AppLocalizations.of(context).noTasks,
          icon: Icons.task_outlined,
          actionLabel: hasFilters
              ? AppLocalizations.of(context).clearFilters
              : null,
          onAction: hasFilters
              ? () {
                  _searchController.clear();
                  setState(() {
                    _status = null;
                    _priority = null;
                    _assignedTo = null;
                    _overdue = null;
                    _sortBy = null;
                    _sortDirection = null;
                  });
                  unawaited(_load());
                }
              : null,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: tasks.length + (_errorMessage == null ? 0 : 1),
        itemBuilder: (context, index) {
          if (_errorMessage != null) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _InlineTaskError(
                  message: _errorMessage!,
                  onRetry: _load,
                ),
              );
            }
            index--;
          }
          final task = tasks[index];
          return _TaskCard(task: task, onTap: () => _openTask(task));
        },
      ),
    );
  }
}

class _InlineTaskError extends StatelessWidget {
  const _InlineTaskError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Card(
    color: AppTheme.errorBackground,
    child: ListTile(
      leading: const Icon(Icons.error_outline, color: AppTheme.error),
      title: Text(message, style: const TextStyle(color: AppTheme.errorText)),
      trailing: IconButton(
        tooltip: AppLocalizations.of(context).retry,
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
      ),
    ),
  );
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task, required this.onTap});

  final ManagedTask task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsible = task.responsibleAssignee?.user?.name;
    final dueDate = task.dueDate;
    final overdue = _isTaskOverdue(task);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                AppStatusBadge(
                  label: AppLocalizations.of(context).taskStatus(task.status),
                  tone: switch (task.status) {
                    TaskStatus.pending => AppTaskStatusTone.pending,
                    TaskStatus.inProgress => AppTaskStatusTone.inProgress,
                    TaskStatus.onHold => AppTaskStatusTone.onHold,
                    TaskStatus.completed => AppTaskStatusTone.completed,
                    TaskStatus.cancelled => AppTaskStatusTone.cancelled,
                  },
                ),
                AppPriorityBadge(
                  label: AppLocalizations.of(context).prioritySuffix(
                    AppLocalizations.of(context).taskPriority(task.priority),
                  ),
                  tone: switch (task.priority) {
                    TaskPriority.low => AppTaskPriorityTone.low,
                    TaskPriority.medium => AppTaskPriorityTone.medium,
                    TaskPriority.high => AppTaskPriorityTone.high,
                    TaskPriority.urgent => AppTaskPriorityTone.urgent,
                  },
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              task.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.navy,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${task.department?.name ?? AppLocalizations.of(context).noDepartment}'
              ' · ${task.creator?.name ?? AppLocalizations.of(context).creatorUnavailable}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.secondaryText,
                fontSize: 13,
              ),
            ),
            if (dueDate != null) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(
                    overdue
                        ? Icons.warning_amber_rounded
                        : Icons.event_outlined,
                    size: 15,
                    color: overdue ? AppTheme.error : AppTheme.secondaryText,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      overdue
                          ? '${AppLocalizations.of(context).overdue} · ${_formatDate(context, dueDate)}'
                          : AppLocalizations.of(context)
                                .dueOn(_formatDate(context, dueDate)),
                      style: TextStyle(
                        color: overdue
                            ? AppTheme.error
                            : AppTheme.secondaryText,
                        fontWeight: overdue ? FontWeight.w700 : FontWeight.w400,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (responsible != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '${AppLocalizations.of(context).responsible}: $responsible',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.secondaryText,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppTheme.mutedText,
        ),
      ),
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.currentPage,
    required this.lastPage,
    required this.total,
    required this.perPage,
    required this.onPreviousPage,
    required this.onNextPage,
    required this.isLoading,
  });

  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;
  final VoidCallback? onPreviousPage;
  final VoidCallback? onNextPage;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: isLoading || currentPage <= 1
                ? null
                : onPreviousPage,
            tooltip: l10n.previous,
          ),
          Text(
            '$currentPage / $lastPage',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            l10n.ofTotalTasks(total),
            style: const TextStyle(fontSize: 12, color: AppTheme.mutedText),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: isLoading || currentPage >= lastPage
                ? null
                : onNextPage,
            tooltip: l10n.next,
          ),
        ],
      ),
    );
  }
}

bool _isTaskOverdue(ManagedTask task) {
  final dueDate = task.dueDate;
  if (dueDate == null ||
      task.status == TaskStatus.completed ||
      task.status == TaskStatus.cancelled) {
    return false;
  }
  final due = dueDate.toLocal();
  final now = DateTime.now();
  return DateTime(
    due.year,
    due.month,
    due.day,
  ).isBefore(DateTime(now.year, now.month, now.day));
}

String _formatDate(BuildContext context, DateTime date) =>
    intl.DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag())
        .format(date.toLocal());
