import 'package:flutter_test/flutter_test.dart';
import 'package:school_id/src/app_shell.dart';

void main() {
  testWidgets('renders NEMSU Lianga ID automation shell', (tester) async {
    await tester.pumpWidget(const SchoolIdApp());
    await tester.pumpAndSettle();

    expect(find.text('OFFICIAL STUDENT ID WORKFLOW'), findsOneWidget);
    expect(find.text('Step 1: Student Information'), findsOneWidget);
    expect(find.text('Submit Information'), findsOneWidget);
    expect(find.text('Photo Capture'), findsOneWidget);
    expect(find.text('Student Signature'), findsOneWidget);
  });
}
