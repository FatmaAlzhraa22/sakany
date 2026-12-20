import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sakany/core/widgets/primary_button.dart';
import 'package:sakany/core/widgets/rating_badge.dart';

void main() {
  testWidgets('PrimaryButton shows its label and handles taps',
      (WidgetTester tester) async {
    var taps = 0;

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: PrimaryButton(label: 'احجز الآن', onPressed: () => taps++),
      ),
    ));

    expect(find.text('احجز الآن'), findsOneWidget);

    await tester.tap(find.byType(PrimaryButton));
    expect(taps, 1);
  });

  testWidgets('RatingBadge shows the rating and the review count',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: RatingBadge(rating: 4.5, count: 12)),
    ));

    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('(12)'), findsOneWidget);
  });
}
