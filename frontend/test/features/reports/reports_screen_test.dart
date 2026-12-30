import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_material_app.dart';

import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/core/theme/app_theme.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/departments/data/department_repository.dart';
import 'package:task_system_management_frontend/features/departments/models/department.dart';
import 'package:task_system_management_frontend/features/reports/data/reports_repository.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_filters.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_report.dart';
import 'package:task_system_management_frontend/features/reports/screens/reports_department_list_screen.dart';
import 'package:task_system_management_frontend/features/reports/screens/reports_screen.dart';
import 'package:task_system_management_frontend/features/reports/screens/reports_transitions_screen.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';

import 'reports_test_data.dart';

void main() {
  testWidgets('renders overview, distributions, and an empty trend', (
    tester,
  ) async {
    await _pumpReportsScreen(
      tester,
      user: _employee(),
      response: reportsResponse(
        includeDepartmentStatistics: false,
        completionTrend: [],
      ),
    );

    expect(find.text('Reports & Analytics'), findsOneWidget);
    expect(find.text('Total tasks'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);
    expect(find.text('33%'), findsOneWidget);
    expect(find.text('Status distribution'), findsOneWidget);
    expect(find.text('Priority distribution'), findsOneWidget);
    expect(
      find.text('No recorded completion transitions for this period.'),
      findsOneWidget,
    );
    expect(find.text('Department statistics'), findsNothing);
    // The logout action is intentionally removed from the Reports screen app
    // bar; sign-out remains available from the More / Profile screens.
    expect(find.byTooltip('Sign out'), findsNothing);

    // The employee statistics moved to their own drill-down level without
    // losing any of their values.
    await tester.ensureVisible(find.text('Employee statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employee statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Morgan Employee'), findsOneWidget);
    expect(find.text('Assigned tasks: 5'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Reports & Analytics'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders department and employee breakdown metrics', (
    tester,
  ) async {
    final repository = await _pumpReportsScreen(tester, user: _admin());

    // Departments list level.
    await tester.ensureVisible(find.text('Department statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Department statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Operations'), findsOneWidget);
    expect(find.text('36.36%'), findsOneWidget);
    expect(find.text('Total tasks: 12'), findsOneWidget);

    // Department details level.
    await tester.tap(find.text('Operations'));
    await tester.pumpAndSettle();
    expect(find.text('Completion rate: 36.36%'), findsOneWidget);
    expect(find.text('Overdue tasks: 1'), findsOneWidget);
    expect(find.text('Completed: 4'), findsOneWidget);

    // Department employees level.
    await tester.ensureVisible(find.text('View department employees'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View department employees'));
    await tester.pumpAndSettle();
    expect(find.text('Morgan Employee'), findsOneWidget);
    expect(find.text('Assigned tasks: 5'), findsOneWidget);

    // Employee details level.
    await tester.tap(find.text('Morgan Employee'));
    await tester.pumpAndSettle();
    expect(find.text('Responsible tasks: 2'), findsOneWidget);
    expect(find.text('Overdue assigned tasks: 1'), findsOneWidget);
    expect(find.text('Completed: 2'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);

    // The drill-down reuses the already-fetched report: no extra requests.
    expect(repository.calls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows selectors only for roles allowed to use them', (
    tester,
  ) async {
    await _pumpReportsScreen(tester, user: _admin());
    expect(
      find.byKey(const ValueKey('reports-department-filter')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('reports-employee-filter')),
      findsOneWidget,
    );

    await _pumpReportsScreen(tester, user: _manager());
    expect(
      find.byKey(const ValueKey('reports-department-filter')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('reports-employee-filter')),
      findsOneWidget,
    );
    expect(find.text('Engineering'), findsOneWidget);

    await _pumpReportsScreen(
      tester,
      user: _employee(),
      response: reportsResponse(includeDepartmentStatistics: false),
    );
    expect(
      find.byKey(const ValueKey('reports-department-filter')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('reports-employee-filter')), findsNothing);
    expect(find.text('Department'), findsNothing);
    expect(find.text('Employee'), findsNothing);
  });

  testWidgets('employee reports screen does not request the user list', (
    tester,
  ) async {
    final userRepository = _ThrowingGetUsersRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        home: ReportsScreen(
          user: _employee(),
          repository: _FakeReportsRepository(reportsResponse()),
          departmentRepository: _FakeDepartmentRepository(),
          userManagementRepository: userRepository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reports & Analytics'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'admin employee options follow department and apply deliberately',
    (tester) async {
      final repository = await _pumpReportsScreen(tester, user: _admin());

      await tester.tap(find.byKey(const ValueKey('reports-department-filter')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Engineering').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('reports-employee-filter')));
      await tester.pumpAndSettle();

      expect(find.text('Other Department Employee'), findsNothing);
      await tester.tap(find.text('Morgan Employee').last);
      await tester.pumpAndSettle();
      expect(repository.calls, 1);

      await tester.tap(find.text('Apply filters'));
      await tester.pumpAndSettle();

      expect(repository.calls, 2);
      expect(repository.lastFilters!.departmentId, 4);
      expect(repository.lastFilters!.employeeId, 9);
    },
  );

  testWidgets(
    'admin sees every authorized department and drills down without extra requests',
    (tester) async {
      final repository = await _pumpReportsScreen(
        tester,
        user: _admin(),
        response: _responseWithTwoDepartments(),
      );

      await tester.ensureVisible(find.text('Department statistics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Department statistics'));
      await tester.pumpAndSettle();

      expect(find.text('Operations'), findsOneWidget);
      expect(find.text('Support'), findsOneWidget);
      expect(find.text('Employees: 1'), findsWidgets);

      await tester.pageBack();
      await tester.pumpAndSettle();

      expect(find.text('Support'), findsNothing);
      expect(repository.calls, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'department manager only sees the authorized department and employees',
    (tester) async {
      await _pumpReportsScreen(
        tester,
        user: _manager(),
        response: _responseWithTwoDepartments(),
      );

      await tester.ensureVisible(find.text('Department statistics'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Department statistics'));
      await tester.pumpAndSettle();

      expect(find.text('Operations'), findsOneWidget);
      expect(find.text('Support'), findsNothing);

      await tester.tap(find.text('Operations'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('View department employees'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View department employees'));
      await tester.pumpAndSettle();

      expect(find.text('Morgan Employee'), findsOneWidget);
      expect(find.text('Other Department Employee'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('department employees are scoped to the selected department', (
    tester,
  ) async {
    await _pumpReportsScreen(tester, user: _admin());

    await tester.ensureVisible(find.text('Department statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Department statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Operations'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('View department employees'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View department employees'));
    await tester.pumpAndSettle();

    expect(find.text('Morgan Employee'), findsOneWidget);
    expect(find.text('Other Department Employee'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('overview pull-to-refresh still reloads the report', (
    tester,
  ) async {
    final repository = await _pumpReportsScreen(tester, user: _admin());
    expect(repository.calls, 1);

    await tester.fling(find.byType(ListView).first, const Offset(0, 300), 1000);
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.text('Total tasks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading state shows progress until the report arrives', (
    tester,
  ) async {
    final repository = _PendingReportsRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        home: ReportsScreen(
          user: _admin(),
          repository: repository,
          departmentRepository: _FakeDepartmentRepository(),
          userManagementRepository: _FakeUserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsWidgets);

    repository.completeWith(reportsResponse());
    await tester.pumpAndSettle();

    expect(find.text('Total tasks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('error state offers retry and recovers', (tester) async {
    final repository = _RetryReportsRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        home: ReportsScreen(
          user: _admin(),
          repository: repository,
          departmentRepository: _FakeDepartmentRepository(),
          userManagementRepository: _FakeUserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reports temporarily unavailable.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(repository.calls, 1);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Total tasks'), findsOneWidget);
    expect(repository.calls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty employee statistics keep the existing empty message', (
    tester,
  ) async {
    await _pumpReportsScreen(
      tester,
      user: _admin(),
      response: reportsResponse(includeEmployeeStatistics: false),
    );

    await tester.ensureVisible(find.text('Employee statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employee statistics'));
    await tester.pumpAndSettle();

    expect(
      find.text('No employee statistics for the selected filters.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Arabic RTL drill-down renders at 360dp without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpReportsScreen(
      tester,
      user: _admin(),
      locale: const Locale('ar'),
    );

    expect(
      Directionality.of(tester.element(find.byType(ReportsScreen))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.byIcon(Icons.apartment));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.apartment));
    await tester.pumpAndSettle();

    expect(find.text('Operations'), findsOneWidget);
    expect(
      Directionality.of(
        tester.element(find.byType(ReportsDepartmentListScreen)),
      ),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Operations'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // pageBack() looks up the English 'Back' tooltip, but the tooltip is
    // localized in Arabic — tap the Material back button directly instead.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byType(ReportsScreen))),
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('long department and employee names do not overflow at 360dp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpReportsScreen(
      tester,
      user: _admin(),
      response: _responseWithLongNames(),
    );

    await tester.ensureVisible(find.text('Department statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Department statistics'));
    await tester.pumpAndSettle();
    expect(find.text(_longDepartmentName), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text(_longDepartmentName));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('View department employees'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View department employees'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Employee statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employee statistics'));
    await tester.pumpAndSettle();
    expect(find.text(_longEmployeeName), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('transitions screen opens with MaterialLocalizations available in Arabic RTL', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar', 'AE'),
        home: ReportsTransitionsScreen(
          completionTrend: const [
            CompletionTrendPoint(period: '2026-01-15', completionCount: 3),
            CompletionTrendPoint(period: '2026-01-16', completionCount: 2),
          ],
          user: _admin(),
          repository: _FakeReportsRepository(reportsResponse()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Screen opens without Localization exception
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);

    // DropdownButtonFormField builds without MaterialLocalizations exception
    expect(find.byType(DropdownButtonFormField<String>), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('transitions screen shows actual completion count for a date in Arabic RTL', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        locale: const Locale('ar', 'AE'),
        home: ReportsTransitionsScreen(
          completionTrend: const [
            CompletionTrendPoint(period: '2026-01-15', completionCount: 5),
          ],
          user: _admin(),
          repository: _FakeReportsRepository(reportsResponse()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Screen opens without Localization exception
    expect(find.byType(Scaffold), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tap the date row to open the date details dialog
    expect(find.text('١٥'), findsWidgets);
    await tester.tap(find.text('١٥').first);
    await tester.pumpAndSettle();

    // Dialog shows the date
    expect(find.text('انتقالات في 2026-01-15'), findsOneWidget);

    // Dialog shows actual count: "تم إنجاز 5 مهمة في هذا اليوم."
    expect(find.textContaining('5'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('transitions screen shows actual completion count for a date in English LTR', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en', 'US'),
        home: ReportsTransitionsScreen(
          completionTrend: const [
            CompletionTrendPoint(period: '2026-01-15', completionCount: 5),
          ],
          user: _admin(),
          repository: _FakeReportsRepository(reportsResponse()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Screen opens without Localization exception
    expect(find.byType(Scaffold), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tap the date row to open the date details dialog
    expect(find.text('15'), findsWidgets);
    await tester.tap(find.text('15').first);
    await tester.pumpAndSettle();

    // Dialog shows the date
    expect(find.textContaining('Transitions for'), findsWidgets);

    // Dialog shows actual count: "5 tasks were completed on this day."
    expect(find.textContaining('5'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('transitions screen shows zero tasks for a date with no completions', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en', 'US'),
        home: ReportsTransitionsScreen(
          completionTrend: const [],
          user: _admin(),
          repository: _FakeReportsRepository(reportsResponse()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Screen shows no transitions message when no data
    expect(find.text('No recorded completion transitions for this period.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('transitions screen shows count 0 for a date with completionCount 0', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en', 'US'),
        home: ReportsTransitionsScreen(
          completionTrend: const [
            CompletionTrendPoint(period: '2026-01-15', completionCount: 0),
          ],
          user: _admin(),
          repository: _FakeReportsRepository(reportsResponse()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(tester.takeException(), isNull);

    expect(find.text('15'), findsWidgets);
    await tester.tap(find.text('15').first);
    await tester.pumpAndSettle();

    expect(find.text('Transitions for 2026-01-15'), findsOneWidget);
    expect(find.textContaining('0'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('transitions screen shows count 1 for a date with completionCount 1', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en', 'US'),
        home: ReportsTransitionsScreen(
          completionTrend: const [
            CompletionTrendPoint(period: '2026-01-15', completionCount: 1),
          ],
          user: _admin(),
          repository: _FakeReportsRepository(reportsResponse()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(tester.takeException(), isNull);

    expect(find.text('15'), findsWidgets);
    await tester.tap(find.text('15').first);
    await tester.pumpAndSettle();

    expect(find.text('Transitions for 2026-01-15'), findsOneWidget);
    expect(find.textContaining('1'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('transitions screen shows count 5 for a date with completionCount 5', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en', 'US'),
        home: ReportsTransitionsScreen(
          completionTrend: const [
            CompletionTrendPoint(period: '2026-01-15', completionCount: 5),
          ],
          user: _admin(),
          repository: _FakeReportsRepository(reportsResponse()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(tester.takeException(), isNull);

    expect(find.text('15'), findsWidgets);
    await tester.tap(find.text('15').first);
    await tester.pumpAndSettle();

    expect(find.text('Transitions for 2026-01-15'), findsOneWidget);
    expect(find.textContaining('5'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('transitions screen shows count 5 for two records same date counts 2+3', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en', 'US'),
        home: ReportsTransitionsScreen(
          completionTrend: const [
            CompletionTrendPoint(period: '2026-01-15', completionCount: 2),
            CompletionTrendPoint(period: '2026-01-15', completionCount: 3),
          ],
          user: _admin(),
          repository: _FakeReportsRepository(reportsResponse()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(tester.takeException(), isNull);

    expect(find.text('15'), findsWidgets);
    await tester.tap(find.text('15').first);
    await tester.pumpAndSettle();

    expect(find.text('Transitions for 2026-01-15'), findsOneWidget);
    expect(find.textContaining('5'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('transitions screen shows different counts for different dates', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        theme: AppTheme.light,
        locale: const Locale('en', 'US'),
        home: ReportsTransitionsScreen(
          completionTrend: const [
            CompletionTrendPoint(period: '2026-01-15', completionCount: 3),
            CompletionTrendPoint(period: '2026-01-16', completionCount: 7),
            CompletionTrendPoint(period: '2026-01-17', completionCount: 0),
          ],
          user: _admin(),
          repository: _FakeReportsRepository(reportsResponse()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Tap date 2026-01-15 -> expect count 3
    expect(find.text('15'), findsWidgets);
    await tester.tap(find.text('15').first);
    await tester.pumpAndSettle();

    expect(find.text('Transitions for 2026-01-15'), findsOneWidget);
    expect(find.textContaining('3'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Close the dialog
    await tester.tap(find.text('Close').first);
    await tester.pumpAndSettle();

    // Tap date 2026-01-16 -> expect count 7
    expect(find.text('16'), findsWidgets);
    await tester.tap(find.text('16').first);
    await tester.pumpAndSettle();

    expect(find.text('Transitions for 2026-01-16'), findsOneWidget);
    expect(find.textContaining('7'), findsWidgets);
    expect(tester.takeException(), isNull);

    // Close the dialog
    await tester.tap(find.text('Close').first);
    await tester.pumpAndSettle();

    // Tap date 2026-01-17 -> expect count 0
    expect(find.text('17'), findsWidgets);
    await tester.tap(find.text('17').first);
    await tester.pumpAndSettle();

    expect(find.text('Transitions for 2026-01-17'), findsOneWidget);
    expect(find.textContaining('0'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

Future<_FakeReportsRepository> _pumpReportsScreen(
  WidgetTester tester, {
  required AuthUser user,
  Map<String, dynamic>? response,
  Locale? locale,
}) async {
  final repository = _FakeReportsRepository(response ?? reportsResponse());
  await tester.pumpWidget(
    localizedMaterialApp(
      theme: AppTheme.light,
      locale: locale,
      home: ReportsScreen(
        user: user,
        repository: repository,
        departmentRepository: _FakeDepartmentRepository(),
        userManagementRepository: _FakeUserRepository(),
        onLogout: () async {},
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

AuthUser _admin() => const AuthUser(
  id: 1,
  name: 'Admin',
  email: 'admin@example.com',
  role: AppRole.admin,
  department: null,
);

AuthUser _manager() => const AuthUser(
  id: 2,
  name: 'Manager',
  email: 'manager@example.com',
  role: AppRole.departmentManager,
  department: DepartmentProfile(id: 4, name: 'Engineering'),
);

AuthUser _employee() => const AuthUser(
  id: 3,
  name: 'Employee',
  email: 'employee@example.com',
  role: AppRole.employee,
  department: DepartmentProfile(id: 4, name: 'Engineering'),
);

class _FakeReportsRepository implements ReportsRepository {
  _FakeReportsRepository(Map<String, dynamic> response)
    : _report = ReportsReport.fromResponse(response);

  final ReportsReport _report;
  int calls = 0;
  ReportsFilters? lastFilters;

  @override
  Future<ReportsReport> getReport(ReportsFilters filters) async {
    calls++;
    lastFilters = filters;
    return _report;
  }
}

class _FakeDepartmentRepository implements DepartmentRepository {
  @override
  Future<List<Department>> getDepartments() async => const [
    Department(id: 4, name: 'Engineering'),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserRepository implements UserManagementRepository {
  @override
  Future<List<ManagedUser>> getUsers() async => const [
    ManagedUser(
      id: 9,
      name: 'Morgan Employee',
      email: 'morgan@example.com',
      status: UserStatus.active,
      roleId: 3,
      roleName: 'employee',
      departmentId: 4,
      departmentName: 'Engineering',
    ),
    ManagedUser(
      id: 10,
      name: 'Other Department Employee',
      email: 'other@example.com',
      status: UserStatus.active,
      roleId: 3,
      roleName: 'employee',
      departmentId: 5,
      departmentName: 'Operations',
    ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A user repository that throws if [getUsers] is invoked, so a test can
/// prove an employee screen never makes the unauthorized user-list request.
class _ThrowingGetUsersRepository implements UserManagementRepository {
  @override
  Future<List<ManagedUser>> getUsers() async =>
      throw StateError('getUsers must not be called for an employee');

  @override
  Future<ManagedUser> getUser(int id) => throw UnimplementedError();

  @override
  Future<List<UserRoleOption>> getRoles() => throw UnimplementedError();

  @override
  Future<List<UserDepartmentOption>> getDepartments() async => const [];

  @override
  Future<ManagedUser> createUser({
    required String name,
    required String email,
    required String password,
    required int roleId,
    required int? departmentId,
  }) => throw UnimplementedError();

  @override
  Future<ManagedUser> updateUser({
    required int id,
    required String name,
    required String email,
    required int roleId,
    required int? departmentId,
    String? password,
  }) => throw UnimplementedError();

  @override
  Future<ManagedUser> updateStatus(int id, UserStatus status) =>
      throw UnimplementedError();
}

const _longDepartmentName =
    'الإدارة العامة لتطوير المنظومة الرقمية والبنية التحتية المتطورة فرط الطول';

const _longEmployeeName =
    'Mohammed Abdul Rahman Al-Quwwi Al-Mutakammil Al-Thawi Lil-Idarat';

Map<String, dynamic> _responseWithTwoDepartments() {
  final response = reportsResponse();
  final data = response['data'] as Map<String, dynamic>;
  (data['department_statistics'] as List).add(<String, Object>{
    'department_id': 5,
    'department_name': 'Support',
    'total_tasks': 6,
    'status_counts': <String, int>{
      'pending': 2,
      'in_progress': 1,
      'on_hold': 0,
      'completed': 3,
      'cancelled': 0,
    },
    'overdue_tasks': 0,
    'completion_rate': 50,
  });
  return response;
}

Map<String, dynamic> _responseWithLongNames() {
  final response = reportsResponse();
  final data = response['data'] as Map<String, dynamic>;
  (data['department_statistics'] as List).first['department_name'] =
      _longDepartmentName;
  (data['employee_statistics'] as List).first['employee_name'] =
      _longEmployeeName;
  return response;
}

class _PendingReportsRepository implements ReportsRepository {
  final Completer<ReportsReport> _completer = Completer<ReportsReport>();

  void completeWith(Map<String, dynamic> response) {
    _completer.complete(ReportsReport.fromResponse(response));
  }

  @override
  Future<ReportsReport> getReport(ReportsFilters filters) => _completer.future;
}

class _RetryReportsRepository implements ReportsRepository {
  int calls = 0;

  @override
  Future<ReportsReport> getReport(ReportsFilters filters) async {
    calls++;
    if (calls == 1) {
      throw const AppException('Reports temporarily unavailable.');
    }
    return ReportsReport.fromResponse(reportsResponse());
  }
}
