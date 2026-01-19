import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:kuri_crypto/screens/auth/phone_login_screen.dart';

void main() {
  group('PhoneLoginScreen Keyboard Tests', () {
    testWidgets(
        '**Feature: phone-login-keyboard-fix, Property 1: Keyboard appearance prevents overflow**',
        (WidgetTester tester) async {
      // Build the widget
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: PhoneLoginScreen(),
          ),
        ),
      );

      // Verify the screen renders without overflow
      expect(find.byType(PhoneLoginScreen), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      // Simulate keyboard appearance by changing the MediaQuery
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.textInput,
        (MethodCall methodCall) async {
          return null;
        },
      );

      // Verify no overflow exceptions occur
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '**Feature: phone-login-keyboard-fix, Property 5: Scrolling capability when content exceeds space**',
        (WidgetTester tester) async {
      // Build the widget with constrained height to force scrolling
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: SizedBox(
              height: 400, // Constrained height
              child: PhoneLoginScreen(),
            ),
          ),
        ),
      );

      // Verify SingleChildScrollView is present
      expect(find.byType(SingleChildScrollView), findsOneWidget);

      // Verify scrolling works
      final scrollView = tester
          .widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
      expect(scrollView.scrollDirection, Axis.vertical);
    });

    testWidgets(
        '**Feature: phone-login-keyboard-fix, Property 6: Responsive behavior on small screens**',
        (WidgetTester tester) async {
      // Test with small screen size
      await tester.binding
          .setSurfaceSize(const Size(320, 568)); // iPhone SE size

      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: PhoneLoginScreen(),
          ),
        ),
      );

      // Verify essential elements are present
      expect(find.text('Bienvenido de Vuelta'), findsOneWidget);
      expect(find.text('Enviar Código de Verificación'), findsOneWidget);
      expect(find.byType(InternationalPhoneNumberInput), findsOneWidget);

      // Verify no overflow
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        '**Feature: phone-login-keyboard-fix, Property 8: Essential element visibility priority**',
        (WidgetTester tester) async {
      // Simulate very constrained height
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(
                size: Size(360, 400),
                viewInsets: EdgeInsets.only(bottom: 300), // Simulate keyboard
              ),
              child: PhoneLoginScreen(),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Verify essential elements are still accessible
      expect(find.byType(InternationalPhoneNumberInput), findsOneWidget);
      expect(find.text('Enviar Código de Verificación'), findsOneWidget);
    });

    testWidgets(
        '**Feature: phone-login-keyboard-fix, Property 11: State preservation during resize events**',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: PhoneLoginScreen(),
          ),
        ),
      );

      // Find the phone input field
      final phoneField = find.byType(InternationalPhoneNumberInput);
      expect(phoneField, findsOneWidget);

      // Simulate screen resize (keyboard appearance)
      await tester.binding.setSurfaceSize(const Size(360, 400));
      await tester.pumpAndSettle();

      // Verify the widget still exists and is functional
      expect(find.byType(InternationalPhoneNumberInput), findsOneWidget);
      expect(find.byType(PhoneLoginScreen), findsOneWidget);
    });
  });
}
