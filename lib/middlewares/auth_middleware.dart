import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/auth_service.dart';
import '../routes/routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    // Si no hay ruta, no hacer nada
    if (route == null) return null;
    
    // Verificar si el usuario está autenticado
    if (!AuthService.isAuthenticated) {
      // Si no está autenticado y trata de acceder a una ruta protegida
      if (route == Routes.getHomeRoute() || 
          route == Routes.getPostDetalleRoute()) {
        // Redirigir al login
        return RouteSettings(name: Routes.getLoginRoute());
      }
    } else {
      // Si está autenticado y trata de acceder al login o bienvenida
      if (route == Routes.getLoginRoute() || 
          route == Routes.getBienvenidaRoute()) {
        // Redirigir al inicio
        return RouteSettings(name: Routes.getHomeRoute());
      }
    }
    
    // Si no necesita redirección, permitir el acceso normal
    return null;
  }
}