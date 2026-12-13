import 'package:flutter_test/flutter_test.dart';
import 'package:dua_reminder/main.dart';

void main() {
  testWidgets('shows the Dua Reminder home screen', (tester) async {
    await tester.pumpWidget(const DuaReminderApp());
    expect(find.text('দোয়া রিমাইন্ডার'), findsWidgets);
    expect(find.text('আজকের দোয়া'), findsOneWidget);
  });
}
