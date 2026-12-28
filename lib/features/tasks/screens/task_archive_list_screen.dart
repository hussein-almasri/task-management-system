import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_design_components.dart';
import '../../../core/widgets/app_filter_sheet.dart';
import '../../../l10n/app_localizations.dart';
import '../../../l10n/localized_error.dart';
import '../../auth/models/auth_user.dart';
import '../data/task_management_repository.dart';
import '../models/task.dart';
import 'task_archive_detail_screen.dart';

class TaskArchiveListScreen extends StatefulWidget {
  const TaskArchiveListScreen({
    super.key,
    required this.user,
    required this.repository,
    required this.onLogout,
  });

  final AuthUser user;
  final TaskManagementRepository repository;
  final Future<void> Function() onLogout;

  @override
  State<TaskArchiveListScreen> createState() => _TaskArchiveListScreenState();
}

class _TaskArchiveListScreenState extends State<TaskArchiveListScreen> {
  final _searchController = TextEditingController();
  List<Archive> _archives = const [];
  String? _statusFilter;
  String? _priorityFilter;
  int? _departmentFilter;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _canViewArchives =>
      widget.user.role == AppRole.admin ||
      widget.user.role == AppRole.departmentManager;

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final archives = await widget.repository.getArchives(
        search: _searchController.text.isNotEmpty
            ? _searchController.text
            : null,
        status: _statusFilter,
        priority: _priorityFilter,
        sourceDepartmentId: _departmentFilter,
      );
      if (mounted) {
        setState(() {
          _archives = archives;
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
    if (exception.statusCode == 401) {
      unawaited(widget.onLogout());
    }
  }

  List<Archive> _filterArchives(List<Archive> archives) {
    final query = _searchController.text.trim().toLowerCase();
    return archives.where((archive) {
      final matchesQuery = query.isEmpty ||
          archive.title.toLowerCase().contains(query);
      final matchesStatus = _statusFilter == null || archive.status == _statusFilter;
      final matchesPriority = _priorityFilter == null || archive.priority == _priorityFilter;
      final matchesDepartment =
          _departmentFilter == null || archive.sourceDepartmentId == _departmentFilter;
      return matchesQuery && matchesStatus && matchesPriority && matchesDepartment;
    }).toList(growable: false);
  }

  int get _activeFilterCount =>
      (_statusFilter != null ? 1 : 0) +
      (_priorityFilter != null ? 1 : 0) +
      (_departmentFilter != null ? 1 : 0);

  /// Opens the organized filter bottom sheet.
  ///
  /// The sheet only edits local draft values; archive filters stay
  /// client-side and are committed through the existing `setState` path on
  /// Apply, while Reset restores the exact default filter state inside the
  /// sheet. The department filter keeps its current role guard and options.
  Future<void> _openFilterSheet() async {
    final l10n = AppLocalizations.of(context);
    final applied = (_statusFilter, _priorityFilter, _departmentFilter);
    var statusFilter = _statusFilter;
    var priorityFilter = _priorityFilter;
    var departmentFilter = _departmentFilter;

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
                    DropdownButtonFormField<String?>(
                      initialValue: statusFilter,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.statusLabel),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.allStatuses),
                        ),
                        ...[
                          'pending',
                          'in_progress',
                          'on_hold',
                          'completed',
                          'cancelled',
                        ].map(
                          (status) => DropdownMenuItem<String?>(
                            value: status,
                            child: Text(status),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setSheetState(() => statusFilter = value),
                    ),
                    DropdownButtonFormField<String?>(
                      initialValue: priorityFilter,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.priorityLabel),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.allPriorities),
                        ),
                        ...['low', 'medium', 'high', 'urgent'].map(
                          (priority) => DropdownMenuItem<String?>(
                            value: priority,
                            child: Text(priority),
                          ),
                        ),
                      ],
                      onChanged: (value) =>
                          setSheetState(() => priorityFilter = value),
                    ),
                  ],
                ),
                AppFilterSection(
                  title: l10n.department,
                  children: [
                    DropdownButtonFormField<int?>(
                      initialValue: departmentFilter,
                      isExpanded: true,
                      decoration: InputDecoration(labelText: l10n.department),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text(l10n.allDepartments),
                        ),
                      ],
                      onChanged: (value) =>
                          setSheetState(() => departmentFilter = value),
                    ),
                  ],
                ),
              ],
              onReset: () => setSheetState(() {
                statusFilter = null;
                priorityFilter = null;
                departmentFilter = null;
              }),
              onApply: () {
                Navigator.of(sheetContext).pop();
                if ((statusFilter, priorityFilter, departmentFilter) == applied) {
                  return;
                }
                if (!mounted) return;
                setState(() {
                  _statusFilter = statusFilter;
                  _priorityFilter = priorityFilter;
                  _departmentFilter = departmentFilter;
                });
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filteredArchives = _filterArchives(_archives);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.archives),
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
                          labelText: l10n.search,
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: l10n.clearSearch,
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(Icons.close),
                                ),
                        ),
                        onChanged: (_) {
                          // Apply search on change
                        },
                      ),
                      const SizedBox(height: 10),
                      if (_canViewArchives)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FilledButton.icon(
                            onPressed: _openFilterSheet,
                            icon: const Icon(Icons.tune, size: 18),
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.filters),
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
                    ],
                  ),
                ),
                Expanded(
                  child: _buildBody(filteredArchives, l10n),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<Archive> archives, AppLocalizations l10n) {
    if (_isLoading && _archives.isEmpty) {
      return const AppLoadingState();
    }
    final errorMessage = _errorMessage;
    if (errorMessage != null && _archives.isEmpty) {
      return AppRefreshableState(
        onRefresh: _load,
        child: AppErrorState(
          message: errorMessage,
          actionLabel: l10n.tryAgain,
          onRetry: () => unawaited(_load()),
        ),
      );
    }
    if (archives.isEmpty) {
      return AppRefreshableState(
        onRefresh: _load,
        child: AppEmptyState(
          title: l10n.emptyArchives,
          icon: Icons.archive_outlined,
          actionLabel: null,
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        itemCount: archives.length,
        itemBuilder: (context, index) {
          final archive = archives[index];
          return _ArchiveListTile(
            archive: archive,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => TaskArchiveDetailScreen(
                  archiveId: archive.id,
                  user: widget.user,
                  repository: widget.repository,
                  onLogout: widget.onLogout,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ArchiveListTile extends StatelessWidget {
  const _ArchiveListTile({
    required this.archive,
    required this.onTap,
  });

  final Archive archive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final formattedDate = archive.archivedAt != null
        ? intl.DateFormat.yMMMd().format(archive.archivedAt!.toLocal())
        : '';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: const Icon(Icons.archive_outlined),
        title: Text(
          archive.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppTheme.navy,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          '${l10n.archiveArchived}: $formattedDate',
        ),
        trailing: Icon(
          Directionality.of(context) == TextDirection.rtl
              ? Icons.chevron_left
              : Icons.chevron_right,
          color: AppTheme.mutedText,
        ),
        onTap: onTap,
      ),
    );
  }
}