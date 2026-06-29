import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:colorzen_app/app.dart';

void main() {
  testWidgets('ColorZenApp renders the home screen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: ColorZenApp()),
    );

    expect(find.text('ColorZen'), findsOneWidget);
  });
}
