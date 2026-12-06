import 'package:flutter/foundation.dart';

/// Peran aktif pengguna pada aplikasi.
enum UserRole {
  buyer('Pembeli'),
  freelancer('Freelancer');

  const UserRole(this.label);

  final String label;
}

/// Menyimpan state global aplikasi: peran aktif (Pembeli atau Freelancer).
class AppProvider extends ChangeNotifier {
  UserRole _role = UserRole.buyer;

  UserRole get role => _role;
  bool get isBuyer => _role == UserRole.buyer;
  bool get isFreelancer => _role == UserRole.freelancer;

  /// Mengganti peran aktif dan memberi tahu seluruh listener.
  void setRole(UserRole role) {
    if (_role == role) {
      return;
    }
    _role = role;
    notifyListeners();
  }
}
