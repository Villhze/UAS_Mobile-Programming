# DiMusic

Aplikasi Flutter untuk mencari dan memutar lagu publik dari [Audius](https://docs.audius.co/api/). Home menampilkan lagu populer mingguan dan album dari artis di daftar tersebut. Favorit dan playlist tersedia selama sesi aplikasi.

## Menjalankan

```powershell
flutter pub get
flutter run
```

Katalog publik dapat diakses tanpa Client ID. Ketika pemutar dibuka, DiMusic mencari lirik di [LRCLIB](https://lrclib.net/docs) berdasarkan judul, artis, dan durasi. Ketersediaan lirik bergantung pada kecocokan rekaman. Pemutaran tetap berjalan saat lirik tidak ditemukan.

Proyek UAS Mobile Programming.
