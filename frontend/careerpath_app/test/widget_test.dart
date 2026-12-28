import 'package:flutter_test/flutter_test.dart';

import 'package:careerpath_app/main.dart';

void main() {
  testWidgets('Landing page navigates to Resume Upload Page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const CareerPathApp());

    expect(find.text('CareerPath AI'), findsAtLeastNWidgets(1));
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Upload Your Resume'), findsOneWidget);
    expect(find.text('Browse Files'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}
