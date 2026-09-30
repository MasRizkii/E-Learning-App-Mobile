import 'package:flutter_test/flutter_test.dart';
import 'package:elearning_kampus/main.dart';

void main() {
  testWidgets('Campus learning app smoke test - Splash Screen transitions to Login Screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CampusLearningApp());

    // Initially on Splash Screen
    expect(find.text('E-Learning Kampus'), findsOneWidget);
    expect(find.text('Portal Akademik & Pembelajaran Digital'), findsOneWidget);
    expect(find.text('Memuat sistem...'), findsOneWidget);

    // Fast-forward 2 seconds timer
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Now transitioned to Login Screen
    expect(find.text('Log in to Learning Campus'), findsOneWidget);
    expect(find.text('Portal Akademik Mahasiswa'), findsOneWidget);
  });
}
