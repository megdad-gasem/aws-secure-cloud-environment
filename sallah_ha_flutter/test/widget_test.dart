import 'package:flutter_test/flutter_test.dart';
import 'package:sallah_ha/main.dart';

void main() {
  testWidgets('SallahHaWebApp loads and renders title', (WidgetTester tester) async {
    await tester.pumpWidget(const SallahHaWebApp());
    expect(find.textContaining('صلّحها'), findsWidgets);
  });
}
