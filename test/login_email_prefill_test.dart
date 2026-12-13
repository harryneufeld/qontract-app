import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qontract_app/app_theme.dart';
import 'package:qontract_app/l10n/strings.dart';
import 'package:qontract_app/providers/auth_provider.dart';
import 'package:qontract_app/screens/login/login_screen.dart';
import 'package:qontract_app/services/api_service.dart';
import 'package:qontract_app/services/storage_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> mount(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider(),
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LoginScreen(),
      ),
    ));
    await tester.pumpAndSettle();
  }

  String emailText(WidgetTester tester) =>
      tester.widget<EditableText>(find.byType(EditableText).first)
          .controller
          .text;

  testWidgets('prefills the address that last signed in on this server',
      (tester) async {
    await StorageService().setLastEmail(ApiService().baseUrl, 'me@example.com');
    await mount(tester);
    expect(emailText(tester), 'me@example.com');
  });

  testWidgets('leaves the field empty without a remembered address',
      (tester) async {
    await mount(tester);
    expect(emailText(tester), isEmpty);
  });

  test('remembered addresses are kept per server', () async {
    final storage = StorageService();
    await storage.setLastEmail('https://a.example/api', 'a@example.com');
    expect(await storage.getLastEmail('https://a.example/api'), 'a@example.com');
    expect(await storage.getLastEmail('https://b.example/api'), isNull);
  });
}
