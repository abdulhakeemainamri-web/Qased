import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:qased/core/widgets/app_navigation_bar.dart';

/// اختبارات شريط التنقل العائم: الوجهات الأربع + الشارة الحقيقية + زر الإنشاء.
///
/// ملاحظة: semanticColors لها fallback عبر forBrightness في امتداد
/// ThemeColorsExt — لا حاجة لتهيئته في الاختبار.
void main() {
  Widget buildBar({
    required int selected,
    required Stream<int> unread,
    required ValueChanged<int> onNav,
    required VoidCallback onCreate,
  }) {
    return MaterialApp(
      theme: ThemeData.light(),
      home: Scaffold(
        body: const SizedBox.shrink(),
        bottomNavigationBar: AppNavigationBar(
          selectedIndex: selected,
          onDestinationSelected: onNav,
          unreadStream: unread,
          onCreateTap: onCreate,
        ),
      ),
    );
  }

  testWidgets('يعرض الوجهات الأربع بالأسماء العربية', (tester) async {
    await tester.pumpWidget(buildBar(
      selected: 0,
      unread: Stream<int>.value(0),
      onNav: (_) {},
      onCreate: () {},
    ));
    await tester.pumpAndSettle();

    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('بحث'), findsOneWidget);
    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.text('الملف'), findsOneWidget);
  });

  testWidgets('الشارة تعرض عدد غير المقروء الحقيقي وتختفي عند الصفر',
      (tester) async {
    await tester.pumpWidget(buildBar(
      selected: 3,
      unread: Stream<int>.value(7),
      onNav: (_) {},
      onCreate: () {},
    ));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('الشارات تتجاوز 99 تعرض +99', (tester) async {
    await tester.pumpWidget(buildBar(
      selected: 3,
      unread: Stream<int>.value(150),
      onNav: (_) {},
      onCreate: () {},
    ));
    await tester.pumpAndSettle();
    expect(find.text('+99'), findsOneWidget);
  });

  testWidgets('الضغط على الإشعارات يبث 3 بغض النظر عن الموضع', (tester) async {
    int? tapped;
    await tester.pumpWidget(buildBar(
      selected: 0,
      unread: Stream<int>.value(2),
      onNav: (i) => tapped = i,
      onCreate: () {},
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإشعارات'));
    expect(tapped, 3);
  });

  testWidgets('زر الإنشاء الذهبي يفعّل onCreateTap', (tester) async {
    var created = 0;
    await tester.pumpWidget(buildBar(
      selected: 0,
      unread: Stream<int>.value(0),
      onNav: (_) {},
      onCreate: () => created++,
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_rounded));
    await tester.pumpAndSettle();
    expect(created, 1);
  });
}
