import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dua_reminder/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen loads and bottom navigation opens tasbih', (tester) async {
    await tester.pumpWidget(const DuaReminderApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(find.text('দোয়া রিমাইন্ডার'), findsOneWidget);
    expect(find.text('আজকের আমল'), findsOneWidget);

    await tester.tap(find.text('তাসবিহ').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(find.text('ডিজিটাল তাসবিহ'), findsOneWidget);
    expect(find.text('সুবহানাল্লাহ'), findsNWidgets(2));
  });

  testWidgets('dark mode switch changes the app theme', (tester) async {
    await tester.pumpWidget(const DuaReminderApp());
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    await tester.tap(find.text('সেটিংস').last);
    await tester.pump();

    expect(find.text('ডার্ক মোড'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('ডার্ক মোড'))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byType(Switch).first);
    await tester.pump();

    expect(
      Theme.of(tester.element(find.text('ডার্ক মোড'))).brightness,
      Brightness.dark,
    );
  });
}
