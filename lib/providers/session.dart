import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_provider.dart';
import 'order_provider.dart';
import 'service_provider.dart';

/// Menyegarkan seluruh provider data untuk pengguna ([role], [name]).
///
/// Dipanggil saat masuk dan saat sesi tersimpan dipulihkan, sehingga tidak
/// ada data pengguna sebelumnya yang tersisa di tab mana pun.
void applySession(BuildContext context, UserRole? role, String? name) {
  context.read<ServiceProvider>().configure(
        owner: role == UserRole.freelancer ? name : null,
      );
  context.read<OrderProvider>().configure(role: role, name: name);
}
