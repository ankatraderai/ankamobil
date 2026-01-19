import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';

class PhoneOtpScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final bool isRegistration;

  const PhoneOtpScreen({
    super.key,
    required this.phoneNumber,
    required this.isRegistration,
  });

  @override
  ConsumerState<PhoneOtpScreen> createState() => _PhoneOtpScreenState();
}

class _PhoneOtpScreenState extends ConsumerState<PhoneOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otpController = TextEditingController();
  bool _isLoading = false;
  bool _canResend = false;
  int _resendCountdown = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _otpController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _canResend = false;
    _resendCountdown = 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        setState(() {
          _canResend = true;
        });
        timer.cancel();
      }
    });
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
        title: const Text('Verificación'),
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

                // Icono
                Icon(
                  Icons.sms,
                  size: isKeyboardVisible ? 60 : 80,
                  color: Theme.of(context).primaryColor,
                ),

                SizedBox(height: sectionSpacing.clamp(8.0, 16.0)),

                Text(
                  'Código de Verificación',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: sectionSpacing.clamp(4.0, 8.0)),

                Text(
                  'Hemos enviado un código de 6 dígitos a',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                      ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: sectionSpacing.clamp(2.0, 4.0)),

                Text(
                  widget.phoneNumber,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: formSpacing.clamp(16.0, 32.0)),

                // Campo OTP
                TextFormField(
                  controller: _otpController,
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 8,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Código de Verificación',
                    hintText: '123456',
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingresa el código de verificación';
                    }
                    if (value.length != 6) {
                      return 'El código debe tener 6 dígitos';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    // Auto-submit cuando se completen 6 dígitos
                    if (value.length == 6) {
                      _handleVerifyOtp();
                    }
                  },
                ),

                SizedBox(height: sectionSpacing.clamp(12.0, 20.0)),

                // Botón de verificación
                ElevatedButton(
                  onPressed: _isLoading ? null : _handleVerifyOtp,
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
                          'Verificar Código',
                          style: TextStyle(fontSize: 16),
                        ),
                ),

                SizedBox(height: sectionSpacing.clamp(8.0, 16.0)),

                // Reenviar código
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    Text(
                      '¿No recibiste el código? ',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    if (_canResend)
                      TextButton(
                        onPressed: _handleResendOtp,
                        child: const Text('Reenviar'),
                      )
                    else
                      Text(
                        'Reenviar en ${_resendCountdown}s',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                  ],
                ),

                SizedBox(height: sectionSpacing.clamp(4.0, 8.0)),

                // Cambiar número - Hide when keyboard is visible and space is constrained
                if (!isKeyboardVisible || availableHeight > 500)
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                    child: const Text('Cambiar número de teléfono'),
                  ),

                SizedBox(height: sectionSpacing.clamp(8.0, 16.0)),

                // Información de seguridad - Show only when there's enough space
                if (!isKeyboardVisible || availableHeight > 600)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.security,
                          color: Colors.blue[700],
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Tu información está protegida con encriptación de extremo a extremo',
                            style: TextStyle(
                              color: Colors.blue[700],
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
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

  Future<void> _handleVerifyOtp() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final otpCode = _otpController.text.trim();

      final response = widget.isRegistration
          ? await AuthService.instance.verifyPhoneRegistration(otpCode: otpCode)
          : await AuthService.instance.verifyPhoneLogin(otpCode: otpCode);

      if (response.success) {
        // Actualizar estado de autenticación
        ref.read(authProvider.notifier).setUser(response.user);

        // Navegar a pantalla principal
        if (mounted) {
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/home',
            (route) => false,
          );
        }
      } else {
        // Mostrar error
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text(response.error ?? 'Código de verificación inválido'),
              backgroundColor: Colors.red,
            ),
          );

          // Limpiar campo OTP para permitir reintento
          _otpController.clear();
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

        // Limpiar campo OTP para permitir reintento
        _otpController.clear();
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleResendOtp() async {
    try {
      final response = widget.isRegistration
          ? await AuthService.instance.registerWithPhone(
              phoneNumber: widget.phoneNumber,
              acceptTerms: true,
              acceptPrivacy: true,
            )
          : await AuthService.instance.loginWithPhone(
              phoneNumber: widget.phoneNumber,
            );

      if (response.success) {
        // Reiniciar timer
        _startResendTimer();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Código reenviado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.error ?? 'Error al reenviar código'),
              backgroundColor: Colors.red,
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
    }
  }
}
