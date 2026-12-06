import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../providers/session.dart';
import '../widgets/state_view.dart';
import 'main_shell_screen.dart';
import 'role_select_screen.dart';

/// Pintu masuk aplikasi: memulihkan sesi tersimpan lalu memilih layar awal.
///
/// - Belum ada sesi: layar "Masuk sebagai".
/// - Sudah ada sesi: shell sesuai peran. Shell diberi key sesi sehingga
///   seluruh tab dibangun ulang saat peran atau nama berganti.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final app = context.read<AppProvider>();
    await app.load();
    if (!mounted) {
      return;
    }
    if (app.isSignedIn) {
      // Memuat data pengguna sekaligus menjalankan cek auto-selesai.
      applySession(context, app.role, app.userName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();

    if (!app.isLoaded) {
      return Scaffold(
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: StateView.loading(
              title: 'Membuka aplikasi',
              message: 'Memulihkan sesi terakhir.',
            ),
          ),
        ),
      );
    }
    if (!app.isSignedIn) {
      return const RoleSelectScreen();
    }
    return MainShellScreen(
      key: ValueKey<String>('${app.role!.name}:${app.userName}'),
    );
  }
}
