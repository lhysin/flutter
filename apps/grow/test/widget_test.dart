import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grow/src/app.dart';

void main() {
  testWidgets('app boots to splash', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: GrowApp()));

    expect(find.text('grow'), findsOneWidget);
    expect(find.text('공동 육아를 위한 통합 기록 앱'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('여러 가족 구성원이 함께'), findsOneWidget);
  });
}
