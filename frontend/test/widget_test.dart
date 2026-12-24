import 'package:aksharaplay/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Welcome screen renders brand, tagline, languages, and role buttons', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: AksharaPlayApp()));
    await tester.pumpAndSettle();

    expect(find.text('AksharaPlay'), findsOneWidget);
    expect(find.text('Learn at Your Pace. Play Your Way.'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('தமிழ்'), findsOneWidget);
    expect(find.text('हिन्दी'), findsOneWidget);
    expect(find.text("I'm a Kid — Let's Play!"), findsOneWidget);
    expect(find.text('Parent Portal'), findsOneWidget);
  });
}
