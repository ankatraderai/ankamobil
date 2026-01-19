import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';

/// Widget de botón de logout reutilizable
class LogoutButton extends ConsumerWidget {
  final String? text;
  final IconData? icon;
  final bool showIcon;
  final bool showText;
  final Color? color;
  final VoidCallback? onLogoutSuccess;

  const LogoutButton({
    super.key,
    this.text,
    this.icon,
    this.showIcon = true,
    this.showText = true,
    this.color,
    this.onLogoutSuccess,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.error;

    return ListTile(
      leading: showIcon
          ? Icon(
              icon ?? Icons.logout,
              color: effectiveColor,
            )
          : null,
      title: showText
          ? Text(
              text ?? 'Cerrar Sesión',
              style: TextStyle(color: effectiveColor),
            )
          : null,
      subtitle: showText ? const Text('Salir de la aplicación') : null,
      onTap: () => _showLogoutDialog(context, ref),
    );
  }

  /// Muestra el diálogo de confirmación para cerrar sesión
  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cerrar Sesión'),
          content: const Text(
            '¿Estás seguro de que quieres cerrar sesión? '
            'Tendrás que volver a iniciar sesión para acceder a la aplicación.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Cerrar diálogo
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Cerrar diálogo
                await _performLogout(context, ref);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Cerrar Sesión'),
            ),
          ],
        );
      },
    );
  }

  /// Realiza el logout y navega a la pantalla de autenticación
  Future<void> _performLogout(BuildContext context, WidgetRef ref) async {
    // Mostrar indicador de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    try {
      // Realizar logout
      await ref.read(authProvider.notifier).signOut();

      // Cerrar indicador de carga
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Ejecutar callback si se proporciona
      onLogoutSuccess?.call();

      // Navegar a la pantalla de autenticación
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/auth',
          (route) => false,
        );
      }
    } catch (e) {
      // Cerrar indicador de carga
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      // Mostrar error
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cerrar sesión: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

/// Widget de botón de logout simple (solo icono)
class LogoutIconButton extends ConsumerWidget {
  final Color? color;
  final double? size;
  final VoidCallback? onLogoutSuccess;

  const LogoutIconButton({
    super.key,
    this.color,
    this.size,
    this.onLogoutSuccess,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final effectiveColor = color ?? theme.colorScheme.error;

    return IconButton(
      icon: Icon(
        Icons.logout,
        color: effectiveColor,
        size: size,
      ),
      tooltip: 'Cerrar Sesión',
      onPressed: () => _showLogoutDialog(context, ref),
    );
  }

  /// Muestra el diálogo de confirmación para cerrar sesión
  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cerrar Sesión'),
          content: const Text(
            '¿Estás seguro de que quieres cerrar sesión?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _performLogout(context, ref);
              },
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Cerrar Sesión'),
            ),
          ],
        );
      },
    );
  }

  /// Realiza el logout
  Future<void> _performLogout(BuildContext context, WidgetRef ref) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );

    try {
      await ref.read(authProvider.notifier).signOut();

      if (context.mounted) {
        Navigator.of(context).pop();
      }

      onLogoutSuccess?.call();

      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil(
          '/auth',
          (route) => false,
        );
      }
    } catch (e) {
      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cerrar sesión: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}
