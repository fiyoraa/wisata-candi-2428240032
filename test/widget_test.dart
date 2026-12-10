import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:proyek_candiii/main.dart';
import 'package:proyek_candiii/providers/auth_provider.dart';
import 'package:proyek_candiii/providers/favorite_provider.dart';
import 'package:proyek_candiii/screens/profile_screen.dart';
import 'package:proyek_candiii/screens/sign_in_screen.dart';
import 'package:proyek_candiii/screens/sign_up_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget wrapWithProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => FavoriteProvider()..load()),
      ChangeNotifierProvider(create: (_) => AuthProvider()..load()),
    ],
    child: child,
  );
}

void main() {
  testWidgets('main screen switches between navigation tabs', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(wrapWithProviders(const MyApp()));
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Pencarian Candi'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('sign up rejects a weak password', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: const SignUpScreen(),
        routes: {
          '/signin': (context) =>
              const Scaffold(body: Text('Sign In destination')),
        },
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Ada');
    await tester.enterText(find.byType(TextFormField).at(1), 'ada');
    await tester.enterText(find.byType(TextFormField).at(2), 'weak');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pump();

    expect(
      find.text(
        'Minimal 8 karakter, kombinasi [A-Z], [a-z], [0-9], '
        '[!@#\$%^&*(),.?":{}|<>]',
      ),
      findsOneWidget,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('username'), isNull);
  });

  testWidgets('sign up encrypts credentials with AES and opens sign in', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(
        home: const SignUpScreen(),
        routes: {
          '/signin': (context) =>
              const Scaffold(body: Text('Sign In destination')),
        },
      ),
    );

    await tester.enterText(find.byType(TextFormField).at(0), 'Ada Lovelace');
    await tester.enterText(find.byType(TextFormField).at(1), 'ada');
    await tester.enterText(find.byType(TextFormField).at(2), 'StrongPass1!');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In destination'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    final storedFullname = prefs.getString('fullname')!;
    final storedUsername = prefs.getString('username')!;
    final storedPassword = prefs.getString('password')!;
    final keyStr = prefs.getString('key')!;
    final ivStr = prefs.getString('iv')!;

    expect(storedFullname, isNot('Ada Lovelace'));
    expect(storedUsername, isNot('ada'));
    expect(storedPassword, isNot('StrongPass1!'));

    final encrypter = encrypt.Encrypter(
      encrypt.AES(encrypt.Key.fromBase64(keyStr)),
    );
    final iv = encrypt.IV.fromBase64(ivStr);
    expect(encrypter.decrypt64(storedFullname, iv: iv), 'Ada Lovelace');
    expect(encrypter.decrypt64(storedUsername, iv: iv), 'ada');
    expect(encrypter.decrypt64(storedPassword, iv: iv), 'StrongPass1!');
  });

  testWidgets('sign in decrypts AES credentials and profile shows active user', (
    WidgetTester tester,
  ) async {
    final key = encrypt.Key.fromLength(32);
    final iv = encrypt.IV.fromLength(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    SharedPreferences.setMockInitialValues({
      'fullname': encrypter.encrypt('Ada Lovelace', iv: iv).base64,
      'username': encrypter.encrypt('ada', iv: iv).base64,
      'password': encrypter.encrypt('StrongPass1!', iv: iv).base64,
      'key': key.base64,
      'iv': iv.base64,
      'favorite_Candi Borobudur': true,
    });
    await tester.pumpWidget(
      wrapWithProviders(
        MaterialApp(
          initialRoute: '/signin',
          routes: {
            '/': (context) => const ProfileScreen(),
            '/signin': (context) => const SignInScreen(),
            '/signup': (context) => const Scaffold(body: Text('Sign Up')),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'ada');
    await tester.enterText(find.byType(TextFormField).at(1), 'StrongPass1!');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('isSignedIn'), isTrue);
    expect(find.text(': ada'), findsOneWidget);
    expect(find.text(': Ada Lovelace'), findsOneWidget);
    expect(find.text(': 1'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);
  });
}
