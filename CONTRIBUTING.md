# Contributing to FinTrack

Terima kasih atas minat Anda untuk berkontribusi pada FinTrack.

## Cara Berkontribusi

1. Fork repository ini.
2. Buat branch fitur: `git checkout -b fitur/nama-fitur`.
3. Pastikan environment Flutter sudah terpasang.
4. Install dependency: `flutter pub get`.
5. Jalankan code generation jika mengubah database Drift: `dart run build_runner build --delete-conflicting-outputs`.
6. Lakukan perubahan dengan mengikuti arsitektur feature-first.
7. Jalankan pemeriksaan:
   - `flutter analyze`
   - `flutter test`
8. Commit perubahan dengan pesan yang jelas.
9. Buka Pull Request dan jelaskan perubahan Anda.

## Pedoman Kode

- Gunakan Dart/Flutter best practices.
- Pisahkan data, domain, dan presentation.
- Hindari business logic di widget.
- Tambahkan validasi dan error handling.
- Pastikan fitur baru memiliki test yang relevan.

## Pelaporan Bug

Sertakan:
- Langkah reproduksi.
- Perilaku yang diharapkan.
- Perilaku aktual.
- Versi Flutter/Dart.
- Platform dan perangkat.
