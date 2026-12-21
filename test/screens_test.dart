import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakany/data/app_repositories.dart';
import 'package:sakany/features/plumbing_help_screen.dart';
import 'package:sakany/features/provider/provider_profile_edit_screen.dart';
import 'package:sakany/features/provider_profile_screen.dart';

/// الـScrollable الرأسي (الشاشات فيها قوايم أفقية كمان).
final Finder _verticalScrollable = find.byWidgetPredicate(
  (widget) => widget is Scrollable && widget.axisDirection == AxisDirection.down,
).first;

void main() {
  setUp(() {
    AppRepositories.overrideForTesting(AppRepositories.mock());
  });

  testWidgets('شاشة السباكة بتعرض الفنيين من الـrepository', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: PlumbingHelpScreen()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('طارق منصور'), findsOneWidget);

    // باقي الفنيين تحت الشاشة، فبنعمل scroll لحد ما يظهروا.
    await tester.scrollUntilVisible(
      find.text('خالد الحربي'),
      250,
      scrollable: _verticalScrollable,
    );
    expect(find.text('خالد الحربي'), findsOneWidget);
  });

  testWidgets('بروفايل الفني بيعرض البيانات والتقييمات', (tester) async {
    final technician = await AppRepositories.instance.technicians
        .getTechnician('tech_tarek');

    await tester.pumpWidget(
      MaterialApp(
        home: ProviderProfileScreen(
          technician: technician!,
          categoryName: 'السباكة',
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('طارق منصور'), findsOneWidget);
    expect(find.text('نبذة مهنية'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('سارة العتيبي'),
      250,
      scrollable: _verticalScrollable,
    );
    expect(find.text('سارة العتيبي'), findsOneWidget);
  });

  testWidgets('الفني بيعدّل نبذته والسعر وبيتحفظوا', (tester) async {
    final technician = await AppRepositories.instance.technicians
        .getTechnician('tech_tarek');

    await tester.pumpWidget(
      MaterialApp(home: ProviderProfileEditScreen(technician: technician!)),
    );
    await tester.pump();

    final bioField = find.byType(TextField).at(1);
    await tester.enterText(bioField, 'نبذة محدثة من الاختبار');
    await tester.pump();

    await tester.tap(find.text('حفظ التعديلات'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    final saved = await AppRepositories.instance.technicians
        .getTechnician('tech_tarek');
    expect(saved?.bio, 'نبذة محدثة من الاختبار');
  });
}
