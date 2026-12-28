import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/core/theme/app_theme.dart';

void main() {
  testWidgets('app bars resolve the navy enterprise header with light content', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          appBar: AppBar(title: Text('Tasks')),
          body: SizedBox.shrink(),
        ),
      ),
    );

    final context = tester.element(find.byType(AppBar));
    final appBarTheme = AppBarTheme.of(context);
    expect(appBarTheme.backgroundColor, AppTheme.navy);
    expect(appBarTheme.foregroundColor, AppTheme.surface);
    expect(appBarTheme.titleTextStyle?.color, AppTheme.surface);
    expect(appBarTheme.iconTheme?.color, AppTheme.surface);
    expect(appBarTheme.actionsIconTheme?.color, AppTheme.surface);

    // The rendered title inherits the light color from the theme.
    final titleStyle = DefaultTextStyle.of(
      tester.element(find.text('Tasks')),
    ).style;
    expect(titleStyle.color, AppTheme.surface);
  });

  testWidgets('the theme keeps the light cool-gray canvas', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: SizedBox.shrink()),
      ),
    );

    final theme = Theme.of(tester.element(find.byType(Scaffold)));
    expect(theme.scaffoldBackgroundColor, AppTheme.appBackground);
    expect(theme.colorScheme.primary, AppTheme.navy);
  });
}
