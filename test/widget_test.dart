import 'package:flutter_test/flutter_test.dart';
import 'package:elearning_kampus/main.dart';

void main() {
  testWidgets('Campus learning app smoke test - Login Screen loads', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusLearningApp());
    expect(find.text('Log in to Learning Campus'), findsOneWidget);
    expect(find.text('Portal Akademik Mahasiswa'), findsOneWidget);
  });
}
