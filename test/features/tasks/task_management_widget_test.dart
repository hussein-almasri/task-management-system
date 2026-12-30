import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/localized_material_app.dart';

import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/core/widgets/app_filter_sheet.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/l10n/app_localization_config.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/app_localizations_ar.dart';
import 'package:task_system_management_frontend/l10n/app_localizations_en.dart';
import 'package:task_system_management_frontend/l10n/english_source_lookup.dart';
import 'package:task_system_management_frontend/features/tasks/data/task_management_repository.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'package:task_system_management_frontend/features/tasks/models/task_collaboration.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_assignment_sheet.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_details_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_form_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_list_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_trash_screen.dart';
import 'package:task_system_management_frontend/features/tasks/screens/task_archive_list_screen.dart';
import 'package:task_system_management_frontend/features/users/data/user_management_repository.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';

void main() {
  setUpAll(() async {
    _tempDir = Directory.systemTemp.createTempSync('attachment_regression');
    _jpegFilePath = '${_tempDir!.path}/photo.jpg';
    _pngFilePath = '${_tempDir!.path}/photo.png';
    _htmlFilePath = '${_tempDir!.path}/error.html';
    _emptyFilePath = '${_tempDir!.path}/empty.jpg';
    _truncatedJpegFilePath = '${_tempDir!.path}/truncated.jpg';
    _riffOnlyFilePath = '${_tempDir!.path}/riff_only.bin';

    final jpegBytes = base64Decode(_jpegBase64);
    final pngBytes = base64Decode(_pngBase64);

    // Truncated JPEG: valid SOI marker (FF D8 FF) but cut off before EOI.
    final truncatedJpegBytes = <int>[0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10];
    // RIFF-only file: starts with "RIFF" but is not a WebP container.
    final riffOnlyBytes = <int>[0x52, 0x49, 0x46, 0x46, 0x00, 0x00, 0x00, 0x00, 0x57, 0x41, 0x56, 0x45];

    await File(_jpegFilePath).writeAsBytes(jpegBytes);
    await File(_pngFilePath).writeAsBytes(pngBytes);
    await File(_htmlFilePath).writeAsBytes(utf8.encode(_htmlContent));
    await File(_emptyFilePath).writeAsBytes(<int>[]);
    await File(_truncatedJpegFilePath).writeAsBytes(truncatedJpegBytes);
    await File(_riffOnlyFilePath).writeAsBytes(riffOnlyBytes);

    _jpegAttachment = TaskAttachment(
      id: 7,
      taskId: 42,
      uploadedBy: 1,
      fileName: 'photo.jpg',
      mimeType: 'image/jpeg',
      fileSize: jpegBytes.length,
      uploader: TaskAttachmentUploader(id: 1, name: 'Amina Admin'),
    );
    _pngAttachment = TaskAttachment(
      id: 8,
      taskId: 42,
      uploadedBy: 1,
      fileName: 'photo.png',
      mimeType: 'image/png',
      fileSize: pngBytes.length,
      uploader: TaskAttachmentUploader(id: 1, name: 'Amina Admin'),
    );
    _htmlAttachment = TaskAttachment(
      id: 9,
      taskId: 42,
      uploadedBy: 1,
      fileName: 'error.html',
      mimeType: 'text/html',
      fileSize: utf8.encode(_htmlContent).length,
      uploader: TaskAttachmentUploader(id: 1, name: 'Amina Admin'),
    );
    _emptyAttachment = TaskAttachment(
      id: 10,
      taskId: 42,
      uploadedBy: 1,
      fileName: 'empty.jpg',
      mimeType: 'image/jpeg',
      fileSize: 0,
      uploader: TaskAttachmentUploader(id: 1, name: 'Amina Admin'),
    );
    _truncatedJpegAttachment = TaskAttachment(
      id: 11,
      taskId: 42,
      uploadedBy: 1,
      fileName: 'truncated.jpg',
      mimeType: 'image/jpeg',
      fileSize: truncatedJpegBytes.length,
      uploader: TaskAttachmentUploader(id: 1, name: 'Amina Admin'),
    );
    _riffOnlyAttachment = TaskAttachment(
      id: 12,
      taskId: 42,
      uploadedBy: 1,
      fileName: 'riff_only.bin',
      mimeType: 'image/webp',
      fileSize: riffOnlyBytes.length,
      uploader: TaskAttachmentUploader(id: 1, name: 'Amina Admin'),
    );
  });

  tearDownAll(() async {
    await _tempDir?.delete(recursive: true);
    _tempDir = null;
  });

  testWidgets('task list shows errors with retry and loads tasks', (
    tester,
  ) async {
    final repository = _TaskRepository(tasks: [_pendingTask], failures: 1);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Task service unavailable.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Prepare release'), findsOneWidget);
  });

  testWidgets('task list searches by title and shows role-based actions', (
    tester,
  ) async {
    final tasks = [
      _pendingTask,
      _buildTask(
        id: 43,
        title: 'Review quarterly plan',
        status: TaskStatus.completed,
        priority: TaskPriority.low,
      ),
    ];
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _employee,
          repository: _TaskRepository(tasks: tasks),
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Create task'), findsNothing);
    expect(find.text('Prepare release'), findsOneWidget);
    expect(find.text('Review quarterly plan'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'quarterly');
    await tester.pump();
    await tester.pump();
    expect(find.text('Prepare release'), findsNothing);
    expect(find.text('Review quarterly plan'), findsOneWidget);

    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: _TaskRepository(tasks: tasks),
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();
    expect(find.byTooltip('Create task'), findsOneWidget);
  });

  testWidgets('task form rejects missing required fields', (tester) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskFormScreen(
          user: _admin,
          repository: _TaskRepository(),
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final createButton = find.widgetWithText(FilledButton, 'Create task');
    await tester.dragUntilVisible(
      createButton,
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await tester.pumpAndSettle();
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter a task title.'), findsOneWidget);
    expect(find.text('Enter a task description.'), findsOneWidget);
    expect(find.text('Select a department.'), findsOneWidget);
  });

  testWidgets('assigned employees can update status but cannot manage tasks', (
    tester,
  ) async {
    final repository = _TaskRepository(
      task: _buildTask(
        status: TaskStatus.pending,
        assignments: [_assignmentFor(13)],
      ),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Edit task'), findsNothing);
    expect(find.byTooltip('Delete task'), findsNothing);
    expect(find.byType(DropdownButtonFormField<TaskStatus>), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<TaskStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('In progress').last);
    await tester.pumpAndSettle();

    expect(repository.updatedStatus, TaskStatus.inProgress);
    expect(find.text('In progress'), findsWidgets);
  });

  testWidgets('task collaboration shows comments and attachments', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 1,
          comment: 'Please review this file.',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 1, name: 'Amina Admin'),
        ),
      ],
      attachments: [_attachment],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Please review this file.'), findsOneWidget);
    expect(find.text('Amina Admin'), findsWidgets);
    expect(find.text('release.pdf'), findsOneWidget);
    expect(find.textContaining('By Amina Admin'), findsOneWidget);
    expect(find.byTooltip('Upload attachment'), findsOneWidget);
    expect(find.byTooltip('Download and open release.pdf'), findsOneWidget);
    expect(find.textContaining('private'), findsNothing);
  });

  testWidgets('comments can be retried and whitespace comments are rejected', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      commentFailures: 1,
      attachmentFailures: 1,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Comments unavailable.'), findsOneWidget);
    await tester.tap(find.text('Retry comments'));
    await tester.pumpAndSettle();
    expect(find.text('No comments yet.'), findsOneWidget);
    expect(find.text('Attachments unavailable.'), findsOneWidget);
    await tester.tap(find.text('Retry attachments'));
    await tester.pumpAndSettle();
    expect(find.text('No attachments yet.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, '   \n ');
    await tester.tap(find.text('Post comment'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a comment.'), findsOneWidget);
    expect(repository.addCommentCalls, 0);
  });

  testWidgets('posting a comment trims it and refreshes the list', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '  Looks good.  ');
    await tester.tap(find.text('Post comment'));
    await tester.pumpAndSettle();

    expect(repository.lastComment, 'Looks good.');
    expect(find.text('Looks good.'), findsOneWidget);
    expect(find.text('Comment added.'), findsOneWidget);
  });

  testWidgets(
    'prevents duplicate comment submission while request is pending',
    (tester) async {
      _useTallViewport(tester);
      final repository = _TaskRepository(
        task: _buildTask(assignments: [_assignmentFor(13)]),
        pendingComment: Completer<TaskComment>(),
      );
      await tester.pumpWidget(
        localizedMaterialApp(
          home: TaskDetailsScreen(
            taskId: 42,
            user: _employee,
            repository: repository,
            userManagementRepository: _UserRepository(),
            onLogout: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).last, 'One comment');
      await tester.tap(find.text('Post comment'));
      await tester.pump();
      expect(repository.addCommentCalls, 1);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Post comment'),
            )
            .onPressed,
        isNull,
      );

      repository.pendingComment!.complete(
        const TaskComment(
          id: 1,
          taskId: 42,
          userId: 13,
          comment: 'One comment',
        ),
      );
      await tester.pumpAndSettle();
      expect(repository.addCommentCalls, 1);
    },
  );

  testWidgets('hides collaboration controls when backend denies access', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      collaborationError: const ApiException('Forbidden.', statusCode: 403),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Upload attachment'), findsNothing);
    expect(find.text('Add a comment'), findsNothing);
    expect(find.text('Forbidden.'), findsWidgets);
  });

  testWidgets('401 collaboration response invokes logout', (tester) async {
    var loggedOut = false;
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      collaborationError: const ApiException(
        'Unauthenticated.',
        statusCode: 401,
      ),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {
            loggedOut = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(loggedOut, isTrue);
  });

  testWidgets('assignment picker requires and sends one responsible assignee', (
    tester,
  ) async {
    final repository = _TaskRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        home: Scaffold(
          body: TaskAssignmentSheet(
            task: _pendingTask,
            user: _admin,
            repository: repository,
            userManagementRepository: _UserRepository(
              users: [_employeeRecord, _secondEmployeeRecord],
            ),
            onLogout: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Current assignees cannot be removed through the available API.',
      ),
      findsOneWidget,
    );
    final checkboxes = find.byType(Checkbox);
    await tester.tap(checkboxes.at(0));
    await tester.pumpAndSettle();
    await tester.tap(checkboxes.at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Radio<int>).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save assignments'));
    await tester.pumpAndSettle();

    expect(repository.assignedUserIds, [13, 14]);
    expect(repository.responsibleUserId, 14);
  });

  testWidgets('department managers only see employees in their department', (
    tester,
  ) async {
    await tester.pumpWidget(
      localizedMaterialApp(
        home: Scaffold(
          body: TaskAssignmentSheet(
            task: _pendingTask,
            user: _manager,
            repository: _TaskRepository(),
            userManagementRepository: _UserRepository(
              users: [_employeeRecord, _secondEmployeeRecord],
            ),
            onLogout: () async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Jordan Employee'), findsOneWidget);
    expect(find.text('Morgan Employee'), findsNothing);
  });

  testWidgets('trash screen renders without overflow on narrow screen', (
    tester,
  ) async {
    _useNarrowViewport(tester);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskTrashScreen(
          user: _admin,
          repository: _TaskRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Should render without layout overflow
    expect(find.byType(TaskTrashScreen), findsOneWidget);
    expect(find.text('Deleted Tasks'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.tune), findsOneWidget);

    // The filter sheet also lays out without overflow on a narrow screen.
    await _openFilters(tester);
    expect(find.byType(AppFilterSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('trash screen hides filters for employee on narrow screen', (
    tester,
  ) async {
    _useNarrowViewport(tester);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskTrashScreen(
          user: _employee,
          repository: _TaskRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TaskTrashScreen), findsOneWidget);
    expect(find.text('Deleted Tasks'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    // Employees keep their existing role visibility: no filter access.
    expect(find.byIcon(Icons.tune), findsNothing);
  });

  testWidgets('archive list screen renders without overflow on narrow screen', (
    tester,
  ) async {
    _useNarrowViewport(tester);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveListScreen(
          user: _admin,
          repository: _TaskRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TaskArchiveListScreen), findsOneWidget);
    expect(find.text('Archives'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.tune), findsOneWidget);

    // The filter sheet also lays out without overflow on a narrow screen.
    await _openFilters(tester);
    expect(find.byType(AppFilterSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('archive list screen hides filters for employee on narrow screen', (
    tester,
  ) async {
    _useNarrowViewport(tester);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveListScreen(
          user: _employee,
          repository: _TaskRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(TaskArchiveListScreen), findsOneWidget);
    expect(find.text('Archives'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    // Employees keep their existing role visibility: no filter access.
    expect(find.byIcon(Icons.tune), findsNothing);
  });

  testWidgets('admin sees edit and delete options on their own comment', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(1)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 1,
          comment: 'Admin comment',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 1, name: 'Amina Admin'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Admin comment'), findsOneWidget);
    expect(find.byTooltip('Edit comment'), findsOneWidget);
    expect(find.byTooltip('Delete comment'), findsOneWidget);
  });

  testWidgets('employee sees edit and delete options on their own comment', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 13,
          comment: 'Employee comment',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 13, name: 'Jordan Employee'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Employee comment'), findsOneWidget);
    expect(find.byTooltip('Edit comment'), findsOneWidget);
    expect(find.byTooltip('Delete comment'), findsOneWidget);
  });

  testWidgets('employee does not see edit and delete options on another user comment', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 1,
          comment: 'Admin comment',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 1, name: 'Amina Admin'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Admin comment'), findsOneWidget);
    expect(find.byTooltip('Edit comment'), findsNothing);
    expect(find.byTooltip('Delete comment'), findsNothing);
  });

  testWidgets('editing a comment updates the displayed text', (tester) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 13,
          comment: 'Original comment',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 13, name: 'Jordan Employee'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Original comment'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit comment').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Updated comment');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Updated comment'), findsOneWidget);
    expect(find.text('Original comment'), findsNothing);
    expect(repository.updateCommentCalls, 1);
    expect(repository.lastUpdatedCommentId, 1);
    expect(repository.lastUpdatedCommentText, 'Updated comment');
  });

  testWidgets('deleting a comment removes it from the list', (tester) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      comments: [
        TaskComment(
          id: 1,
          taskId: 42,
          userId: 13,
          comment: 'To be deleted',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskCommentAuthor(id: 13, name: 'Jordan Employee'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('To be deleted'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete comment').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('To be deleted'), findsNothing);
    expect(find.text('No comments yet.'), findsOneWidget);
    expect(repository.deleteCommentCalls, 1);
    expect(repository.lastDeletedCommentId, 1);
  });

  testWidgets('employee filter selection sends assignedTo', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord, _secondEmployeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord, _secondEmployeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // Open the filter sheet, pick employee 13 in the assignedTo dropdown,
    // and commit with Apply.
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<int?> &&
          widget.decoration.labelText == 'Assigned to'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan Employee').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    expect(repository.lastAssignedTo, 13);
    expect(repository.lastOverdue, isNull);
  });

  testWidgets('overdue filter selection sends overdue', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Open the filter sheet, pick 'Overdue', and commit with Apply.
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<bool?> &&
          widget.decoration.labelText == 'Overdue'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Overdue').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    expect(repository.lastOverdue, isTrue);
    expect(repository.lastAssignedTo, isNull);
  });

  testWidgets('changing filters resets page to 1', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Go to page 2 (mock returns lastPage: 2 for page 1)
    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pump();
    await tester.pump();
    expect(repository.lastPage, 2);

    // Change filter through the sheet - should reset to page 1
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<int?> &&
          widget.decoration.labelText == 'Assigned to'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan Employee').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    expect(repository.lastPage, 1);
  });

  testWidgets('page 2 preserves all active filters', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Set filters through the sheet
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<int?> &&
          widget.decoration.labelText == 'Assigned to'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan Employee').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    // Go to page 2
    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastPage, 2);
    expect(repository.lastAssignedTo, 13);
    expect(repository.lastOverdue, isNull);
  });

  testWidgets('clearing filters restores unfiltered results', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Set filter through the sheet
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<int?> &&
          widget.decoration.labelText == 'Assigned to'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan Employee').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);
    expect(repository.lastAssignedTo, 13);

    // Clear all filters
    await tester.tap(find.text('Clear all').last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastAssignedTo, isNull);
    expect(repository.lastOverdue, isNull);
    expect(repository.lastPage, 1);
  });

  testWidgets('filter loading and error states', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
      shouldFail: true,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Task service unavailable.'), findsOneWidget);

    // Retry succeeds
    await tester.tap(find.text('Try again').last);
    await tester.pump();
    await tester.pump();
    expect(find.text('Prepare release'), findsOneWidget);
  });

  testWidgets('sort field selection sends sortBy', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // Open the sheet, select the sortBy field 'Title', and commit with Apply.
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Sort by'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    expect(repository.lastSortBy, 'title');
    expect(repository.lastSortDirection, 'asc'); // defaults to asc when sort field selected
  });

  testWidgets('sort direction selection sends sortDirection', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // In the sheet, select a sort field first
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Sort by'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title').last);
    await tester.pumpAndSettle();

    // Now change direction to descending
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Direction'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Descending').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    expect(repository.lastSortBy, 'title');
    expect(repository.lastSortDirection, 'desc');
  });

  testWidgets('changing sorting resets page to 1', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // Go to page 2
    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pump();
    await tester.pump();
    expect(repository.lastPage, 2);

    // Change sort field through the sheet - should reset to page 1
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Sort by'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    expect(repository.lastPage, 1);
  });

  testWidgets('page 2 preserves sorting and filters', (tester) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    // Set sort through the sheet
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Sort by'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    // Go to page 2
    await tester.tap(find.byIcon(Icons.chevron_right).last);
    await tester.pump();
    await tester.pump();

    expect(repository.lastPage, 2);
    expect(repository.lastSortBy, 'title');
  });

  testWidgets('filter button opens an organized bottom sheet with existing options', (
    tester,
  ) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {1: [_pendingTask]},
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // The crowded inline filters are gone from the screen itself.
    expect(find.byIcon(Icons.tune), findsOneWidget);
    expect(find.byType(DropdownButtonFormField<TaskStatus?>), findsNothing);

    // Tapping the button opens the organized bottom sheet.
    await _openFilters(tester);
    expect(find.byType(AppFilterSheet), findsOneWidget);
    expect(find.text('Status & priority'), findsOneWidget);
    expect(find.text('Assignment & due dates'), findsOneWidget);
    expect(find.text('Sorting'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Apply filters'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Clear filters'), findsOneWidget);

    // Every existing filter option is still available.
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<TaskStatus?> &&
          widget.decoration.labelText == 'Status'),
    );
    await tester.pumpAndSettle();
    // The closed dropdown and the open menu both show the default label,
    // so match the menu entry (rendered last in the overlay).
    expect(find.text('All statuses').last, findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('In progress'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('filter button shows the number of active filters', (
    tester,
  ) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {1: [_pendingTask]},
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // No active filters -> no badge.
    expect(find.byType(Badge), findsNothing);

    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<TaskStatus?> &&
          widget.decoration.labelText == 'Status'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('In progress'));
    await tester.pumpAndSettle();
    await _applyFilters(tester);
    expect(find.byType(Badge), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<TaskPriority?> &&
          widget.decoration.labelText == 'Priority'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('High'));
    await tester.pumpAndSettle();
    await _applyFilters(tester);
    expect(find.byType(Badge), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('reset restores the original default filter state', (
    tester,
  ) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {1: [_pendingTask]},
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Apply a non-default filter first.
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<TaskStatus?> &&
          widget.decoration.labelText == 'Status'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('In progress'));
    await tester.pumpAndSettle();
    await _applyFilters(tester);
    expect(repository.lastStatus, TaskStatus.inProgress);
    expect(find.byType(Badge), findsOneWidget);

    // Reopen, reset, and apply: the exact default state is restored.
    await _openFilters(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Clear filters'));
    await tester.pumpAndSettle();
    await _applyFilters(tester);
    expect(repository.lastStatus, isNull);
    expect(repository.lastPriority, isNull);
    expect(repository.lastAssignedTo, isNull);
    expect(repository.lastOverdue, isNull);
    expect(repository.lastSortBy, isNull);
    expect(repository.lastSortDirection, isNull);
    expect(find.byType(Badge), findsNothing);
  });

  testWidgets('applying unchanged filters sends no duplicate request and preserves search', (
    tester,
  ) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {1: [_pendingTask]},
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.enterText(find.byType(TextField).first, 'quarterly');
    await tester.pump();
    await tester.pump();
    expect(repository.lastSearch, 'quarterly');
    final callsAfterSearch = repository.callCount;

    // Opening the sheet and applying without any change keeps the search
    // text intact and avoids a duplicate request.
    await _openFilters(tester);
    await _applyFilters(tester);
    expect(repository.callCount, callsAfterSearch);
    expect(find.widgetWithText(TextField, 'quarterly'), findsOneWidget);
    expect(repository.lastSearch, 'quarterly');
    expect(tester.takeException(), isNull);
  });

  testWidgets('trash filter sheet applies filters client-side like before', (
    tester,
  ) async {
    final repository = _TaskRepository(
      trashedTasks: [
        _pendingTask,
        _buildTask(id: 44, title: 'Finished work', status: TaskStatus.completed),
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

    expect(find.text('Prepare release'), findsOneWidget);
    expect(find.text('Finished work'), findsOneWidget);

    await _openFilters(tester);
    expect(find.text('Status & priority'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<TaskStatus?> &&
          widget.decoration.labelText == 'Status'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    expect(find.text('Finished work'), findsOneWidget);
    expect(find.text('Prepare release'), findsNothing);
    // Trash filters stay client-side: applying them sends no new request.
    expect(repository.trashedLoadCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('archive filter sheet keeps existing options and role visibility', (
    tester,
  ) async {
    final repository = _TaskRepository(
      archives: [
        _buildArchive(id: 1, title: 'Old report', priority: 'high'),
        _buildArchive(id: 2, title: 'Old draft', priority: 'low'),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveListScreen(
          user: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Old report'), findsOneWidget);
    expect(find.text('Old draft'), findsOneWidget);
    expect(find.byIcon(Icons.tune), findsOneWidget);

    await _openFilters(tester);
    expect(find.byType(AppFilterSheet), findsOneWidget);
    expect(find.text('Status & priority'), findsOneWidget);
    expect(find.text('Department'), findsWidgets);

    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<String?> &&
          widget.decoration.labelText == 'Priority'),
    );
    await tester.pumpAndSettle();
    // The closed dropdown and the open menu both show the default label,
    // so match the menu entry (rendered last in the overlay).
    expect(find.text('All priorities').last, findsOneWidget);
    expect(find.text('high'), findsOneWidget);
    await tester.tap(find.text('high'));
    await tester.pumpAndSettle();
    await _applyFilters(tester);

    expect(find.text('Old report'), findsOneWidget);
    expect(find.text('Old draft'), findsNothing);
    // Archive filters stay client-side: applying them sends no new request.
    expect(repository.archivesLoadCalls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filter sheet renders with RTL alignment in the Arabic locale', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizationConfig.delegates,
        home: TaskListScreen(
          user: _admin,
          repository: _TaskRepository(),
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await _openFilters(tester);
    expect(find.byType(AppFilterSheet), findsOneWidget);
    expect(
      tester
          .widget<Directionality>(find.byType(Directionality).first)
          .textDirection,
      TextDirection.rtl,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('task list pull-to-refresh reloads data and preserves search and filters', (
    tester,
  ) async {
    // The fixture matches the applied search + status so the client-side
    // filter keeps the task visible in the content branch.
    final matchingTask = _buildTask(
      id: 45,
      title: 'Quarterly report',
      status: TaskStatus.inProgress,
    );
    final repository = _FilterCaptureTaskRepository(
      pages: {1: [matchingTask]},
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.callCount, 1);
    expect(find.text('Quarterly report'), findsOneWidget);

    // Establish search + filter state that must survive a refresh.
    await tester.enterText(find.byType(TextField).first, 'quarterly');
    await tester.pumpAndSettle();
    await _openFilters(tester);
    await tester.tap(
      find.byWidgetPredicate((widget) =>
          widget is DropdownButtonFormField<TaskStatus?> &&
          widget.decoration.labelText == 'Status'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('In progress').last);
    await tester.pumpAndSettle();
    await _applyFilters(tester);
    expect(repository.lastStatus, TaskStatus.inProgress);
    final callsBeforeRefresh = repository.callCount;

    // Pull down on the (short, single-item) list.
    await tester.fling(find.byType(ListView).first, const Offset(0, 320), 1000);
    await tester.pumpAndSettle();

    // Exactly one reload through the existing loader: no duplicate requests,
    // no state loss, no exceptions, and the AppBar refresh action is kept.
    expect(repository.callCount, callsBeforeRefresh + 1);
    expect(repository.lastSearch, 'quarterly');
    expect(repository.lastStatus, TaskStatus.inProgress);
    expect(find.widgetWithText(TextField, 'quarterly'), findsOneWidget);
    expect(find.text('Quarterly report'), findsOneWidget);
    expect(find.byTooltip('Refresh tasks'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('task list supports pull-to-refresh when the list is empty', (
    tester,
  ) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {1: []},
      employees: const [],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.callCount, 1);
    expect(find.text('No tasks found'), findsOneWidget);

    // The empty state is not a ListView; it exposes its own scroll surface.
    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 320),
      1000,
    );
    await tester.pumpAndSettle();

    expect(repository.callCount, 2);
    expect(find.text('No tasks found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('task list refresh failure uses the existing error handling', (
    tester,
  ) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {1: [_pendingTask]},
      employees: const [],
      failFromCall: 2,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.callCount, 1);
    expect(find.text('Prepare release'), findsOneWidget);

    await tester.fling(find.byType(ListView).first, const Offset(0, 320), 1000);
    await tester.pumpAndSettle();

    // The failed refresh is surfaced through the existing inline error, there
    // is no false success, and no automatic duplicate retry loop fires.
    expect(repository.callCount, 2);
    expect(find.text('Task service unavailable.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deleted tasks pull-to-refresh reloads and drops the refresh menu', (
    tester,
  ) async {
    final repository = _TaskRepository(trashedTasks: [_pendingTask]);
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
    expect(repository.trashedLoadCalls, 1);
    expect(find.text('Prepare release'), findsOneWidget);
    // The refresh-only overflow menu is gone now that pull-to-refresh exists.
    expect(find.byIcon(Icons.more_vert), findsNothing);

    // Single-item (short) content still supports the gesture.
    await tester.fling(find.byType(ListView).first, const Offset(0, 320), 1000);
    await tester.pumpAndSettle();

    expect(repository.trashedLoadCalls, 2);
    expect(find.text('Prepare release'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('deleted tasks support pull-to-refresh when empty', (tester) async {
    final repository = _TaskRepository();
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
    expect(repository.trashedLoadCalls, 1);
    expect(find.byIcon(Icons.tune), findsOneWidget);

    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 320),
      1000,
    );
    await tester.pumpAndSettle();

    expect(repository.trashedLoadCalls, 2);
    expect(find.byIcon(Icons.tune), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('archives pull-to-refresh reloads and drops the refresh menu', (
    tester,
  ) async {
    final repository = _TaskRepository(
      archives: [_buildArchive(id: 1, title: 'Old report')],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveListScreen(
          user: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.archivesLoadCalls, 1);
    expect(find.text('Old report'), findsOneWidget);
    expect(find.byIcon(Icons.more_vert), findsNothing);

    await tester.fling(find.byType(ListView).first, const Offset(0, 320), 1000);
    await tester.pumpAndSettle();

    expect(repository.archivesLoadCalls, 2);
    expect(find.text('Old report'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('archives support pull-to-refresh when empty', (tester) async {
    final repository = _TaskRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskArchiveListScreen(
          user: _admin,
          repository: repository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.archivesLoadCalls, 1);

    await tester.fling(
      find.byType(SingleChildScrollView).first,
      const Offset(0, 320),
      1000,
    );
    await tester.pumpAndSettle();

    expect(repository.archivesLoadCalls, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('task details pull-to-refresh reloads through the existing loader', (
    tester,
  ) async {
    final repository = _TaskRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.getTaskCalls, 1);
    expect(find.text('Prepare release'), findsOneWidget);

    await tester.fling(find.byType(ListView).first, const Offset(0, 320), 1000);
    await tester.pumpAndSettle();

    expect(repository.getTaskCalls, 2);
    expect(find.text('Prepare release'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('task form renders and submits without layout errors', (
    tester,
  ) async {
    final repository = _TaskRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskFormScreen(
          user: _manager,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Verify the form renders without layout errors
    expect(find.byType(TaskFormScreen), findsOneWidget);
    expect(find.descendant(
      of: find.byType(FilledButton),
      matching: find.text('Create task'),
    ), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(2));

    // Fill in the form
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Test task title',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Test task description',
    );
    await tester.pump();
    await tester.pump();

    // Tap save (scroll the button into view first on small screens)
    final saveButton = find.descendant(
      of: find.byType(FilledButton),
      matching: find.text('Create task'),
    );
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pump();
    await tester.pump();

    // Verify the repository received the createTask call
    expect(repository.createTaskCalls, 1);
    expect(repository.lastCreatedTitle, 'Test task title');
    expect(repository.lastCreatedDescription, 'Test task description');
    expect(repository.lastCreatedPriority, TaskPriority.medium);
  });

  testWidgets(
    'creating a task returns to the list and shows it without exceptions',
    (tester) async {
      final repository = _CreateFlowTaskRepository();
      await tester.pumpWidget(
        localizedMaterialApp(
          home: TaskListScreen(
            user: _manager,
            repository: repository,
            userManagementRepository: _UserRepository(),
            onLogout: () async {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      // The list starts empty because the task does not exist yet.
      expect(find.byType(TaskListScreen), findsOneWidget);
      expect(find.text('Prepare release'), findsNothing);

      // Open the create form from the app bar.
      await tester.tap(find.byTooltip('Create task'));
      await tester.pumpAndSettle();
      expect(find.byType(TaskFormScreen), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Jjvj');
      await tester.enterText(find.byType(TextFormField).at(1), 'Nvjv');
      await tester.pump();

      final saveButton = find.descendant(
        of: find.byType(FilledButton),
        matching: find.text('Create task'),
      );
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // Back on the list: the form is gone and the created task is visible.
      expect(find.byType(TaskFormScreen), findsNothing);
      expect(repository.createTaskCalls, 1);
      expect(repository.lastCreatedTitle, 'Jjvj');
      expect(find.text('Prepare release'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow width lays out the task filters without layout exceptions',
    (tester) async {
      // Mirror the TECNO KG8 (360 logical px wide). On the device the
      // narrow-branch filters Column received an unbounded height and its
      // Expanded children aborted the layout pass (flex.dart:1316).
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        localizedMaterialApp(
          home: TaskListScreen(
            user: _manager,
            repository: _TaskRepository(),
            userManagementRepository: _UserRepository(),
            onLogout: () async {},
          ),
        ),
      );
      await tester.pump();
      await tester.pump();

      expect(find.byType(TaskListScreen), findsOneWidget);
      expect(tester.takeException(), isNull);

      // The filters now live in the bottom sheet: open it and verify the
      // controls lay out on a narrow screen without exceptions as well.
      await _openFilters(tester);
      expect(find.byType(AppFilterSheet), findsOneWidget);
      expect(
        find.byType(DropdownButtonFormField<TaskStatus?>),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('image attachments render a thumbnail while documents keep the file row', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      attachments: [_jpegAttachment, _attachment],
      downloadPath: _jpegFilePath,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    // Regression: before the fix an image attachment only rendered a generic
    // file icon, so no Image widget existed anywhere inside the screen.
    expect(
      find.descendant(
        of: find.byType(TaskDetailsScreen),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    // The document attachment must keep its generic file row and download action.
    expect(find.byIcon(Icons.insert_drive_file_outlined), findsOneWidget);
    expect(find.byTooltip('Download and open release.pdf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PNG image attachment renders a thumbnail', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      attachments: [_pngAttachment],
      downloadPath: _pngFilePath,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(TaskDetailsScreen),
        matching: find.byType(Image),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('non-image HTML response is rejected and keeps the file row', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      attachments: [_htmlAttachment],
      downloadPath: _htmlFilePath,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    // The HTML response is not a valid image, so no Image widget is rendered
    // and the attachment keeps its generic file row with a download action.
    expect(
      find.descendant(
        of: find.byType(TaskDetailsScreen),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
    expect(find.byIcon(Icons.insert_drive_file_outlined), findsOneWidget);
    expect(find.byTooltip('Download and open error.html'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty image file is rejected and keeps the file row', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      attachments: [_emptyAttachment],
      downloadPath: _emptyFilePath,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(TaskDetailsScreen),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
    expect(find.byIcon(Icons.insert_drive_file_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('valid JPEG bytes decode with Flutter image decoder', (
    tester,
  ) async {
    final bytes = File(_jpegFilePath).readAsBytesSync();
    ui.Codec? codec;
    try {
      codec = await ui.instantiateImageCodec(bytes);
    } finally {
      codec?.dispose();
    }
    expect(codec, isNotNull);
  });

  testWidgets('valid PNG bytes decode with Flutter image decoder', (
    tester,
  ) async {
    final bytes = File(_pngFilePath).readAsBytesSync();
    ui.Codec? codec;
    try {
      codec = await ui.instantiateImageCodec(bytes);
    } finally {
      codec?.dispose();
    }
    expect(codec, isNotNull);
  });

  testWidgets('truncated JPEG (valid magic bytes, corrupt payload) is rejected', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      attachments: [_truncatedJpegAttachment],
      downloadPath: _truncatedJpegFilePath,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    // Valid magic bytes but truncated payload: decode fails, no Image widget.
    expect(
      find.descendant(
        of: find.byType(TaskDetailsScreen),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
    expect(find.byIcon(Icons.insert_drive_file_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RIFF-only file (not WebP) is rejected by WebP signature check', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      attachments: [_riffOnlyAttachment],
      downloadPath: _riffOnlyFilePath,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    // RIFF header without WEBP marker: not a valid WebP, no Image widget.
    expect(
      find.descendant(
        of: find.byType(TaskDetailsScreen),
        matching: find.byType(Image),
      ),
      findsNothing,
    );
    expect(find.byIcon(Icons.insert_drive_file_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping an image attachment opens the in-app full-screen viewer', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      attachments: [_jpegAttachment],
      downloadPath: _jpegFilePath,
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    await tester.tap(find.text('photo.jpg'));
    await tester.pumpAndSettle();

    // Regression: before the fix images were handed to the external Android
    // viewer (OpenFilex) and no in-app viewer existed.
    expect(
      find.byKey(const Key('task-attachment-image-viewer')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('PDF attachment download and open path remains unchanged', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      attachments: [_attachment],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    // PDF keeps the generic file row and download action (OpenFilex path).
    expect(find.byIcon(Icons.insert_drive_file_outlined), findsOneWidget);
    expect(find.byTooltip('Download and open release.pdf'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('departmentTotalsCompletion is translated and fromEnglishSource resolves it', () {
    final en = AppLocalizationsEn();
    final ar = AppLocalizationsAr();
    expect(en.departmentTotalsCompletion, 'Department totals and completion');
    expect(ar.departmentTotalsCompletion, isNot('Department totals and completion'));
    expect(
      en.fromEnglishSource('Department totals and completion'),
      'Department totals and completion',
    );
    expect(
      ar.fromEnglishSource('Department totals and completion'),
      isNot('Department totals and completion'),
    );
  });

  test('pagination previous and next labels are localized; retry is distinct', () {
    final en = AppLocalizationsEn();
    final ar = AppLocalizationsAr();
    expect(en.previous, 'Previous');
    expect(ar.previous, 'السابق');
    expect(en.next, 'Next');
    expect(ar.next, 'التالي');
    expect(en.retry, 'Retry');
    expect(en.previous, isNot(en.retry));
    expect(en.next, isNot(en.retry));
  });

  testWidgets('commented history item renders the localized comment-added label', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      history: [
        TaskHistoryEntry(
          id: 1,
          taskId: 42,
          action: 'commented',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskPerson(id: 13, name: 'Jordan Employee'),
        ),
      ],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Comment added'), findsOneWidget);
  });

  testWidgets('commented history item renders the Arabic comment-added label', (
    tester,
  ) async {
    _useTallViewport(tester);
    final repository = _TaskRepository(
      task: _buildTask(assignments: [_assignmentFor(13)]),
      history: [
        TaskHistoryEntry(
          id: 1,
          taskId: 42,
          action: 'commented',
          createdAt: DateTime.utc(2026, 4, 15, 9),
          user: const TaskPerson(id: 13, name: 'Jordan Employee'),
        ),
      ],
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizationConfig.delegates,
        home: TaskDetailsScreen(
          taskId: 42,
          user: _employee,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('تمت إضافة تعليق'), findsOneWidget);
  });

  testWidgets('pagination controls show Previous and Next tooltips, not Retry', (
    tester,
  ) async {
    final repository = _FilterCaptureTaskRepository(
      pages: {
        1: [_pendingTask],
        2: [],
      },
      employees: [_employeeRecord],
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _admin,
          repository: repository,
          userManagementRepository: _UserRepository(users: [_employeeRecord]),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byTooltip('Previous'), findsOneWidget);
    expect(find.byTooltip('Next'), findsOneWidget);
    expect(find.byTooltip('Retry'), findsNothing);
  });

  testWidgets('task form rejects an empty title with a field error beside the field', (
    tester,
  ) async {
    final repository = _TaskRepository();
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskFormScreen(
          user: _manager,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final createButton = find.widgetWithText(FilledButton, 'Create task');
    await tester.ensureVisible(createButton);
    await tester.pumpAndSettle();
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.text('Enter a task title.'), findsOneWidget);
    expect(find.text('Enter a task description.'), findsOneWidget);
    expect(repository.createTaskCalls, 0);
  });

  testWidgets('task form displays multiple server field errors beside their fields', (
    tester,
  ) async {
    final repository = _TaskRepository(
      createTaskError: ApiException(
        'Please check the information you entered.',
        statusCode: 422,
        fieldErrors: {
          'title': ['The title field is required.'],
          'description': ['The description field is required.'],
        },
      ),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskFormScreen(
          user: _manager,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'A valid title');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'A valid description',
    );
    await tester.pump();
    await tester.pump();

    final createButton = find.widgetWithText(FilledButton, 'Create task');
    await tester.ensureVisible(createButton);
    await tester.pumpAndSettle();
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.text('The title field is required.'), findsOneWidget);
    expect(find.text('The description field is required.'), findsOneWidget);
    expect(repository.createTaskCalls, 1);
  });

  testWidgets('task form shows a localized fallback for an unknown server error', (
    tester,
  ) async {
    final repository = _TaskRepository(
      createTaskError: ApiException(
        'Please check the information you entered.',
        statusCode: 422,
        fieldErrors: const {},
      ),
    );
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskFormScreen(
          user: _manager,
          repository: repository,
          userManagementRepository: _UserRepository(),
          onLogout: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'A valid title');
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'A valid description',
    );
    await tester.pump();
    await tester.pump();

    final createButton = find.widgetWithText(FilledButton, 'Create task');
    await tester.ensureVisible(createButton);
    await tester.pumpAndSettle();
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.text('Please check the information you entered.'), findsOneWidget);
    expect(repository.createTaskCalls, 1);
  });

  testWidgets('employee task list does not request the user list', (
    tester,
  ) async {
    final userRepository = _ThrowingGetUsersRepository();
    final repository = _TaskRepository(tasks: [_pendingTask]);
    await tester.pumpWidget(
      localizedMaterialApp(
        home: TaskListScreen(
          user: _employee,
          repository: repository,
          userManagementRepository: userRepository,
          onLogout: () async {},
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Prepare release'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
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

/// Repository that starts with an empty page and returns the created task on
/// the next load, mirroring the real create -> pop -> reload flow.
class _CreateFlowTaskRepository extends _TaskRepository {
  _CreateFlowTaskRepository() : super();

  bool _created = false;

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
  }) async {
    return TaskPage(
      tasks: _created ? [_pendingTask] : const [],
      currentPage: page,
      lastPage: 1,
      perPage: perPage,
      total: _created ? 1 : 0,
    );
  }

  @override
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  }) async {
    createTaskCalls++;
    lastCreatedTitle = title;
    lastCreatedDescription = description;
    lastCreatedPriority = priority;
    lastCreatedDueDate = dueDate;
    lastCreatedDepartmentId = departmentId;
    _created = true;
    return _pendingTask;
  }
}

void _useTallViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void _useNarrowViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Opens the shared filter bottom sheet from a screen's filter button.
Future<void> _openFilters(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.tune));
  await tester.pumpAndSettle();
}

/// Taps the filter sheet's Apply action and lets the screen settle.
Future<void> _applyFilters(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Apply filters'));
  await tester.pump();
  await tester.pump();
}

const _admin = AuthUser(
  id: 1,
  name: 'Amina Admin',
  email: 'admin@example.test',
  role: AppRole.admin,
  department: null,
);

const _employee = AuthUser(
  id: 13,
  name: 'Jordan Employee',
  email: 'employee@example.test',
  role: AppRole.employee,
  department: DepartmentProfile(id: 7, name: 'Engineering'),
);

const _manager = AuthUser(
  id: 2,
  name: 'Engineering Manager',
  email: 'manager@example.test',
  role: AppRole.departmentManager,
  department: DepartmentProfile(id: 7, name: 'Engineering'),
);

const _pendingTask = ManagedTask(
  id: 42,
  title: 'Prepare release',
  description: 'Finish the release checklist.',
  status: TaskStatus.pending,
  priority: TaskPriority.medium,
  dueDate: null,
  createdBy: 1,
  departmentId: 7,
  creator: TaskPerson(id: 1, name: 'Amina Admin'),
  department: TaskDepartment(id: 7, name: 'Engineering'),
  createdAt: null,
);

TaskAssignment _assignmentFor(int id) => TaskAssignment(
  id: id,
  userId: id,
  isResponsible: true,
  user: TaskPerson(
    id: id,
    name: id == 13 ? 'Jordan Employee' : 'Morgan Employee',
    email: 'employee$id@example.test',
  ),
);

ManagedTask _buildTask({
  int id = 42,
  String title = 'Prepare release',
  TaskStatus status = TaskStatus.pending,
  TaskPriority priority = TaskPriority.medium,
  List<TaskAssignment> assignments = const [],
}) {
  return ManagedTask(
    id: id,
    title: title,
    description: 'Finish the release checklist.',
    status: status,
    priority: priority,
    createdBy: 1,
    departmentId: 7,
    creator: const TaskPerson(id: 1, name: 'Amina Admin'),
    department: const TaskDepartment(id: 7, name: 'Engineering'),
    assignments: assignments,
  );
}

Archive _buildArchive({
  required int id,
  required String title,
  String status = 'completed',
  String priority = 'medium',
  int? sourceDepartmentId,
}) => Archive(
  id: id,
  sourceTaskId: id,
  title: title,
  description: 'Archived task $id',
  status: status,
  priority: priority,
  dueDate: null,
  sourceCreatedBy: 1,
  creatorName: 'Amina Admin',
  sourceDepartmentId: sourceDepartmentId,
  departmentName: 'Engineering',
  taskCreatedAt: null,
  taskUpdatedAt: null,
  taskDeletedAt: null,
  archiverUserId: 1,
  archiverName: 'Amina Admin',
  archiverRole: 'admin',
  archivedAt: DateTime.utc(2026, 4, 15),
  history: const [],
  assignments: const [],
  comments: const [],
  attachments: const [],
);

const _employeeRecord = ManagedUser(
  id: 13,
  name: 'Jordan Employee',
  email: 'employee@example.test',
  status: UserStatus.active,
  roleId: 3,
  roleName: 'employee',
  departmentId: 7,
  departmentName: 'Engineering',
);

const _secondEmployeeRecord = ManagedUser(
  id: 14,
  name: 'Morgan Employee',
  email: 'morgan@example.test',
  status: UserStatus.active,
  roleId: 3,
  roleName: 'employee',
  departmentId: 8,
  departmentName: 'Finance',
);

const _attachment = TaskAttachment(
  id: 5,
  taskId: 42,
  uploadedBy: 1,
  fileName: 'release.pdf',
  mimeType: 'application/pdf',
  fileSize: 1024,
  uploader: TaskAttachmentUploader(id: 1, name: 'Amina Admin'),
);

/// Minimal valid JPEG (SOI marker FF D8 FF ...).
const _jpegBase64 =
    '/9j/4AAQSkZJRgABAQEASABIAAD/2wBDAAgGBgcGBQgHBwcJCQgKDBQNDAsLDBkSEw8UHRofHh0a'
    'HBwgJC4nICIsIxwcKDcpLDAxNDQ0Hyc5PTgyPC4zNDL/wAALCAABAAEBAREA/8QAFAABAAAAAAAA'
    'AAAAAAAAAAAACf/EABQQAQAAAAAAAAAAAAAAAAAAAAD/2gAIAQEAAD8AKp//2Q==';

/// Minimal valid PNG (PNG signature 89 50 4E 47 ...).
const _pngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/l3sA'
    'AAAASUVORK5CYII=';

const _htmlContent = '<html><body><h1>Error</h1></body></html>';

/// Runtime fixtures whose [fileSize] matches the real temp files created in
/// [setUpAll]. Non-const because the byte length is only known at runtime.
late TaskAttachment _jpegAttachment;
late TaskAttachment _pngAttachment;
late TaskAttachment _htmlAttachment;
late TaskAttachment _emptyAttachment;
late TaskAttachment _truncatedJpegAttachment;
late TaskAttachment _riffOnlyAttachment;

/// Paths to real temp files created in [setUpAll].
late String _jpegFilePath;
late String _pngFilePath;
late String _htmlFilePath;
late String _emptyFilePath;
late String _truncatedJpegFilePath;
late String _riffOnlyFilePath;

Directory? _tempDir;

class _UserRepository implements UserManagementRepository {
  _UserRepository({this.users = const []});

  final List<ManagedUser> users;

  @override
  Future<List<ManagedUser>> getUsers() async => users;

  @override
  Future<ManagedUser> getUser(int id) => throw UnimplementedError();

  @override
  Future<List<UserRoleOption>> getRoles() => throw UnimplementedError();

  @override
  Future<List<UserDepartmentOption>> getDepartments() async => const [
    UserDepartmentOption(id: 7, name: 'Engineering'),
    UserDepartmentOption(id: 8, name: 'Finance'),
  ];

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

class _TaskRepository implements TaskManagementRepository {
  _TaskRepository({
    this.tasks = const [],
    ManagedTask? task,
    this.failures = 0,
    List<TaskComment> comments = const [],
    List<TaskHistoryEntry> history = const [],
    this.attachments = const [],
    this.trashedTasks = const [],
    this.archives = const [],
    this.commentFailures = 0,
    this.attachmentFailures = 0,
    this.collaborationError,
    this.pendingComment,
    this.downloadPath,
    this.createTaskError,
  }) : task = task ?? (tasks.isEmpty ? _pendingTask : tasks.first),
       comments = List.of(comments),
       history = List.of(history);

  final List<ManagedTask> tasks;
  final ManagedTask task;
  final int failures;
  final List<TaskComment> comments;
  final List<TaskHistoryEntry> history;
  final List<TaskAttachment> attachments;
  final List<ManagedTask> trashedTasks;
  final List<Archive> archives;
  int commentFailures;
  int attachmentFailures;
  final ApiException? collaborationError;
  final Completer<TaskComment>? pendingComment;
  /// Override the path returned by [downloadAttachment] so tests can point at
  /// a real local file with actual image bytes.
  final String? downloadPath;
  /// When set, [createTask] throws this error, simulating a Laravel 422
  /// validation response with structured field errors.
  final ApiException? createTaskError;
  int _loadCalls = 0;
  int addCommentCalls = 0;
  String? lastComment;
  TaskStatus? updatedStatus;
  List<int>? assignedUserIds;
  int? responsibleUserId;
  int updateCommentCalls = 0;
  int deleteCommentCalls = 0;
  int? lastUpdatedCommentId;
  String? lastUpdatedCommentText;
  int? lastDeletedCommentId;
  int removeUserCalls = 0;
  int? lastRemovedTaskId;
  int? lastRemovedUserId;
  int createTaskCalls = 0;
  int getTaskCalls = 0;
  int trashedLoadCalls = 0;
  int archivesLoadCalls = 0;
  String? lastCreatedTitle;
  String? lastCreatedDescription;
  TaskPriority? lastCreatedPriority;
  DateTime? lastCreatedDueDate;
  int? lastCreatedDepartmentId;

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
  }) async {
    if (_loadCalls++ < failures) {
      throw const ApiException('Task service unavailable.', statusCode: 500);
    }
    return TaskPage(
      tasks: tasks,
      currentPage: page,
      lastPage: 1,
      perPage: perPage,
      total: tasks.length,
    );
  }

  @override
  Future<ManagedTask> getTask(int id) async {
    getTaskCalls++;
    return updatedStatus == null ? task : _withStatus(task, updatedStatus!);
  }

  @override
  Future<List<TaskComment>> getComments(int taskId) async {
    if (collaborationError != null) {
      throw collaborationError!;
    }
    if (commentFailures-- > 0) {
      throw const ApiException('Comments unavailable.', statusCode: 500);
    }
    return comments;
  }

  @override
  Future<TaskComment> addComment({
    required int taskId,
    required String comment,
  }) async {
    addCommentCalls++;
    lastComment = comment;
    final pending = pendingComment;
    if (pending != null) {
      return pending.future;
    }
    final created = TaskComment(
      id: 1,
      taskId: taskId,
      userId: 13,
      comment: comment,
    );
    comments.add(created);
    return created;
  }

  @override
  Future<TaskComment> updateComment({
    required int taskId,
    required int commentId,
    required String comment,
  }) async {
    updateCommentCalls++;
    lastUpdatedCommentId = commentId;
    lastUpdatedCommentText = comment;
    final index = comments.indexWhere((c) => c.id == commentId);
    if (index != -1) {
      final updated = TaskComment(
        id: commentId,
        taskId: taskId,
        userId: comments[index].userId,
        comment: comment,
        createdAt: comments[index].createdAt,
        user: comments[index].user,
      );
      comments[index] = updated;
      return updated;
    }
    final created = TaskComment(
      id: commentId,
      taskId: taskId,
      userId: 13,
      comment: comment,
    );
    comments.add(created);
    return created;
  }

  @override
  Future<void> deleteComment({
    required int taskId,
    required int commentId,
  }) async {
    deleteCommentCalls++;
    lastDeletedCommentId = commentId;
    comments.removeWhere((c) => c.id == commentId);
  }

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) async {
    if (collaborationError != null) {
      throw collaborationError!;
    }
    if (attachmentFailures-- > 0) {
      throw const ApiException('Attachments unavailable.', statusCode: 500);
    }
    return attachments;
  }

  @override
  Future<TaskAttachment> uploadAttachment({
    required int taskId,
    required String filePath,
    required String fileName,
    ProgressCallback? onSendProgress,
  }) async => _attachment;

  @override
  Future<DownloadedTaskAttachment> downloadAttachment({
    required int taskId,
    required TaskAttachment attachment,
    ProgressCallback? onReceiveProgress,
  }) async => DownloadedTaskAttachment(
    path: downloadPath ?? '/private/task-file.pdf',
    fileName: attachment.fileName,
  );

  @override
  Future<List<TaskAssignment>> getAssignments(int taskId) async =>
      task.assignments;

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) async => history;

  @override
  Future<ManagedTask> createTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    required int? departmentId,
  }) async {
    createTaskCalls++;
    lastCreatedTitle = title;
    lastCreatedDescription = description;
    lastCreatedPriority = priority;
    lastCreatedDueDate = dueDate;
    lastCreatedDepartmentId = departmentId;
    if (createTaskError != null) {
      throw createTaskError!;
    }
    return task;
  }

  @override
  Future<ManagedTask> updateTask({
    required int id,
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime? dueDate,
    int? departmentId,
  }) async =>
      task;

  @override
  Future<void> deleteTask(int id) async {}

  @override
  Future<ManagedTask> updateStatus(int id, TaskStatus status) async {
    updatedStatus = status;
    return _withStatus(task, status);
  }

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) async {
    assignedUserIds = userIds;
    this.responsibleUserId = responsibleUserId;
    return [];
  }

  @override
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) async {
    trashedLoadCalls++;
    return trashedTasks;
  }

  @override
  Future<List<ManagedTask>> getUpcomingTasks() async => [];

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) async {
    archivesLoadCalls++;
    return archives;
  }

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> restoreTask(int id) =>
      throw UnimplementedError();

  @override
  Future<void> forceArchiveTask(int id) =>
      throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  }) async {
    removeUserCalls++;
    lastRemovedTaskId = taskId;
    lastRemovedUserId = userId;
    final assignments = List<TaskAssignment>.from(task.assignments);
    assignments.removeWhere((a) => a.userId == userId);
    return assignments;
  }
}

ManagedTask _withStatus(ManagedTask task, TaskStatus status) => ManagedTask(
  id: task.id,
  title: task.title,
  description: task.description,
  status: status,
  priority: task.priority,
  dueDate: task.dueDate,
  createdBy: task.createdBy,
  departmentId: task.departmentId,
  creator: task.creator,
  department: task.department,
  assignments: task.assignments,
);

class _FilterCaptureTaskRepository implements TaskManagementRepository {
  _FilterCaptureTaskRepository({
    required this.pages,
    this.employees = const [],
    this.shouldFail = false,
    this.failFromCall,
  });

  final Map<int, List<ManagedTask>> pages;
  final List<ManagedUser> employees;
  final bool shouldFail;

  /// When set, every call from this number onward fails, letting a test load
  /// successfully first and then fail a pull-to-refresh.
  final int? failFromCall;
  int callCount = 0;
  int? lastPage;
  int? lastPerPage;
  String? lastSearch;
  TaskStatus? lastStatus;
  TaskPriority? lastPriority;
  int? lastAssignedTo;
  bool? lastOverdue;
  String? lastSortBy;
  String? lastSortDirection;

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
  }) async {
    callCount++;
    lastPage = page;
    lastPerPage = perPage;
    lastSearch = search;
    lastStatus = status;
    lastPriority = priority;
    lastAssignedTo = assignedTo;
    lastOverdue = overdue;
    lastSortBy = sortBy;
    lastSortDirection = sortDirection;

    if (shouldFail && callCount == 1) {
      throw const ApiException('Task service unavailable.', statusCode: 500);
    }
    if (failFromCall != null && callCount >= failFromCall!) {
      throw const ApiException('Task service unavailable.', statusCode: 500);
    }

    final tasks = pages[page] ?? [];
    // Return lastPage: 2 when page 1 is requested so next page is available
    final totalPages = pages.length;
    return TaskPage(
      tasks: tasks,
      currentPage: page,
      lastPage: totalPages,
      perPage: perPage,
      total: tasks.length,
    );
  }

  @override
  Future<ManagedTask> getTask(int id) => throw UnimplementedError();

  @override
  Future<List<ManagedTask>> getTrashedTasks({
    String? search,
    TaskStatus? status,
    TaskPriority? priority,
  }) async => [];

  @override
  Future<List<ManagedTask>> getUpcomingTasks() async => [];

  @override
  Future<List<TaskComment>> getComments(int taskId) async => [];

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
  }) async {}

  @override
  Future<List<TaskAttachment>> getAttachments(int taskId) async => [];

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
  Future<List<TaskAssignment>> getAssignments(int taskId) async => [];

  @override
  Future<List<TaskHistoryEntry>> getHistory(int taskId) async => [];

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
  Future<void> deleteTask(int id) async {}

  @override
  Future<ManagedTask> updateStatus(int id, TaskStatus status) async =>
      throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> assignUsers({
    required int taskId,
    required List<int> userIds,
    required int responsibleUserId,
  }) => throw UnimplementedError();

  @override
  Future<List<Archive>> getArchives({
    String? search,
    String? status,
    String? priority,
    int? sourceDepartmentId,
  }) => throw UnimplementedError();

  @override
  Future<ArchiveDetail> getArchiveDetail(int archiveId) =>
      throw UnimplementedError();

  @override
  Future<ManagedTask> restoreTask(int id) => throw UnimplementedError();

  @override
  Future<void> forceArchiveTask(int id) => throw UnimplementedError();

  @override
  Future<List<TaskAssignment>> removeUser({
    required int taskId,
    required int userId,
  }) => throw UnimplementedError();
}
