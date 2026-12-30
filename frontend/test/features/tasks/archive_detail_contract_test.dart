import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/localized_material_app.dart';

import 'package:task_system_management_frontend/core/network/api_client.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'package:task_system_management_frontend/features/tasks/models/task_collaboration.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_archive_detail_screen.dart';

/// Reproduction of the archived-task detail defect.
///
/// The payload below mirrors exactly what the backend returns from
/// `GET /api/task-archives/{archive}` (TaskArchiveResource +
/// TaskArchiveHistoryResource / TaskArchiveAssignmentResource /
/// TaskArchiveCommentResource / TaskArchiveAttachmentResource), using the same
/// fixture data as the backend test
/// `TaskTrashArchiveApiTest::test_archive_details_include_snapshots_and_hide_storage_paths`.
///
/// The backend nests identity objects (`actor`, `assignee`, `author`,
/// `uploader`) and prefixes relation keys with `source_`, while the Flutter
/// parsers previously expected flat keys (`task_id`, `user_id`, `actor_name`,
/// `author_name`, `uploader_name`, `user`) that the backend never sends.
/// The resulting FormatException made the archive detail screen show its error
/// state instead of the task details.
void main() {
  test('archive detail response from the backend parses every relation', () async {
    final repository = LaravelTaskManagementRepository(_ArchiveDetailApi());

    final detail = await repository.getArchiveDetail(501);

    expect(detail.archive.id, 501);
    expect(detail.archive.sourceTaskId, 42);
    expect(detail.archive.title, 'Complete archive snapshot');
    expect(detail.archive.departmentName, 'Engineering');
    expect(detail.archive.creatorName, 'Carla Creator');
    expect(detail.archive.archiverName, 'Mona Manager');

    expect(detail.loadedHistory, hasLength(1));
    final history = detail.loadedHistory.single;
    expect(history.taskId, 42);
    expect(history.sequence, 1);
    expect(history.actorName, 'Carla Creator');
    expect(history.action, 'task_updated');

    expect(detail.loadedAssignments, hasLength(1));
    final assignment = detail.loadedAssignments.single;
    expect(assignment.userId, 2);
    expect(assignment.isResponsible, isTrue);
    expect(assignment.user?.name, 'Mona Manager');

    expect(detail.loadedComments, hasLength(1));
    final comment = detail.loadedComments.single;
    expect(comment.taskId, 42);
    expect(comment.authorName, 'Carla Creator');
    expect(comment.authorRole, 'employee');
    expect(comment.comment, 'Preserved deleted comment.');
    expect(comment.commentCreatedAt, isNotNull);
    expect(comment.commentDeletedAt, isNotNull);

    expect(detail.loadedAttachments, hasLength(1));
    final attachment = detail.loadedAttachments.single;
    expect(attachment.uploaderName, 'Carla Creator');
    expect(attachment.fileName, 'document.pdf');
    expect(attachment.cleanupStatus, 'pending');
  });

  test('archive detail parses a null department snapshot without crashing', () async {
    final repository = LaravelTaskManagementRepository(
      _ArchiveDetailApi(departmentName: null),
    );

    final detail = await repository.getArchiveDetail(501);

    expect(detail.archive.departmentName, '');
    expect(detail.archive.title, 'Complete archive snapshot');
  });

  testWidgets('archive detail screen renders the archived task and relations', (
    tester,
  ) async {
    _useDetailViewport(tester);

    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveDetailScreen(
          archiveId: 501,
          user: _admin,
          repository: _DetailOnlyRepository(_ArchiveDetailApi()),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The task header and every relation must render, not an error state.
    expect(find.text('Complete archive snapshot'), findsOneWidget);
    expect(find.text('Preserved deleted comment.'), findsOneWidget);
    expect(find.text('Mona Manager'), findsWidgets);
    expect(find.text('document.pdf'), findsOneWidget);
    expect(find.text('task_updated'), findsOneWidget);
    expect(find.textContaining('The response contains an invalid'), findsNothing);
  });

  testWidgets('archive detail renders a comment without a created timestamp', (
    tester,
  ) async {
    _useDetailViewport(tester);

    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveDetailScreen(
          archiveId: 501,
          user: _admin,
          repository: _DetailOnlyRepository(
            _ArchiveDetailApi(nullCommentCreatedAt: true),
          ),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Complete archive snapshot'), findsOneWidget);
    expect(find.text('Preserved deleted comment.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('archive detail pull-to-refresh reloads through the existing loader', (
    tester,
  ) async {
    _useDetailViewport(tester);
    final api = _ArchiveDetailApi();

    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveDetailScreen(
          archiveId: 501,
          user: _admin,
          repository: _DetailOnlyRepository(api),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(api.callCount, 1);
    expect(find.text('Complete archive snapshot'), findsOneWidget);

    // The detail body is a short-enough scroll view; pull down to refresh.
    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 320),
      1000,
    );
    await tester.pumpAndSettle();

    // Exactly one reload through the same API path, content intact.
    expect(api.callCount, 2);
    expect(find.text('Complete archive snapshot'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

void _useDetailViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

const _admin = AuthUser(
  id: 1,
  name: 'Amina Admin',
  email: 'admin@example.test',
  role: AppRole.admin,
  department: null,
);

/// Builds the exact `GET /api/task-archives/{archive}` JSON body produced by
/// the Laravel resource classes.
Map<String, dynamic> _archiveDetailPayload({
  Object? departmentName = 'Engineering',
  bool nullCommentCreatedAt = false,
}) => {
      'data': {
        'id': 501,
        'source_task_id': 42,
        'title': 'Complete archive snapshot',
        'description': 'Task description.',
        'status': 'pending',
        'priority': 'medium',
        'due_date': null,
        'source_created_by': 11,
        'creator': {
          'name': 'Carla Creator',
          'email': 'creator@example.test',
          'role': 'employee',
        },
        'source_department_id': 7,
        'department_name': departmentName,
        'task_created_at': '2025-01-01T10:00:00.000000Z',
        'task_updated_at': '2025-01-02T10:00:00.000000Z',
        'task_deleted_at': '2025-01-03T10:00:00.000000Z',
        'archiver_user_id': 2,
        'archiver': {
          'name': 'Mona Manager',
          'email': 'manager@example.test',
          'role': 'department_manager',
        },
        'archived_at': '2025-01-04T10:00:00.000000Z',
        'history': [
          {
            'id': 900,
            'source_history_id': 55,
            'source_task_id': 42,
            'sequence': 1,
            'source_user_id': 11,
            'actor': {
              'name': 'Carla Creator',
              'email': 'creator@example.test',
              'role': 'employee',
            },
            'action': 'task_updated',
            'old_value': 'before',
            'new_value': 'after',
            'event_created_at': '2025-01-01T12:00:00.000000Z',
          },
        ],
        'assignments': [
          {
            'id': 700,
            'source_assignment_id': 31,
            'source_task_id': 42,
            'source_user_id': 2,
            'assignee': {
              'name': 'Mona Manager',
              'email': 'manager@example.test',
              'role': 'department_manager',
            },
            'is_responsible': true,
            'assigned_at': '2025-01-02T12:00:00.000000Z',
          },
        ],
        'comments': [
          {
            'id': 800,
            'source_comment_id': 44,
            'source_task_id': 42,
            'source_user_id': 11,
            'author': {
              'name': 'Carla Creator',
              'email': 'creator@example.test',
              'role': 'employee',
            },
            'comment': 'Preserved deleted comment.',
            'comment_created_at': nullCommentCreatedAt
                ? null
                : '2025-01-02T13:00:00.000000Z',
            'comment_updated_at': null,
            'comment_deleted_at': '2025-01-03T09:00:00.000000Z',
          },
        ],
        'attachments': [
          {
            'id': 600,
            'source_attachment_id': 21,
            'source_task_id': 42,
            'source_user_id': 11,
            'uploader': {
              'name': 'Carla Creator',
              'email': 'creator@example.test',
              'role': 'employee',
            },
            'file_name': 'document.pdf',
            'file_type': 'application/pdf',
            'file_size': 123,
            'attachment_created_at': '2025-01-02T14:00:00.000000Z',
            'cleanup_status': 'pending',
            'cleanup_attempts': 0,
            'cleanup_attempted_at': null,
            'cleanup_completed_at': null,
          },
        ],
      },
    };

class _ArchiveDetailApi implements ApiRequester {
  _ArchiveDetailApi({
    this.departmentName = 'Engineering',
    this.nullCommentCreatedAt = false,
  });

  final Object? departmentName;
  final bool nullCommentCreatedAt;
  int callCount = 0;

  @override
  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? query}) async {
    callCount++;
    return Response<dynamic>(
      requestOptions: RequestOptions(path: path),
      statusCode: 200,
      data: _archiveDetailPayload(
        departmentName: departmentName,
        nullCommentCreatedAt: nullCommentCreatedAt,
      ),
    );
  }

  @override
  Future<Response<dynamic>> post(String path, {Object? data}) =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> upload(
    String path,
    FormData data, {
    ProgressCallback? onSendProgress,
  }) => throw UnimplementedError();

  @override
  Future<Response<dynamic>> download(
    String path, {
    required String savePath,
    ProgressCallback? onReceiveProgress,
  }) => throw UnimplementedError();

  @override
  Future<Response<dynamic>> put(String path, {Object? data}) =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> patch(String path, {Object? data}) =>
      throw UnimplementedError();

  @override
  Future<Response<dynamic>> delete(String path) => throw UnimplementedError();
}

/// Delegates the archive detail call to the real repository so the widget test
/// exercises the production parsing path end to end.
class _DetailOnlyRepository implements TaskManagementRepository {
  _DetailOnlyRepository(ApiRequester api) : _delegate = LaravelTaskManagementRepository(api);

  final LaravelTaskManagementRepository _delegate;

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) =>
      _delegate.getArchiveDetail(archiveId);

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) => throw UnimplementedError();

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
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) => throw UnimplementedError();

  @override
  Future<List<ManagedTask>> getUpcomingTasks() => throw UnimplementedError();

  @override
  Future<List<TaskComment>> getComments(int taskId) => throw UnimplementedError();

  @override
  Future<TaskComment> addComment({required int taskId, required String comment}) =>
      throw UnimplementedError();

  @override
  Future<TaskComment> updateComment({
    required int taskId,
    required int commentId,
    required String comment,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteComment({required int taskId, required int commentId}) =>
      throw UnimplementedError();

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) =>
      throw UnimplementedError();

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
  Future<List<TaskAssignment>> getAssignments(int taskId) =>
      throw UnimplementedError();

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) =>
      throw UnimplementedError();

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
  Future<ManagedTask> updateStatus(int id, TaskStatus status) =>
      throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> removeUser({required int taskId, required int userId}) =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> restoreTask(int id) => throw UnimplementedError();

  @override
  Future<void> forceArchiveTask(int id) => throw UnimplementedError();
}
