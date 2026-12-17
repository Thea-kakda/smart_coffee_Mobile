import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_coffee_mobile/core/localization/generated/app_localizations.dart';
import 'package:smart_coffee_mobile/core/theme/smart_coffee_theme.dart';
import 'package:smart_coffee_mobile/features/auth/presentation/login_screen.dart';
import 'package:smart_coffee_mobile/features/auth/presentation/register_screen.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_failure.dart';
import 'package:smart_coffee_mobile/features/session/domain/auth_models.dart';

const _supportedLocales = [Locale('en', 'US'), Locale('km', 'KH')];
const _localizationDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

Future<void> _pumpLogin(
  WidgetTester tester, {
  bool isLoading = false,
  String? errorMessage,
  Locale locale = const Locale('en', 'US'),
  double textScale = 1,
  Future<void> Function(LoginRequest request)? onSubmit,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: SmartCoffeeTheme.light,
      locale: locale,
      supportedLocales: _supportedLocales,
      localizationsDelegates: _localizationDelegates,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
      home: LoginScreen(
        isLoading: isLoading,
        errorMessage: errorMessage,
        onSubmit: onSubmit,
      ),
    ),
  );
  if (isLoading) {
    await tester.pump();
  } else {
    await tester.pumpAndSettle();
  }
}

Future<void> _pumpRegister(
  WidgetTester tester, {
  bool isLoading = false,
  String? errorMessage,
  Locale locale = const Locale('en', 'US'),
  double textScale = 1,
  Future<void> Function(RegisterRequest request)? onSubmit,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: SmartCoffeeTheme.light,
      locale: locale,
      supportedLocales: _supportedLocales,
      localizationsDelegates: _localizationDelegates,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        );
      },
      home: RegisterScreen(
        isLoading: isLoading,
        errorMessage: errorMessage,
        onSubmit: onSubmit,
      ),
    ),
  );
  if (isLoading) {
    await tester.pump();
  } else {
    await tester.pumpAndSettle();
  }
}

Future<void> _enter(WidgetTester tester, String key, String value) async {
  final field = find.byKey(ValueKey(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

Future<void> _submitRegistration(WidgetTester tester) async {
  final button = find.byKey(const ValueKey('register-submit-button'));
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('login form has labeled email and password fields', (
    tester,
  ) async {
    await _pumpLogin(tester);

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('login validates an invalid email address', (tester) async {
    await _pumpLogin(tester);

    await tester.enterText(
      find.byKey(const ValueKey('login-email-field')),
      'nope',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password-field')),
      'password',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('login validates a missing password', (tester) async {
    await _pumpLogin(tester);

    await tester.enterText(
      find.byKey(const ValueKey('login-email-field')),
      'customer@example.com',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pumpAndSettle();

    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('login password visibility has an accessible toggle', (
    tester,
  ) async {
    await _pumpLogin(tester);
    final passwordField = find.byKey(const ValueKey('login-password-field'));
    final editablePassword = find.descendant(
      of: passwordField,
      matching: find.byType(EditableText),
    );

    expect(tester.widget<EditableText>(editablePassword).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();

    expect(tester.widget<EditableText>(editablePassword).obscureText, isFalse);
    expect(find.byTooltip('Hide password'), findsOneWidget);
  });

  testWidgets('registration form includes all supported request inputs', (
    tester,
  ) async {
    await _pumpRegister(tester);

    expect(find.text('Create your account'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('register-full-name-field')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('register-email-field')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('register-password-field')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('register-confirm-password-field')),
      findsOneWidget,
    );
    expect(find.text('Preferred language'), findsOneWidget);
  });

  testWidgets('registration validates empty required fields', (tester) async {
    await _pumpRegister(tester);
    await _submitRegistration(tester);

    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });

  testWidgets('registration enforces backend full name and email maximums', (
    tester,
  ) async {
    await _pumpRegister(tester);
    await _enter(
      tester,
      'register-full-name-field',
      List.filled(151, 'a').join(),
    );
    await _enter(tester, 'register-email-field', List.filled(321, 'a').join());
    await _enter(tester, 'register-password-field', 'freshcoffee123');
    await _enter(tester, 'register-confirm-password-field', 'freshcoffee123');
    await _submitRegistration(tester);

    expect(
      find.text('Full name must be 150 characters or fewer.'),
      findsOneWidget,
    );
    expect(find.text('Email must be 320 characters or fewer.'), findsOneWidget);
  });

  testWidgets('registration enforces the verified password minimum', (
    tester,
  ) async {
    await _pumpRegister(tester);
    await _enter(tester, 'register-full-name-field', 'Sam Coffee');
    await _enter(tester, 'register-email-field', 'sam@example.com');
    await _enter(tester, 'register-password-field', 'shortpass');
    await _enter(tester, 'register-confirm-password-field', 'shortpass');
    await _submitRegistration(tester);

    expect(
      find.text('Password must be at least 10 characters.'),
      findsOneWidget,
    );
  });

  testWidgets('registration enforces the verified password maximum', (
    tester,
  ) async {
    final tooLongPassword = List.filled(129, 'a').join();
    await _pumpRegister(tester);
    await _enter(tester, 'register-full-name-field', 'Sam Coffee');
    await _enter(tester, 'register-email-field', 'sam@example.com');
    await _enter(tester, 'register-password-field', tooLongPassword);
    await _enter(tester, 'register-confirm-password-field', tooLongPassword);
    await _submitRegistration(tester);

    expect(
      find.text('Password must be 128 characters or fewer.'),
      findsOneWidget,
    );
  });

  testWidgets('registration rejects mismatched password confirmation', (
    tester,
  ) async {
    await _pumpRegister(tester);
    await _enter(tester, 'register-full-name-field', 'Sam Coffee');
    await _enter(tester, 'register-email-field', 'sam@example.com');
    await _enter(tester, 'register-password-field', 'freshcoffee123');
    await _enter(tester, 'register-confirm-password-field', 'different123');
    await _submitRegistration(tester);

    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('login shows a loading state and blocks repeat submission', (
    tester,
  ) async {
    await _pumpLogin(tester, isLoading: true);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('login-submit-button')),
          )
          .onPressed,
      isNull,
    );
  });

  testWidgets(
    'registration shows a loading state and blocks repeat submission',
    (tester) async {
      await _pumpRegister(tester, isLoading: true);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.byKey(const ValueKey('register-submit-button')),
            )
            .onPressed,
        isNull,
      );
    },
  );

  testWidgets('login surfaces an explicit error state', (tester) async {
    await _pumpLogin(
      tester,
      errorMessage: 'Something went wrong. Please try again.',
    );

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('registration surfaces an explicit error state', (tester) async {
    await _pumpRegister(
      tester,
      errorMessage: 'Something went wrong. Please try again.',
    );

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });

  testWidgets('English login strings render in Khmer locale', (tester) async {
    await _pumpLogin(tester, locale: const Locale('km', 'KH'));

    expect(find.text('សូមស្វាគមន៍មកវិញ'), findsOneWidget);
    expect(find.text('អ៊ីមែល'), findsOneWidget);
    expect(find.text('ចូលគណនី'), findsOneWidget);
  });

  testWidgets('login layout remains usable at a small viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpLogin(tester);

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('login-submit-button')), findsOneWidget);
  });

  testWidgets('registration layout supports a small iPhone viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 667);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpRegister(tester);

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey('register-submit-button')),
      findsOneWidget,
    );
  });

  testWidgets('registration layout supports large text scaling', (
    tester,
  ) async {
    await _pumpRegister(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    expect(
      find.byKey(const ValueKey('register-submit-button')),
      findsOneWidget,
    );
  });

  testWidgets('login form remains constrained on a large viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _pumpLogin(tester);

    expect(
      tester.getSize(find.byKey(const ValueKey('login-email-field'))).width,
      lessThanOrEqualTo(480),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('valid login remains explicitly not connected', (tester) async {
    await _pumpLogin(tester);
    await tester.enterText(
      find.byKey(const ValueKey('login-email-field')),
      'customer@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password-field')),
      'correct-password',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pumpAndSettle();

    expect(
      find.text(
        "Sign-in isn't connected yet. Your information has not been sent.",
      ),
      findsOneWidget,
    );
    expect(find.text('Successfully signed in'), findsNothing);
  });

  testWidgets('valid registration remains explicitly not connected', (
    tester,
  ) async {
    await _pumpRegister(tester);
    await _enter(tester, 'register-full-name-field', 'Sam Coffee');
    await _enter(tester, 'register-email-field', 'sam@example.com');
    await _enter(tester, 'register-password-field', 'freshcoffee123');
    await _enter(tester, 'register-confirm-password-field', 'freshcoffee123');
    await _submitRegistration(tester);

    expect(
      find.text(
        "Account creation isn't connected yet. Your information has not been sent.",
      ),
      findsOneWidget,
    );
    expect(find.text('Account created'), findsNothing);
  });

  testWidgets('login submits credentials to its callback', (tester) async {
    LoginRequest? sent;
    await _pumpLogin(tester, onSubmit: (request) async => sent = request);
    await tester.enterText(
      find.byKey(const ValueKey('login-email-field')),
      'sam@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password-field')),
      'secret-password',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pumpAndSettle();
    expect(sent?.email, 'sam@example.com');
    expect(sent?.password, 'secret-password');
  });

  testWidgets('login failure is mapped to localized safe copy', (tester) async {
    await _pumpLogin(
      tester,
      onSubmit:
          (_) async =>
              throw const AuthFailure(
                code: 'AUTH_UNAUTHORIZED',
                statusCode: 401,
              ),
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-email-field')),
      'sam@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('login-password-field')),
      'wrong-password',
    );
    await tester.tap(find.byKey(const ValueKey('login-submit-button')));
    await tester.pumpAndSettle();
    expect(
      find.text("We couldn't sign you in with those details."),
      findsOneWidget,
    );
  });

  testWidgets('registration sends only backend fields, not confirmation', (
    tester,
  ) async {
    RegisterRequest? sent;
    await _pumpRegister(tester, onSubmit: (request) async => sent = request);
    await _enter(tester, 'register-full-name-field', 'Sam Coffee');
    await _enter(tester, 'register-email-field', 'sam@example.com');
    await _enter(tester, 'register-password-field', 'freshcoffee123');
    await _enter(tester, 'register-confirm-password-field', 'freshcoffee123');
    await _submitRegistration(tester);
    expect(sent?.fullName, 'Sam Coffee');
    expect(sent?.preferredLanguage, 'en');
    expect(sent?.toJson().containsKey('confirmPassword'), isFalse);
  });
}
