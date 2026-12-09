# DIMUSIC (UAS Mobile Programming PRACTICUM)

Aplikasi pemutar musik modern berbasis Flutter yang memungkinkan pengguna masuk/daftar akun, memilih selera artis favorit, mencari serta memutar lagu dan album dari YouTube Music secara *real-time*, membaca lirik tersinkronisasi, dan mengelola koleksi playlist maupun lagu favorit.

## 🖼️ *App Preview*

<table>
  <tr>
    <th align="center">Login &amp; Guest</th>
    <th align="center">Onboarding Artis</th>
    <th align="center">Home Page</th>
    <th align="center">Music Search</th>
  </tr>
  <tr>
    <td align="center"><img src="assets/loginpage.png" alt="Login" width="200" /></td>
    <td align="center"><img src="assets/tastepicker.png" alt="TastePicker" width="200" /></td>
    <td align="center"><img src="assets/home.png" alt="Home" width="200" /></td>
    <td align="center"><img src="assets/musicpage.png" alt="Search" width="200" /></td>
  </tr>
  <tr>
    <th align="center">Music Player</th>
    <th align="center">Synced Lyrics</th>
    <th align="center">Playlists Collection</th>
    <th align="center">Profile Page</th>
  </tr>
  <tr>
    <td align="center"><img src="assets/musicplayerpage.png" alt="MusicPlayer" width="200" /></td>
    <td align="center"><img src="assets/lyricspage.png" alt="Lyrics" width="200" /></td>
    <td align="center"><img src="assets/playlistpage.png" alt="Playlists" width="200" /></td>
    <td align="center"><img src="assets/profilepage.png" alt="Profile" width="200" /></td>
  </tr>
</table>

---

**Fitur utama**
- Sistem autentikasi (**Login**, **Register**, dan mode **Tamu / Guest**) lengkap dengan layar **Onboarding Pilih Artis Favorit** serta isolasi playlist dan lagu disukai per akun.
- Cari dan eksplorasi lagu serta album secara *real-time* menggunakan **YouTube Music API** (`dart_ytmusic_api`).
- Memutar audio musik melalui **YouTube IFrame Player API** pada *Full Player* maupun *Floating Mini-Player*, dilengkapi mode **Shuffle**, **Repeat (`Off` / `All` / `One`)**, serta kontrol notifikasi Android.
- Penampil **Synced Lyrics (Karaoke Mode)** dengan sistem fallback bertingkat (**LRCLIB API** $\rightarrow$ **YouTube Music Lyrics** $\rightarrow$ **Lyrics.ovh**) yang menyorot baris aktif dan dapat diketuk untuk melompat ke detik lagu.
- Halaman **Koleksi & Playlist** multi-playlist dengan pencarian, filter tab, akses cepat *Lagu Disukai* & *Baru Diputar*, serta halaman **Profil** dengan pengaturan **Light/Dark Mode**.
- Navigasi modern **Liquid Glass Bottom Navigation Bar** berbasis fragment shader GLSL dengan animasi *spring* dan efek *frosted glass*.

**Struktur singkat**
- Kode utama aplikasi berada di folder `lib/`, dan paket lokal navigasi kaca berada di `packages/liquid_glass_bottom_navbar_plus/`.
- Service API katalog & lirik: `lib/services/ytmusic_api.dart` dan `lib/services/lyrics_api.dart`.
- Model data & state management: `lib/models/song_model.dart`, `lib/models/auth_manager.dart`, `lib/models/player_manager.dart`, `lib/models/playlist_manager.dart`, dan `lib/models/like_manager.dart`.
- Halaman UI berada di `lib/pages/` (`login_page.dart`, `taste_picker_page.dart`, `home_pages.dart`, `music_pages.dart`, `music_player_page.dart`, `playlist_page.dart`, `profile_page.dart`, `like_pages.dart`) dan widget pendukung di `lib/widget/`.

**Daftar Endpoint API yang digunakan**
- **YouTube Music InnerTube API** (`dart_ytmusic_api`):
  - Mengambil daftar lagu populer, lagu artis, detail album, serta lirik YouTube Music di `lib/services/ytmusic_api.dart`.
- **YouTube IFrame Player API** (untuk streaming pemutaran audio):
  - URL Library: `https://www.youtube.com/iframe_api`
  - Implementasi player berjalan pada background WebView di `lib/models/player_manager.dart`.
- **LRCLIB API** (pencarian lirik utama & lirik tersinkronisasi):
  - Method: `GET`
  - Endpoint: `https://lrclib.net/api/search`
  - Parameter penting: `artist_name`, `track_name`, atau `q` (pencarian umum)
  - Contoh request:
    - `https://lrclib.net/api/search?artist_name=Tulus&track_name=Hati-Hati%20di%20Jalan`
  - Response: JSON array berisi `plainLyrics` dan `syncedLyrics` berformat timestamp `[mm:ss.xx]`.
- **Lyrics.ovh API** (fallback lirik cadangan):
  - Method: `GET`
  - Endpoint: `https://api.lyrics.ovh/v1/{artist}/{title}`
  - Contoh request:
    - `https://api.lyrics.ovh/v1/Coldplay/Yellow`

Catatan: Implementasi lirik multi-provider berada di `lib/services/lyrics_api.dart` (`LyricsApi.findRich`) dan katalog musik berada di `lib/services/ytmusic_api.dart`.

**Cara Instalasi & Menjalankan (Windows)**
Prasyarat:
- Install Flutter SDK dan tambahkan ke `PATH`. Ikuti panduan resmi di https://docs.flutter.dev/get-started/install/windows
- Install Android Studio (atau gunakan perangkat/emulator Android lain) dan buat emulator/aktifkan opsi developer pada perangkat fisik.
- Pastikan `flutter` tersedia di terminal PowerShell.

Langkah menjalankan proyek:
1. Buka terminal di root proyek (folder yang berisi `pubspec.yaml`).
2. Ambil dependensi:

```powershell
flutter pub get
```

3. Menjalankan aplikasi pada emulator atau perangkat Android terhubung:

```powershell
flutter run -d emulator-5554
```

4. (Opsional) Membangun APK release:

```powershell
flutter build apk --release
```

Tips debug:
- Jalankan `flutter doctor` untuk memeriksa environment dan komponen yang hilang.
- Pastikan menjalankan pada target Android (emulator/HP), karena pemutar `webview_flutter` tidak mendukung target Windows Desktop.
- Jika ada masalah koneksi ke YouTube Music atau LRCLIB API, periksa koneksi internet serta tarik layar ke bawah (*Pull-to-Refresh*) atau tekan tombol **Coba lagi**.

**Kontribusi & Lisensi**
- Proyek ini dibuat sebagai tugas UAS mata kuliah Mobile Programming.
