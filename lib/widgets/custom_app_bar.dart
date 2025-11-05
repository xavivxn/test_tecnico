import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../routes/routes.dart';

class CustomAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final bool showLogout;
  final VoidCallback? onLogout;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showLogout = true,
    this.onLogout,
    this.actions,
    this.automaticallyImplyLeading = false,
  });

  void _defaultLogout(WidgetRef ref) {
    Get.dialog(
      AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro que deseas cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back(); // Cerrar dialog
              
              // Cerrar sesión con Firebase
              final authActions = ref.read(authActionsProvider);
              final success = await authActions.signOut();
              
              if (success) {
                Get.snackbar(
                  'Sesión cerrada',
                  'Has cerrado sesión exitosamente',
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.TOP,
                );
                Get.offAllNamed(Routes.getLoginRoute());
              } else {
                Get.snackbar(
                  'Error',
                  'Error al cerrar sesión',
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                  snackPosition: SnackPosition.TOP,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    List<Widget> appBarActions = [];

    // Agregar acciones personalizadas si existen
    if (actions != null) {
      appBarActions.addAll(actions!);
    }

    // Agregar botón de logout si está habilitado
    if (showLogout) {
      appBarActions.add(
        IconButton(
          onPressed: onLogout ?? () => _defaultLogout(ref),
          icon: const Icon(Icons.logout),
          tooltip: 'Cerrar Sesión',
        ),
      );
    }

    return AppBar(
      title: Text(title),
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Colors.white,
      automaticallyImplyLeading: automaticallyImplyLeading,
      actions: appBarActions.isNotEmpty ? appBarActions : null,
      elevation: 2,
      shadowColor: Colors.black.withOpacity(0.3),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}