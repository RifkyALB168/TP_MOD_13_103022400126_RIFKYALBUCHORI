# Direktori Pengguna · Modul 13

Aplikasi Flutter untuk Android yang menyimpan profil ke Firebase Cloud Firestore dan menampilkan daftar secara real-time.

- [Controller](lib/controller.dart) membaca koleksi lewat `StreamUsers()` dan menyimpan dokumen lewat `createUsers()`.
- [Layar daftar dan formulir](lib/users_page.dart) memakai `TextField` untuk input dan `StreamBuilder` untuk menampilkan perubahan secara real-time.
- Koleksi `profil_pengguna` berisi `nama` (wajib), `catatan` (opsional), dan `dibuatPada` (waktu server).

## Menjalankan demo di emulator Android

Siapkan Flutter, emulator Android, Node.js dengan `npx`, dan JDK yang tersedia di `PATH`. Jalankan Firebase Local Emulator Suite di terminal tersendiri dan biarkan prosesnya aktif.

```sh
npx --yes firebase-tools emulators:start --only auth,firestore --project demo-direktori-pengguna
```

Tunggu pesan **All emulators ready** sebelum menjalankan aplikasi. Jika aplikasi sudah menampilkan pesan gagal terhubung, tekan **Coba lagi** setelah Firebase Local Emulator Suite siap.

```sh
flutter pub get
flutter devices
flutter run -d <id-emulator-android>
```

Aplikasi memakai `10.0.2.2` untuk menjangkau Firebase lokal dari emulator Android. Emulator Suite UI di `http://localhost:4000` menampilkan dokumen yang sama di tab **Firestore**. Untuk mencoba sinkronisasi, simpan profil dari aplikasi, lalu tambahkan dokumen dengan tiga field yang sama dari Emulator Suite UI. Daftar di aplikasi akan diperbarui otomatis.

Untuk perangkat Android fisik yang tersambung melalui ADB, teruskan port Firebase dengan `adb reverse tcp:8080 tcp:8080` dan `adb reverse tcp:9099 tcp:9099`, lalu tambahkan `--dart-define=FIREBASE_EMULATOR_HOST=127.0.0.1` pada perintah `flutter run`.

## Menghubungkan Firebase Cloud

1. Daftarkan aplikasi Android dengan package ID `com.rifkyalb.direktori_pengguna` di proyek Firebase. Buat database Cloud Firestore dan aktifkan **Authentication → Sign-in method → Anonymous**.
2. Masuk dengan `npx --yes firebase-tools login`, lalu terapkan [aturan Firestore](firestore.rules) dengan `npx --yes firebase-tools deploy --only firestore:rules --project <project-id>`. Aturan demo memberi semua sesi anonim yang masuk akses baca ke koleksi bersama. Gunakan data contoh.
3. Buat `firebase.android.json` di root proyek. Isi konfigurasi aplikasi Android dari Firebase Console atau dari `google-services.json`. Ambil nilai aplikasi yang cocok dengan package ID di atas.

```json
{
  "FIREBASE_EMULATOR": "false",
  "FIREBASE_API_KEY": "<current_key>",
  "FIREBASE_APP_ID": "<mobilesdk_app_id>",
  "FIREBASE_SENDER_ID": "<project_number>",
  "FIREBASE_PROJECT_ID": "<project_id>"
}
```

```sh
flutter run -d <id-perangkat-android> --dart-define-from-file=firebase.android.json
```

Dokumentasi resmi. [Firebase untuk Flutter](https://firebase.google.com/docs/flutter/setup) · [Cloud Firestore Emulator](https://firebase.google.com/docs/emulator-suite/connect_firestore)
