import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'dart:developer' as developer;
import '../../services/auth_service.dart';
import '../../models/auth_user.dart';
import 'phone_otp_screen.dart';
import 'phone_register_screen.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key});

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  PhoneNumber _phoneNumber = PhoneNumber(isoCode: 'EC'); // Ecuador por defecto
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardVisible = keyboardHeight > 0;

    // Calculate responsive spacing based on available screen height
    final availableHeight =
        screenHeight - MediaQuery.of(context).padding.top - kToolbarHeight;
    final baseSpacing = availableHeight * 0.02; // 2% of available height
    final largeSpacing = availableHeight * 0.04; // 4% of available height

    // Reduce spacing when keyboard is visible
    final topSpacing =
        isKeyboardVisible ? baseSpacing * 0.5 : baseSpacing * 1.5;
    final sectionSpacing = isKeyboardVisible ? baseSpacing * 0.75 : baseSpacing;
    final formSpacing = isKeyboardVisible ? largeSpacing * 0.5 : largeSpacing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Iniciar Sesión'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: availableHeight - 48, // Account for padding
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: topSpacing.clamp(16.0, 32.0)),

                    // Logo o título
                    Icon(
                      Icons.phone_android,
                      size: isKeyboardVisible ? 60 : 80,
                      color: Theme.of(context).primaryColor,
                    ),

                    SizedBox(height: sectionSpacing.clamp(12.0, 24.0)),

                    Text(
                      'Bienvenido de Vuelta',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: (sectionSpacing * 0.5).clamp(4.0, 8.0)),

                    Text(
                      'Ingresa tu número de teléfono para iniciar sesión',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: Colors.grey[600],
                          ),
                      textAlign: TextAlign.center,
                    ),

                    SizedBox(height: formSpacing.clamp(24.0, 48.0)),

                    // Campo de teléfono con selector de país
                    InternationalPhoneNumberInput(
                      onInputChanged: (PhoneNumber number) {
                        _phoneNumber = number;
                      },
                      onInputValidated: (bool value) {
                        // Validación automática
                      },
                      selectorConfig: const SelectorConfig(
                        selectorType: PhoneInputSelectorType.BOTTOM_SHEET,
                        useBottomSheetSafeArea: true,
                        leadingPadding: 20,
                        setSelectorButtonAsPrefixIcon: true,
                      ),
                      ignoreBlank: false,
                      autoValidateMode: AutovalidateMode.disabled,
                      selectorTextStyle: const TextStyle(color: Colors.black),
                      initialValue: _phoneNumber,
                      textFieldController: _phoneController,
                      formatInput: true,
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                        decimal: true,
                      ),
                      inputDecoration: const InputDecoration(
                        labelText: 'Número de Teléfono',
                        hintText: '999 123 456',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      onSaved: (PhoneNumber number) {
                        _phoneNumber = number;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Por favor ingresa tu número de teléfono';
                        }
                        // Validar que el número tenga al menos 10 dígitos
                        final phoneNumber = _phoneNumber.phoneNumber ?? '';
                        if (phoneNumber.length < 10) {
                          return 'Número de teléfono inválido';
                        }
                        return null;
                      },
                    ),

                    SizedBox(height: sectionSpacing.clamp(16.0, 32.0)),

                    // Botón de login
                    ElevatedButton(
                      onPressed: _isLoading ? null : _handleLogin,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Enviar Código de Verificación',
                              style: TextStyle(fontSize: 16),
                            ),
                    ),

                    SizedBox(height: sectionSpacing.clamp(12.0, 24.0)),

                    // Divider - Hide when keyboard is visible and space is constrained
                    if (!isKeyboardVisible || availableHeight > 600) ...[
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'O',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),

                      SizedBox(height: sectionSpacing.clamp(12.0, 24.0)),

                      // Botón de registro
                      OutlinedButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const PhoneRegisterScreen(),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'Crear Nueva Cuenta',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],

                    const Expanded(child: SizedBox(height: 24)),

                    // Información de ayuda - Show only when there's enough space
                    if (!isKeyboardVisible || availableHeight > 500)
                      Padding(
                        padding: EdgeInsets.only(
                            bottom: sectionSpacing.clamp(8.0, 16.0)),
                        child: Text(
                          'Al continuar, aceptas nuestros Términos de Servicio y Política de Privacidad',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      developer.log('❌ Form validation failed', name: 'PhoneLoginScreen');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Usar el número completo con código de país del widget
      final formattedPhone = _phoneNumber.phoneNumber ?? '';
      developer.log('📱 Attempting login with phone: $formattedPhone',
          name: 'PhoneLoginScreen');

      if (formattedPhone.isEmpty) {
        throw Exception('Número de teléfono inválido');
      }

      // Validar formato del número
      if (!formattedPhone.startsWith('+')) {
        throw Exception('El número debe incluir el código de país');
      }

      final response = await AuthService.instance.loginWithPhone(
        phoneNumber: formattedPhone,
      );

      developer.log('📡 Login response received - Success: ${response.success}',
          name: 'PhoneLoginScreen');

      if (response.success) {
        developer.log('✅ Login successful, navigating to OTP screen',
            name: 'PhoneLoginScreen');
        // Navegar a pantalla de OTP
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PhoneOtpScreen(
                phoneNumber: formattedPhone,
                isRegistration: false,
              ),
            ),
          );
        }
      } else {
        developer.log(
            '❌ Login failed: ${response.error} (Type: ${response.errorType})',
            name: 'PhoneLoginScreen');
        // Mostrar error específico
        if (mounted) {
          String errorMessage = response.error ?? 'Error en el login';

          // Personalizar mensajes de error
          if (response.errorType == AuthErrorType.invalidCredentials) {
            errorMessage =
                'Número de teléfono no registrado. ¿Deseas crear una cuenta?';
          } else if (response.errorType == AuthErrorType.networkError) {
            errorMessage =
                'Error de conexión. Verifica tu internet e intenta de nuevo.';
          } else if (response.errorType == AuthErrorType.serviceUnavailable) {
            errorMessage =
                'Servicio temporalmente no disponible. Intenta más tarde.';
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 4),
              action: response.errorType == AuthErrorType.invalidCredentials
                  ? SnackBarAction(
                      label: 'Registrarse',
                      textColor: Colors.white,
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const PhoneRegisterScreen(),
                          ),
                        );
                      },
                    )
                  : null,
            ),
          );
        }
      }
    } catch (e) {
      developer.log('❌ Exception during login: $e', name: 'PhoneLoginScreen');
      if (mounted) {
        String errorMessage = 'Error inesperado: ${e.toString()}';

        // Manejar errores específicos
        if (e.toString().contains('Número de teléfono inválido')) {
          errorMessage =
              'Por favor verifica que el número de teléfono sea correcto';
        } else if (e.toString().contains('código de país')) {
          errorMessage = 'El número debe incluir el código de país (ej: +593)';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
