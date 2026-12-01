import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:proyek_candiii/main.dart';
import 'package:proyek_candiii/screens/sign_in_screen.dart';
import 'package:proyek_candiii/screens/sign_up_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('main screen switches between navigation tabs', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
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

  testWidgets('sign up saves credentials and opens sign in', (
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
    expect(prefs.getString('fullname'), 'Ada Lovelace');
    expect(prefs.getString('username'), 'ada');
    expect(prefs.getString('password'), 'StrongPass1!');
  });

  testWidgets('sign in checks saved credentials and opens main', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'username': 'ada',
      'password': 'StrongPass1!',
    });
    await tester.pumpWidget(
      MaterialApp(
        initialRoute: '/signin',
        routes: {
          '/': (context) => const Scaffold(body: Text('Main destination')),
          '/signin': (context) => const SignInScreen(),
          '/signup': (context) => const Scaffold(body: Text('Sign Up')),
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'ada');
    await tester.enterText(find.byType(TextFormField).at(1), 'StrongPass1!');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Main destination'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('isSignedIn'), isTrue);
  });
}
