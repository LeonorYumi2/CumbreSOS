import 'package:cumbre_sos/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home screen offers both expedition roles', (tester) async {
    await tester.pumpWidget(const CumbreSosApp());

    expect(find.text('Cumbre SOS'), findsOneWidget);
    expect(find.text('Entrar como andinista'), findsOneWidget);
    expect(find.text('Entrar como rescatista'), findsOneWidget);
  });
}
