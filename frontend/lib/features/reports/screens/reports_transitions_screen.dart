import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' as intl;
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/core/theme/app_theme.dart';
import 'package:task_system_management_frontend/features/reports/data/reports_repository.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_report.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';

class ReportsTransitionsScreen extends StatefulWidget {
  const ReportsTransitionsScreen({
    super.key,
    required this.completionTrend,
    required this.user,
    required this.repository,
  });

  final List<CompletionTrendPoint> completionTrend;
  final AuthUser user;
  final ReportsRepository repository;

  @override
  State<ReportsTransitionsScreen> createState() =>
      _ReportsTransitionsScreenState();
}

class _ReportsTransitionsScreenState extends State<ReportsTransitionsScreen> {
  List<String> _groupedDates = const [];
  Map<String, int> _datesToCount = {};
  bool _isLoading = false;
  String? _error;

  // Draft filter state
  String? _draftFrom;
  String? _draftTo;
  List<String> _filteredGroupedDates = const [];
  bool _hasActiveFilters = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _initData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final Map<String, int> counts = {};
      for (final point in widget.completionTrend) {
        final dateKey = point.period;
        if (dateKey.isNotEmpty) {
          counts.putIfAbsent(dateKey, () => 0);
          counts[dateKey] = counts[dateKey]! + point.completionCount;
        }
      }
      final sortedKeys = counts.keys.toList()..sort();
      setState(() {
        _groupedDates = sortedKeys;
        _datesToCount = counts;
        _draftFrom = sortedKeys.isNotEmpty ? sortedKeys.first : null;
        _draftTo = sortedKeys.isNotEmpty ? sortedKeys.last : null;
        _filteredGroupedDates = sortedKeys;
        _hasActiveFilters = false;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = AppLocalizations.of(context).unknownError;
        _isLoading = false;
      });
    }
  }

  void _onFromChanged(String? value) {
    setState(() {
      _draftFrom = value;
      _hasActiveFilters = false;
    });
  }

  void _onToChanged(String? value) {
    setState(() {
      _draftTo = value;
      _hasActiveFilters = false;
    });
  }

  void _applyFilters() {
    final l10n = AppLocalizations.of(context);
    if (_draftFrom == null || _draftTo == null) {
      return;
    }

    final from = DateTime.tryParse(_draftFrom!);
    final to = DateTime.tryParse(_draftTo!);
    if (from == null || to == null) {
      return;
    }

    if (from.isAfter(to)) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.fromEnglishSource('Invalid date range')),
          content: Text(l10n.invalidDateRange),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.close),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _filteredGroupedDates = _groupedDates.where((dateKey) {
        final date = DateTime.tryParse(dateKey);
        if (date == null) return false;
        return !date.isBefore(from) && !date.isAfter(to);
      }).toList();
      _hasActiveFilters = true;
    });
  }

  void _resetFilters() {
    setState(() {
      _draftFrom = _groupedDates.isNotEmpty ? _groupedDates.first : null;
      _draftTo = _groupedDates.isNotEmpty ? _groupedDates.last : null;
      _filteredGroupedDates = _groupedDates;
      _hasActiveFilters = false;
    });
  }

  void _onDateSelected(String dateKey) {
    final count = _datesToCount[dateKey] ?? 0;
    if (!mounted) return;
    _showDateTransitions(context, dateKey, count);
  }

  void _showDateTransitions(
    BuildContext context,
    String dateKey,
    int count,
  ) {
    final l10n = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          l10n.transitionsForDate(dateKey),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.tasksCompletedOnDate(count),
                style: const TextStyle(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.transitionsDescription,
                style: const TextStyle(
                  color: AppTheme.mutedText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  Widget _buildDateDropdown({
    required AppLocalizations l10n,
    required String label,
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 8,
          vertical: 8,
        ),
      ),
      value: value,
      items: [
        for (final dateKey in _groupedDates)
          DropdownMenuItem<String>(
            value: dateKey,
            child: Text(
              intl.DateFormat.yMMMd(
                Localizations.localeOf(context).toLanguageTag(),
              ).format(
                intl.DateFormat('yyyy-MM-dd').parse(dateKey).toLocal(),
              ),
            ),
          ),
      ],
      onChanged: onChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.navy,
        foregroundColor: Colors.white,
        title: Text(l10n.completionTransitions),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: l10n.fromEnglishSource('Back'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: l10n.fromEnglishSource('Close'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _filteredGroupedDates.isEmpty
                  ? Center(
                      child: Text(
                        AppLocalizations.of(context)
                            .fromEnglishSource(
                              'No recorded completion transitions for this period.',
                            ),
                        style: const TextStyle(color: AppTheme.mutedText),
                      ),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildDateFilterHeader(l10n),
                          const SizedBox(height: 24),
                          _buildDateGroupedRows(l10n),
                          const SizedBox(height: 24),
                          _buildSummary(l10n),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildDateFilterHeader(AppLocalizations l10n) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.filter_alt_outlined,
                  color: AppTheme.navy,
                  size: 20,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.filters,
                  style: const TextStyle(
                    color: AppTheme.navy,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            // Date range filters - stacked vertically on narrow screens,
            // side by side on wider screens
            LayoutBuilder(
              builder: (context, constraints) {
                final isNarrow = constraints.maxWidth < 600;
                return isNarrow
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildDateDropdown(
                            l10n: l10n,
                            label: l10n.fromDate,
                            value: _draftFrom,
                            onChanged: _onFromChanged,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _buildDateDropdown(
                            l10n: l10n,
                            label: l10n.toDate,
                            value: _draftTo,
                            onChanged: _onToChanged,
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: _buildDateDropdown(
                              l10n: l10n,
                              label: l10n.fromDate,
                              value: _draftFrom,
                              onChanged: _onFromChanged,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: _buildDateDropdown(
                              l10n: l10n,
                              label: l10n.toDate,
                              value: _draftTo,
                              onChanged: _onToChanged,
                            ),
                          ),
                        ],
                      );
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                OutlinedButton(
                  onPressed: _resetFilters,
                  child: Text(l10n.clear),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: _applyFilters,
                  child: Text(l10n.applyButton),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateGroupedRows(AppLocalizations l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [..._filteredGroupedDates.map((dateKey) {
        final date = intl.DateFormat('yyyy-MM-dd').parse(dateKey);
        final count = _datesToCount[dateKey] ?? 0;
        return _TransitionDayRow(
          date: date,
          dateKey: dateKey,
          transitionCount: count,
          onTap: () => _onDateSelected(dateKey),
        );
      })],
    );
  }

  Widget _buildSummary(AppLocalizations l10n) {
    final displayCount = _filteredGroupedDates.length;
    final totalCount = _groupedDates.length;
    final text = _hasActiveFilters
        ? l10n.filteredTransitions(displayCount, totalCount)
        : l10n.totalTransitionDates(totalCount);
    return Text(
      text,
      style: const TextStyle(
        color: AppTheme.mutedText,
        fontSize: 12,
      ),
      textAlign: TextAlign.end,
    );
  }
}

/// Compact daily row for a transition date.
class _TransitionDayRow extends StatelessWidget {
  const _TransitionDayRow({
    required this.date,
    required this.dateKey,
    required this.transitionCount,
    required this.onTap,
  });

  final DateTime date;
  final String dateKey;
  final int transitionCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.control);
    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: radius,
          border: Border.all(color: AppTheme.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              // Date day number
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.avatarBackground,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Center(
                  child: Text(
                    intl.DateFormat('d', Localizations.localeOf(context).toLanguageTag()).format(date),
                    style: const TextStyle(
                      color: AppTheme.navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              // Date label
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      intl.DateFormat.yMMMd(
                            Localizations.localeOf(context).toLanguageTag())
                          .format(date.toLocal()),
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      AppLocalizations.of(context).transitionsShort(
                          transitionCount),
                      style: const TextStyle(
                        color: AppTheme.mutedText,
                        fontSize: 10,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.mutedText,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
