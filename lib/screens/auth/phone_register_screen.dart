import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import '../../services/auth_service.dart';
import 'phone_otp_screen.dart';

class PhoneRegisterScreen extends ConsumerStatefulWidget {
  const PhoneRegisterScreen({super.key});

  @override
  ConsumerState<PhoneRegisterScreen> createState() =>
      _PhoneRegisterScreenState();
}

class _PhoneRegisterScreenState extends ConsumerState<PhoneRegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  PhoneNumber _phoneNumber = PhoneNumber(isoCode: 'EC'); // Ecuador por defecto
  bool _acceptTerms = false;
  bool _acceptPrivacy = false;
  bool _marketingConsent = false;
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
    final baseSpacing = (availableHeight * 0.01)
        .clamp(4.0, 12.0); // 1% of available height, clamped
    final largeSpacing = (availableHeight * 0.02)
        .clamp(8.0, 20.0); // 2% of available height, clamped

    // Reduce spacing when keyboard is visible
    final topSpacing =
        isKeyboardVisible ? baseSpacing * 0.5 : baseSpacing * 1.5;
    final sectionSpacing = isKeyboardVisible ? baseSpacing * 0.5 : baseSpacing;
    final formSpacing = isKeyboardVisible ? largeSpacing * 0.5 : largeSpacing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro con Teléfono'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(height: topSpacing.clamp(8.0, 16.0)),

                // Título
                Text(
                  'Crear Cuenta',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: sectionSpacing.clamp(4.0, 8.0)),

                Text(
                  'Ingresa tu número de teléfono para crear tu cuenta',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                      ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: formSpacing.clamp(16.0, 24.0)),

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
                    return null;
                  },
                ),

                SizedBox(height: sectionSpacing.clamp(8.0, 16.0)),

                // Términos y condiciones - Compact when keyboard visible
                CheckboxListTile(
                  value: _acceptTerms,
                  onChanged: (value) {
                    setState(() {
                      _acceptTerms = value ?? false;
                    });
                  },
                  title: const Text('Acepto los Términos y Condiciones'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: isKeyboardVisible,
                ),

                CheckboxListTile(
                  value: _acceptPrivacy,
                  onChanged: (value) {
                    setState(() {
                      _acceptPrivacy = value ?? false;
                    });
                  },
                  title: const Text('Acepto la Política de Privacidad'),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  dense: isKeyboardVisible,
                ),

                // Hide marketing consent when keyboard is visible and space is constrained
                if (!isKeyboardVisible || availableHeight > 600)
                  CheckboxListTile(
                    value: _marketingConsent,
                    onChanged: (value) {
                      setState(() {
                        _marketingConsent = value ?? false;
                      });
                    },
                    title: const Text(
                        'Acepto recibir comunicaciones de marketing (opcional)'),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    dense: isKeyboardVisible,
                  ),

                SizedBox(height: formSpacing.clamp(12.0, 20.0)),

                // Botón de registro
                ElevatedButton(
                  onPressed: _isLoading || !_acceptTerms || !_acceptPrivacy
                      ? null
                      : _handleRegister,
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

                SizedBox(height: sectionSpacing.clamp(8.0, 16.0)),

                // Link a login - Hide when keyboard is visible and space is constrained
                if (!isKeyboardVisible || availableHeight > 500)
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('¿Ya tienes cuenta? Inicia Sesión'),
                  ),

                // Bottom spacing
                SizedBox(height: sectionSpacing.clamp(16.0, 32.0)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Usar el número completo con código de país del widget
      final formattedPhone = _phoneNumber.phoneNumber ?? '';

      if (formattedPhone.isEmpty) {
        throw Exception('Número de teléfono inválido');
      }

      final response = await AuthService.instance.registerWithPhone(
        phoneNumber: formattedPhone,
        acceptTerms: _acceptTerms,
        acceptPrivacy: _acceptPrivacy,
        marketingConsent: _marketingConsent,
      );

      if (response.success) {
        // Navegar a pantalla de OTP
        if (mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PhoneOtpScreen(
                phoneNumber: formattedPhone,
                isRegistration: true,
              ),
            ),
          );
        }
      } else {
        // Mostrar error
        if (mounted) {
          final errorMessage = response.error ?? 'Error en el registro';

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(errorMessage),
              backgroundColor: Colors.red,
              action: errorMessage.contains('ya está registrado')
                  ? SnackBarAction(
                      label: 'Iniciar Sesión',
                      textColor: Colors.white,
                      onPressed: () {
                        Navigator.of(context).pop(); // Volver al login
                      },
                    )
                  : null,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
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
