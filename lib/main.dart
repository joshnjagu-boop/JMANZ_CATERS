import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'configs/app_constants.dart';
import 'configs/app_routes.dart';
import 'configs/app_theme.dart';
import 'controllers/auth_controller.dart';
import 'controllers/cart_controller.dart';
import 'controllers/dish_controller.dart';
import 'controllers/order_controller.dart';
import 'views/dashboard_view.dart';
import 'views/forgot_password_view.dart';
import 'views/login_view.dart';
import 'views/register_view.dart';
import 'views/splash_view.dart';

void main() => runApp(
  MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AuthController()),
      ChangeNotifierProvider(create: (_) => DishController()),
      ChangeNotifierProvider(create: (_) => CartController()),
      ChangeNotifierProvider(create: (_) => OrderController()),
    ],
    child: const JmanzApp(),
  ),
);

class JmanzApp extends StatelessWidget {
  const JmanzApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      initialRoute: AppRoutes.splash,
      routes: {
        AppRoutes.splash: (_) => const SplashView(),
        AppRoutes.login: (_) => const LoginView(),
        AppRoutes.register: (_) => const RegisterView(),
        AppRoutes.dashboard: (_) => const DashboardView(),
        AppRoutes.forgotPassword: (_) => const ForgotPasswordView(),
      },
    );
  }
}
