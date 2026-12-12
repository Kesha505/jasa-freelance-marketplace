# Freelancer ID

**Marketplace Jasa Freelance** — aplikasi mobile Android berbasis Flutter untuk memesan jasa freelance dengan mekanisme *escrow* lokal, manajemen revisi, *auto-complete* 3 hari, perhitungan saldo freelancer, rating dan ulasan, serta chat sederhana per pesanan.

**Identitas Pengembang**
- **Nama:** Dewa Gede Dhalem Keshananda
- **NIM:** 2401020078

---

## Fitur

- **Pemisahan Peran (`Masuk sebagai`):**
  - Pilih peran **Pembeli** (isi nama) atau **Freelancer** (pilih nama freelancer yang tersedia di data jasa atau buat nama baru).
  - Sesi peran dan nama tersimpan di penyimpanan lokal (`shared_preferences`) dan dapat diganti melalui tombol **Ganti peran** di `AppBar`.
- **Katalog & Kelola Jasa:**
  - **Pembeli (tab Katalog):** melihat daftar jasa, pencarian berdasarkan judul atau nama freelancer, filter kategori (`Semua`, `Desain`, `Video`, `Penulisan`), melihat detail jasa dan ulasan, serta memesan jasa.
  - **Freelancer (tab Jasa Saya):** menambah, mengubah, dan menghapus jasa milik sendiri (jasa yang sudah memiliki riwayat pesanan tidak dapat dihapus).
- **Pesanan & Escrow:**
  - Pembeli membuat pesanan dengan catatan kebutuhan wajib (dana langsung berstatus ditahan, status `Sedang Dikerjakan`).
  - Freelancer mengirim atau mengirim ulang hasil pekerjaan (catatan/tautan wajib).
  - Pembeli menyetujui hasil atau meminta revisi (catatan wajib).
  - Rincian harga jasa, biaya platform, penerimaan freelancer, jumlah revisi, dan biaya revisi tambahan ditampilkan dalam kartu rincian.
  - Tersedia tombol **Majukan 3 hari** khusus mode debug (`kDebugMode`) pada pesanan berstatus `Hasil Dikirim` untuk menguji *auto-complete* saat demo.
- **Saldo Freelancer (tab Saldo):**
  - Menampilkan saldo tersedia, dana ditahan (*escrow*), total biaya platform, dan riwayat transaksi pesanan yang telah dilepas.
- **Rating & Ulasan:**
  - Pembeli dapat memberi rating bintang 1–5 dan ulasan wajib setelah pesanan selesai; rata-rata rating tampil di kartu jasa dalam format 1 desimal dengan koma (misalnya `4,3`).
- **Chat per Pesanan:**
  - Pembeli dan Freelancer dapat membuka ruang chat dari Detail Pesanan untuk mengirim dan melihat pesan secara kronologis yang tersimpan permanen di SQLite.

---

## Aturan Bisnis

Seluruh aturan bisnis didefinisikan terpusat di [`lib/services/business_rules.dart`](lib/services/business_rules.dart):

1. **Pembagian Dana & Escrow:** Biaya platform **10%** dan penerimaan bersih freelancer **90%** dihitung hanya dari harga dasar jasa (`base_price`).
2. **Biaya Revisi:** Maksimal **2 kali** revisi gratis per pesanan. Mulai revisi **ke-3 dan seterusnya** dikenakan biaya tambahan **Rp25.000** per revisi yang ditagihkan terpisah dari harga dasar jasa.
3. **Auto-Selesai 3 Hari:** Jika pesanan berstatus `delivered` tidak direspons pembeli selama minimal **3 hari** sejak `delivered_at` terakhir, pesanan otomatis berubah menjadi `auto_completed` dan dana dilepas ke saldo freelancer. Status `revision_requested` tidak pernah selesai otomatis.
4. **Rating & Format:** Rating hanya valid pada rentang **1–5**; rata-rata rating dibulatkan 1 angka di belakang koma (misalnya `4,3`), dan daftar kosong mengembalikan `0,0`.

---

## Struktur Folder

```text
lib/
├── main.dart
├── models/
│   ├── message_model.dart
│   ├── order_model.dart
│   ├── review_model.dart
│   └── service_model.dart
├── providers/
│   ├── app_provider.dart
│   ├── chat_provider.dart
│   ├── order_provider.dart
│   ├── service_provider.dart
│   └── session.dart
├── routes/
│   └── app_routes.dart
├── screens/
│   ├── auth_gate.dart
│   ├── balance_screen.dart
│   ├── catalog_screen.dart
│   ├── chat_screen.dart
│   ├── main_shell_screen.dart
│   ├── order_detail_screen.dart
│   ├── order_form_screen.dart
│   ├── orders_screen.dart
│   ├── rating_form_screen.dart
│   ├── role_select_screen.dart
│   ├── service_detail_screen.dart
│   └── service_form_screen.dart
├── services/
│   ├── business_rules.dart
│   └── database_service.dart
├── theme/
│   └── app_theme.dart
└── widgets/
    ├── note_dialog.dart
    ├── order_card.dart
    ├── receipt_card.dart
    ├── receipt_row.dart
    ├── service_card.dart
    ├── state_view.dart
    └── status_chip.dart
test/
├── business_rules_test.dart
├── order_rules_test.dart
└── service_form_rules_test.dart
assets/
└── fonts/
    ├── DMSans-Bold.ttf
    ├── DMSans-Medium.ttf
    ├── DMSans-Regular.ttf
    ├── DMSans-SemiBold.ttf
    ├── Fraunces_72pt-Bold.ttf
    ├── Fraunces_72pt-Regular.ttf
    └── Fraunces_72pt-SemiBold.ttf
screenshots/
```

---

## Cara Menjalankan

Pastikan Flutter SDK (stable) dan perangkat/emulator Android sudah siap, lalu jalankan:

```bash
flutter pub get
flutter run
```

## Cara Menjalankan Test

```bash
flutter analyze
flutter test
```

## Cara Build APK

```bash
flutter build apk --release
```

Berkas APK hasil build berada di `build/app/outputs/flutter-apk/app-release.apk`.

---

## Screenshots

| Layar | Berkas |
| --- | --- |
| Layar Masuk sebagai & Katalog Jasa | ![Layar Masuk sebagai](screenshots/01_katalog_jasa.png?v=2) ![Katalog Jasa](screenshots/01b_katalog_jasa.png) |
| Detail Jasa & Form Pesan | ![Detail Jasa & Form Pesan](screenshots/02_detail_dan_pesan.png?v=2) |
| Detail Pesanan, Revisi, & Chat | ![Detail Pesanan & Revisi](screenshots/03_detail_pesanan_dan_chat.png?v=2) ![Buka Chat & Riwayat Aktivitas](screenshots/03b_riwayat_dan_chat.png?v=2) |
| Tab Saldo Freelancer & Riwayat Transaksi | ![Tab Saldo Freelancer & Riwayat Transaksi](screenshots/04_saldo_freelancer.png?v=2) |
