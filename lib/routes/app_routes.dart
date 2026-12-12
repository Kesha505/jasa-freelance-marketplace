import 'package:material_ui/material_ui.dart';

import '../models/service_model.dart';
import '../screens/auth_gate.dart';
import '../screens/chat_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/order_detail_screen.dart';
import '../screens/order_form_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/rating_form_screen.dart';
import '../screens/register_screen.dart';
import '../screens/reset_password_screen.dart';
import '../screens/service_detail_screen.dart';
import '../screens/service_form_screen.dart';
import '../screens/verify_code_screen.dart';

/// Nama rute dan pabrik rute bernama untuk seluruh aplikasi.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String verifyCode = '/auth/verify-code';
  static const String resetPassword = '/auth/reset-password';
  static const String serviceDetail = '/service/detail';
  static const String serviceForm = '/service/form';
  static const String orderForm = '/order/form';
  static const String orderDetail = '/order/detail';
  static const String orderChat = '/order/chat';
  static const String ratingForm = '/order/rating';
  static const String profile = '/profile';

  /// Dipasang ke `MaterialApp.onGenerateRoute`.
  ///
  /// Argumen: detail menerima `int` (id jasa); form menerima `ServiceModel?`
  /// (null berarti tambah jasa baru).
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AuthGate(),
        );
      case register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterScreen(),
        );
      case forgotPassword:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ForgotPasswordScreen(),
        );
      case verifyCode:
        final args = settings.arguments;
        if (args is! VerifyCodeArgs) {
          return _errorRoute(settings, 'Data verifikasi tidak valid.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => VerifyCodeScreen(args: args),
        );
      case resetPassword:
        final email = settings.arguments;
        if (email is! String) {
          return _errorRoute(settings, 'Email tidak valid.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ResetPasswordScreen(email: email),
        );
      case serviceDetail:
        final id = settings.arguments;
        if (id is! int) {
          return _errorRoute(settings, 'ID jasa tidak valid.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ServiceDetailScreen(serviceId: id),
        );
      case serviceForm:
        final args = settings.arguments;
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (_) =>
              ServiceFormScreen(service: args is ServiceModel ? args : null),
        );
      case orderForm:
        final service = settings.arguments;
        if (service is! ServiceModel) {
          return _errorRoute(settings, 'Jasa tidak valid.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => OrderFormScreen(service: service),
        );
      case orderDetail:
        final id = settings.arguments;
        if (id is! int) {
          return _errorRoute(settings, 'ID pesanan tidak valid.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => OrderDetailScreen(orderId: id),
        );
      case orderChat:
        final id = settings.arguments;
        if (id is! int) {
          return _errorRoute(settings, 'ID pesanan tidak valid.');
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ChatScreen(orderId: id),
        );
      case ratingForm:
        final id = settings.arguments;
        if (id is! int) {
          return _errorRoute(settings, 'ID pesanan tidak valid.');
        }
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (_) => RatingFormScreen(orderId: id),
        );
      case profile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ProfileScreen(showAppBar: true),
        );
    }
    return _errorRoute(settings, 'Halaman tidak ditemukan.');
  }

  static Route<void> _errorRoute(RouteSettings settings, String message) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Kesalahan')),
        body: Center(child: Text(message)),
      ),
    );
  }
}
