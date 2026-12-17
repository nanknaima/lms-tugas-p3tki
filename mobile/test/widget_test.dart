import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lms_kesetaraan/app.dart';
import 'package:lms_kesetaraan/features/auth/login_screen.dart';
import 'package:lms_kesetaraan/features/shared/splash_screen.dart';

void main() {
  testWidgets('belum login diarahkan ke halaman login', (tester) async {
    FlutterSecureStorage.setMockInitialValues({});

    await tester.pumpWidget(const LmsApp());
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);

    // tunggu splash selesai
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
