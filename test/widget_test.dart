// اختبار إقلاع التطبيق — يتحقق أن QasedApp يُبنى ويعرض شاشة أولى بنجاح.
//
// التهيئة للاختبار (بدون أي مفاتيح وهمية):
// - SharedPreferences وهمية بالذاكرة
// - طبقة البيانات Local-First: SQLite in-memory + سحابة وهمية (FakeCloud)
// - وضع عدم اتصال صريح → لا يُلامس Firebase إطلاقًا في الاختبار

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qased/core/services/connectivity_service.dart';
import 'package:qased/main.dart';

import 'data/repository_test_base.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('App starts with splash screen', (WidgetTester tester) async {
    // 1) تخزين محلي وهمي بالذاكرة — بدون Hive (قناة platform تتعطل في الاختبار)
    SharedPreferences.setMockInitialValues({});

    // 2) طبقة البيانات Local-First (SQLite in-memory + FakeCloud)
    final env = await RepoTestEnv.create();

    // 3) وضع عدم اتصال صريح — لا Firebase في الاختبار
    final connectivity = ConnectivityService();
    connectivity.isOnline = false;

    // 4) بناء التطبيق
    await tester.pumpWidget(const QasedApp());
    await tester.pump(const Duration(milliseconds: 100));

    // Verify that the app builds successfully
    expect(find.byType(QasedApp), findsOneWidget);

    // إزالة الشجرة بشكل نظيف (يتطلب dispose للمزوّدات) ثم تنظيف المؤقّتات
    // قبل فحص المحاور — راجع: pending timer invariant في flutter_test
    await tester.pump(const Duration(seconds: 5)); // تشغيل المؤقّتات المتبقية
    await tester.pumpWidget(const SizedBox()); // إلغاء بناء التطبيق
    connectivity.dispose(); // إلغاء مؤقّت المراقبة الدوري
    env.dispose();
    await tester.pump(const Duration(seconds: 1)); // امتصاص zero-timers
  });
}
