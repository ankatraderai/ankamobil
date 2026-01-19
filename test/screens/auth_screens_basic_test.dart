import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:kuri_crypto/screens/auth/phone_register_screen.dart';
import 'package:kuri_crypto/screens/auth/phone_otp_screen.dart';

void main() {
  group('Auth Screens Basic Tests', () {
    group('PhoneRegisterScreen', () {
      testWidgets('renders without overflow on normal screen',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: PhoneRegisterScreen(),
            ),
          ),
        );

        expect(find.byType(PhoneRegisterScreen), findsOneWidget);
        expect(find.byType(SingleChildScrollView), findsOneWidget);
        expect(find.text('Crear Cuenta'), findsOneWidget);
        expect(find.text('Enviar Código de Verificación'), findsOneWidget);
        expect(find.byType(InternationalPhoneNumberInput), findsOneWidget);

        // Verify no overflow exceptions occur
        expect(tester.takeException(), isNull);
      });

      testWidgets('has scrolling capability', (WidgetTester tester) async {
        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: PhoneRegisterScreen(),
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
    });

    group('PhoneOtpScreen', () {
      testWidgets('renders without overflow on normal screen',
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

        expect(find.byType(PhoneOtpScreen), findsOneWidget);
        expect(find.byType(SingleChildScrollView), findsOneWidget);
        expect(find.text('Verificar Código'), findsOneWidget);
        expect(find.byType(TextFormField), findsOneWidget);

        // Verify no overflow exceptions occur
        expect(tester.takeException(), isNull);
      });

      testWidgets('has scrolling capability', (WidgetTester tester) async {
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

        // Verify SingleChildScrollView is present
        expect(find.byType(SingleChildScrollView), findsOneWidget);

        // Verify scrolling works
        final scrollView = tester
            .widget<SingleChildScrollView>(find.byType(SingleChildScrollView));
        expect(scrollView.scrollDirection, Axis.vertical);
      });

      testWidgets('preserves state during input', (WidgetTester tester) async {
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
        await tester.pump();

        // Verify the text is in the input field by checking the controller
        final textField = tester.widget<TextFormField>(otpField);
        expect(textField.controller?.text, '123456');
      });
    });
  });
}
