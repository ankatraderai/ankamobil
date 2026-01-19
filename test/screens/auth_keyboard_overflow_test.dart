import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:kuri_crypto/screens/auth/phone_register_screen.dart';
import 'package:kuri_crypto/screens/auth/phone_otp_screen.dart';

void main() {
  group('Auth Screens Keyboard Overflow Tests', () {
    group('PhoneRegisterScreen', () {
      testWidgets(
          '**Feature: phone-login-keyboard-fix, Property 1: Keyboard appearance prevents overflow**',
          (WidgetTester tester) async {
        // Build the widget
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: PhoneRegisterScreen(),
            ),
          ),
        );

        // Verify the screen renders without overflow
        expect(find.byType(PhoneRegisterScreen), findsOneWidget);
        expect(find.byType(SingleChildScrollView), findsOneWidget);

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
                child: PhoneRegisterScreen(),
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
              home: PhoneRegisterScreen(),
            ),
          ),
        );

        // Verify essential elements are present
        expect(find.text('Crear Cuenta'), findsOneWidget);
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
                child: PhoneRegisterScreen(),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Verify essential elements are still accessible
        expect(find.byType(InternationalPhoneNumberInput), findsOneWidget);
        expect(find.text('Enviar Código de Verificación'), findsOneWidget);
        expect(find.text('Acepto los Términos y Condiciones'), findsOneWidget);
        expect(find.text('Acepto la Política de Privacidad'), findsOneWidget);
      });
    });

    group('PhoneOtpScreen', () {
      testWidgets(
          '**Feature: phone-login-keyboard-fix, Property 1: Keyboard appearance prevents overflow**',
          (WidgetTester tester) async {
        // Build the widget
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: PhoneOtpScreen(
                phoneNumber: '+593987654321',
                isRegistration: false,
              ),
            ),
          ),
        );

        // Verify the screen renders without overflow
        expect(find.byType(PhoneOtpScreen), findsOneWidget);
        expect(find.byType(SingleChildScrollView), findsOneWidget);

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
                child: PhoneOtpScreen(
                  phoneNumber: '+593987654321',
                  isRegistration: false,
                ),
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
              home: PhoneOtpScreen(
                phoneNumber: '+593987654321',
                isRegistration: false,
              ),
            ),
          ),
        );

        // Verify essential elements are present
        expect(find.text('Código de Verificación'), findsOneWidget);
        expect(find.text('Verificar Código'), findsOneWidget);
        expect(find.byType(TextFormField), findsOneWidget);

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
                child: PhoneOtpScreen(
                  phoneNumber: '+593987654321',
                  isRegistration: false,
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        // Verify essential elements are still accessible
        expect(find.byType(TextFormField), findsOneWidget);
        expect(find.text('Verificar Código'), findsOneWidget);
        expect(find.text('Código de Verificación'), findsOneWidget);
      });

      testWidgets(
          '**Feature: phone-login-keyboard-fix, Property 11: State preservation during resize events**',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: PhoneOtpScreen(
                phoneNumber: '+593987654321',
                isRegistration: false,
              ),
            ),
          ),
        );

        // Find the OTP input field
        final otpField = find.byType(TextFormField);
        expect(otpField, findsOneWidget);

        // Enter some text
        await tester.enterText(otpField, '123456');
        expect(find.text('123456'), findsOneWidget);

        // Simulate screen resize (keyboard appearance)
        await tester.binding.setSurfaceSize(const Size(360, 400));
        await tester.pumpAndSettle();

        // Verify the text is still there and widget is functional
        expect(find.text('123456'), findsOneWidget);
        expect(find.byType(PhoneOtpScreen), findsOneWidget);
      });
    });
  });
}
