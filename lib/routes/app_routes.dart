import 'package:material_ui/material_ui.dart';

import '../models/service_model.dart';
import '../screens/main_shell_screen.dart';
import '../screens/service_detail_screen.dart';
import '../screens/service_form_screen.dart';

/// Nama rute dan pabrik rute bernama untuk seluruh aplikasi.
class AppRoutes {
  AppRoutes._();

  static const String home = '/';
  static const String serviceDetail = '/service/detail';
  static const String serviceForm = '/service/form';

  /// Dipasang ke `MaterialApp.onGenerateRoute`.
  ///
  /// Argumen: detail menerima `int` (id jasa); form menerima `ServiceModel?`
  /// (null berarti tambah jasa baru).
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShellScreen(),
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
