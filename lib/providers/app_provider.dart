import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Peran aktif pengguna pada aplikasi.
enum UserRole {
  buyer('Pembeli'),
  freelancer('Freelancer');

  const UserRole(this.label);

  final String label;

  static UserRole? fromName(String? name) {
    for (final role in UserRole.values) {
      if (role.name == name) {
        return role;
      }
    }
    return null;
  }
}

/// Menyimpan sesi aktif (peran dan nama) dan mempertahankannya di
/// penyimpanan lokal. Tidak ada password: ini hanya identitas demo.
class AppProvider extends ChangeNotifier {
  static const String _prefRole = 'session_role';
  static const String _prefName = 'session_name';

  bool _loaded = false;
  UserRole? _role;
  String? _userName;

  /// Apakah sesi tersimpan sudah selesai dibaca dari penyimpanan lokal.
  bool get isLoaded => _loaded;

  UserRole? get role => _role;
  String? get userName => _userName;
  bool get isSignedIn => _role != null && (_userName?.isNotEmpty ?? false);
  bool get isBuyer => _role == UserRole.buyer;
  bool get isFreelancer => _role == UserRole.freelancer;

  /// Membaca sesi terakhir dari penyimpanan lokal.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final role = UserRole.fromName(prefs.getString(_prefRole));
      final name = prefs.getString(_prefName)?.trim();
      if (role != null && name != null && name.isNotEmpty) {
        _role = role;
        _userName = name;
      }
    } catch (e) {
      debugPrint('Gagal membaca sesi: $e');
    }
    _loaded = true;
    notifyListeners();
  }

  /// Masuk sebagai [role] dengan [name]; sesi disimpan di perangkat.
  Future<void> signIn(UserRole role, String name) async {
    _role = role;
    _userName = name.trim();
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefRole, role.name);
      await prefs.setString(_prefName, _userName!);
    } catch (e) {
      debugPrint('Gagal menyimpan sesi: $e');
    }
  }

  /// Keluar dari peran aktif dan menghapus sesi tersimpan.
  Future<void> signOut() async {
    _role = null;
    _userName = null;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefRole);
      await prefs.remove(_prefName);
    } catch (e) {
      debugPrint('Gagal menghapus sesi: $e');
    }
  }
}
