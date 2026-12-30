import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_material_app.dart';

import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'package:task_system_management_frontend/features/tasks/models/task_collaboration.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_trash_screen.dart';
import 'package:task_system_management_frontend/l10n/app_localization_config.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'deleted tasks card does not overflow on a narrow English screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = _TrashTaskRepository(
        tasks: [
          _longTask(
            id: 1,
            title: 'A very long task title that needs to wrap on narrow screens',
            responsibleName: 'A Very Long Responsible Person Name',
          ),
        ],
      );
      await tester.pumpWidget(
        localizedMaterialApp(
          home: TaskTrashScreen(
            user: _admin,
            repository: repository,
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // No RenderFlex overflow/layout exception on the narrow screen.
      expect(tester.takeException(), isNull);

      // Task information remains readable and action buttons stay visible.
      expect(
        find.textContaining('A very long task title'),
        findsOneWidget,
      );
      expect(find.textContaining('Operations'), findsOneWidget);
      expect(find.textContaining('Amina Admin'), findsOneWidget);
      expect(find.byTooltip('Restore task'), findsOneWidget);
      expect(find.byTooltip('Permanently archive task'), findsOneWidget);
    },
  );

  testWidgets(
    'deleted tasks card does not overflow on a narrow Arabic screen',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = _TrashTaskRepository(
        tasks: [
          _longTask(
            id: 1,
            title: 'عنوان مهمة طويل جداً يحتاج إلى تغليف على الشاشات الضيقة',
            responsibleName: 'شخص مسؤول جداً له اسم طويل جداً',
          ),
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizationConfig.delegates,
          home: TaskTrashScreen(
            user: _admin,
            repository: repository,
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // No RenderFlex overflow/layout exception on the narrow Arabic screen.
      expect(tester.takeException(), isNull);

      // Arabic task information remains visible.
      expect(
        find.textContaining('عنوان مهمة طويل جداً'),
        findsOneWidget,
      );
    },
  );
}

final _admin = AuthUser(
  id: 1,
  name: 'Amina Admin',
  email: 'admin@example.test',
  role: AppRole.admin,
  department: null,
);

ManagedTask _longTask({
  required int id,
  required String title,
  required String responsibleName,
}) {
  return ManagedTask(
    id: id,
    title: title,
    description: 'Deleted task description.',
    status: TaskStatus.cancelled,
    priority: TaskPriority.high,
    createdBy: 1,
    departmentId: 7,
    department: const TaskDepartment(id: 7, name: 'Operations'),
    creator: const TaskPerson(id: 1, name: 'Amina Admin'),
    assignments: [
      TaskAssignment(
        id: 13,
        userId: 13,
        isResponsible: true,
        user: TaskPerson(id: 13, name: responsibleName),
      ),
    ],
  );
}

class _TrashTaskRepository implements TaskManagementRepository {
  _TrashTaskRepository({this.tasks = const []});

  final List<ManagedTask> tasks;

  @override
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) async => tasks;

  @override
  Future<TaskPage> getTasks({
    int page = 1,
    int perPage = 15,
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
    int? assignedTo,
    bool? overdue,
    String? sortBy,
    String? sortDirection,
  }) => throw UnimplementedError();

  @override
  Future<ManagedTask> getTask(int id) => throw UnimplementedError();

  @override
  Future<List<ManagedTask>> getUpcomingTasks() => throw UnimplementedError();

  @override
  Future<List<TaskComment>> getComments(int taskId) => throw UnimplementedError();

  @override
  Future<TaskComment> addComment({
    required int taskId,
    required String comment,
  }) => throw UnimplementedError();

  @override
  Future<TaskComment> updateComment({
    required int taskId,
    required int commentId,
    required String comment,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteComment({
    required int taskId,
    required int commentId,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) => throw UnimplementedError();

  @override
  Future<TaskAttachment> uploadAttachment({
    required int taskId,
    required String filePath,
    required String fileName,
    ProgressCallback? onSendProgress,
  }) => throw UnimplementedError();

  @override
  Future<DownloadedTaskAttachment> downloadAttachment({
    required int taskId,
    required TaskAttachment attachment,
    ProgressCallback? onReceiveProgress,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> getAssignments(int taskId) => throw UnimplementedError();

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) => throw UnimplementedError();

  @override
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  }) => throw UnimplementedError();

  @override
  Future<ManagedTask> updateTask({
    required int id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    int? departmentId,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteTask(int id) => throw UnimplementedError();

  @override
  Future<ManagedTask> updateStatus(int id, TaskStatus status) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  }) => throw UnimplementedError();

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) => throw UnimplementedError();

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) => throw UnimplementedError();

  @override
  Future<ManagedTask> restoreTask(int id) => throw UnimplementedError();

  @override
  Future<void> forceArchiveTask(int id) => throw UnimplementedError();
}
