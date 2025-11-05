import 'package:get/get.dart';
import 'package:test_tecnico/pages/bienvenida_screen.dart';
import 'package:test_tecnico/pages/inicio_screen.dart';
import 'package:test_tecnico/pages/post_detalles_screen.dart';
import '../pages/login_screen.dart';
import '../pages/splash_screen.dart';
import '../middlewares/auth_middleware.dart';

class Routes {
static const String _splash = "/";
static const String _bienvenida = "/bienvenida";
static const String _login = "/login";

static const String _home = "/home";
static const String _postDetalle = "/home/post_detalle";

static String getSplashRoute() => _splash;
static String getBienvenidaRoute() => _bienvenida;
static String getLoginRoute() => _login;
static String getHomeRoute() => _home;
static String getPostDetalleRoute() => _postDetalle;

static List<GetPage> routes = [
    GetPage(
      name: getSplashRoute(),
      page: () => const SplashScreen(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: getBienvenidaRoute(),
      page: () => const BienvenidaScreen(),
      transition: Transition.fadeIn,
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: getLoginRoute(),
      page: () => const LoginScreen(),
      transition: Transition.rightToLeft,
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: getHomeRoute(),
      page: () => const InicioScreen(),
      transition: Transition.rightToLeft,
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: getPostDetalleRoute(),
      page: () => const PostDetallesScreen(),
      transition: Transition.rightToLeft,
      middlewares: [AuthMiddleware()],
    ),
  ];
}
