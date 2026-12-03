import 'package:flutter_test/flutter_test.dart';

import 'package:arthub/features/auth/pages/login_page.dart';
import 'package:arthub/features/auth/pages/signup_page.dart';
import 'package:arthub/main.dart';

void main() {
  testWidgets('app starts on login and can open create account flow', (WidgetTester tester) async {
    await tester.pumpWidget(const ArtHubApp());

    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);

    await tester.tap(find.text('إنشاء حساب جديد'));
    await tester.pumpAndSettle();

    expect(find.byType(SignupPage), findsOneWidget);
  });
}
