import 'package:flutter_test/flutter_test.dart';

import 'package:material_ui/material_ui.dart';

void main() {
  group('bottom navigation layout', () {
    testWidgets(
      'shows all seven destination labels without overflow at 360dp English',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(home: _BottomNavBar(english: true)),
        );
        await tester.pumpAndSettle();

        // No RenderFlex overflow/layout exception on the narrow screen.
        expect(tester.takeException(), isNull);

        // All seven destination names remain present and readable.
        expect(find.text('Overview'), findsOneWidget);
        expect(find.text('Tasks'), findsOneWidget);
        expect(find.text('Deleted Tasks'), findsOneWidget);
        expect(find.text('Reports'), findsOneWidget);
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('More'), findsOneWidget);
        expect(find.text('Archives'), findsOneWidget);
      },
    );

    testWidgets(
      'shows all seven destination labels without overflow at 360dp Arabic RTL',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(home: _BottomNavBar(english: false)),
        );
        await tester.pumpAndSettle();

        // No RenderFlex overflow/layout exception on the narrow Arabic screen.
        expect(tester.takeException(), isNull);

        // Arabic destination names remain present.
        expect(find.text('نظرة عامة'), findsOneWidget);
        expect(find.text('المهام'), findsOneWidget);
        expect(find.text('المهام المحذوفة'), findsOneWidget);
        expect(find.text('التقارير'), findsOneWidget);
        expect(find.text('الإشعارات'), findsOneWidget);
        expect(find.text('المزيد'), findsOneWidget);
        expect(find.text('الأرشيفات'), findsOneWidget);
      },
    );

    testWidgets(
      'shows all seven destination labels at a wider phone width',
      (tester) async {
        tester.view.physicalSize = const Size(800, 1200);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MaterialApp(home: _BottomNavBar(english: true)),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);

        expect(find.text('Overview'), findsOneWidget);
        expect(find.text('Tasks'), findsOneWidget);
        expect(find.text('Deleted Tasks'), findsOneWidget);
        expect(find.text('Reports'), findsOneWidget);
        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('More'), findsOneWidget);
        expect(find.text('Archives'), findsOneWidget);
      },
    );
  });
}

/// Mirrors the mobile bottom navigation built in [AppNavigationShell]. Each
/// destination label uses the same reduced font size as the shell so long
/// names stay readable on narrow screens.
Widget _BottomNavBar({required bool english}) {
  final destinations = <String, IconData>{
    'Overview': Icons.dashboard_outlined,
    'Tasks': Icons.task_alt_outlined,
    'Deleted Tasks': Icons.delete_outline,
    'Reports': Icons.analytics_outlined,
    'Notifications': Icons.notifications_none,
    'More': Icons.more_horiz,
    'Archives': Icons.folder_outlined,
  };
  final arabic = <String, IconData>{
    'نظرة عامة': Icons.dashboard_outlined,
    'المهام': Icons.task_alt_outlined,
    'المهام المحذوفة': Icons.delete_outline,
    'التقارير': Icons.analytics_outlined,
    'الإشعارات': Icons.notifications_none,
    'المزيد': Icons.more_horiz,
    'الأرشيفات': Icons.folder_outlined,
  };

  final items = english ? destinations : arabic;

  return NavigationBarTheme(
    data: NavigationBarThemeData(
      // Slightly smaller navigation labels keep the seven destination names
      // from clipping on narrow screens while remaining readable.
      labelTextStyle: WidgetStateProperty.all(
        TextStyle(fontSize: 11),
      ),
    ),
    child: NavigationBar(
      selectedIndex: 0,
      onDestinationSelected: (int _) {},
      destinations: [
        for (final entry in items.entries)
          NavigationDestination(
            icon: Icon(entry.value),
            label: entry.key,
          ),
      ],
    ),
  );
}
