<h1 align="center">🌍 Earthquake Tracker</h1>

<p align="center">
  Pantau gempa terbaru di seluruh dunia secara real-time, lengkap dengan filter, pencarian, detail kejadian, dan <b>halaman statistik gempa</b>.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.22%2B-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-3.4%2B-0175C2?logo=dart&logoColor=white">
  <img alt="Material 3" src="https://img.shields.io/badge/UI-Material%203-6750A4?logo=materialdesign&logoColor=white">
  <img alt="Data" src="https://img.shields.io/badge/data-USGS%20API-d84315">
  <img alt="Platform" src="https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white">
</p>

<p align="center">
  <img src="docs/screenshots/01-beranda.png" width="180" alt="Beranda">
  &nbsp;
  <img src="docs/screenshots/02-detail.png" width="180" alt="Detail gempa">
  &nbsp;
  <img src="docs/screenshots/04-statistik-atas.png" width="180" alt="Statistik gempa">
  &nbsp;
  <img src="docs/screenshots/07-error.png" width="180" alt="Kondisi error">
</p>

<p align="center">
  <sub>Beranda · Detail gempa · Statistik gempa · Kondisi error</sub>
</p>

---

## 📖 Daftar Isi

- [Tentang Aplikasi](#-tentang-aplikasi)
- [Fitur](#-fitur)
- [Halaman Statistik Gempa (UAS)](#-halaman-statistik-gempa-uas)
- [Cara Kerja](#-cara-kerja)
- [Penanganan Error dan Data Kosong](#-penanganan-error-dan-data-kosong)
- [Teknologi](#-teknologi)
- [Struktur Proyek](#-struktur-proyek)
- [Menjalankan Aplikasi](#-menjalankan-aplikasi)
- [Pengujian](#-pengujian)
- [Batasan dan Rencana Pengembangan](#-batasan-dan-rencana-pengembangan)
- [Sumber Data](#-sumber-data)
- [Pembuat](#-pembuat)

## 🎯 Tentang Aplikasi

Indonesia berada di pertemuan tiga lempeng tektonik utama (Indo-Australia, Eurasia, dan Pasifik), sehingga informasi gempa yang cepat dan mudah dipahami sangat penting.

**Earthquake Tracker** mengambil data kejadian gempa dari [USGS Earthquake Catalog API](https://earthquake.usgs.gov/fdsnws/event/1/), mengubah respons GeoJSON menjadi objek Dart, lalu menampilkannya sebagai daftar yang mudah dipindai: magnitudo di dalam lingkaran berwarna, lokasi, waktu relatif, dan kedalaman.

Proyek ini dikembangkan dalam dua tahap untuk mata kuliah **Pemrograman Mobile**:

| Tahap | Fokus |
|---|---|
| **UTS** | Request HTTP, konversi JSON ke model, serta penanganan *loading*, sukses, dan error dengan `FutureBuilder`. |
| **UAS** | Halaman baru **Statistik Gempa**, navigasi antarhalaman, dan pengujian unit serta widget. |

## ✨ Fitur

| Fitur | Keterangan |
|---|---|
| 📋 **Daftar gempa** | Magnitudo, lokasi, waktu relatif, dan kedalaman. Warna mengikuti kekuatan gempa. Ikon gelombang muncul jika USGS menandai potensi tsunami. |
| 📊 **Ringkasan** | Jumlah gempa, magnitudo terbesar, dan rata-rata magnitudo dari data yang sedang tampil. |
| 🎚️ **Filter** | Periode (1 jam, 24 jam, 7 hari, 30 hari), magnitudo minimum (semua, M2.5+, M4.5+, M6+), dan wilayah Indonesia. Filter dikirim ke API sebagai parameter query. |
| 🔍 **Cari dan urutkan** | Cari berdasarkan nama lokasi; urutkan berdasarkan waktu, magnitudo, atau kedalaman. Diproses di sisi aplikasi. |
| 🧾 **Detail gempa** | Koordinat, tipe magnitudo, status tsunami, jumlah laporan dirasakan (*felt*), level PAGER, signifikansi, dan tautan ke halaman USGS. |
| 🔄 **Status data** | Indikator loading, pesan error dengan tombol **Coba lagi**, tampilan data kosong, dan tarik ke bawah untuk memuat ulang. |

### Skala warna magnitudo

| Magnitudo | Kategori | Warna |
|---|---|---|
| < 2.0 | Sangat kecil | 🟢 Hijau |
| 2.0 – 3.9 | Kecil | 🟡 Hijau kekuningan |
| 4.0 – 4.9 | Ringan | 🟠 Kuning tua |
| 5.0 – 5.9 | Sedang | 🟠 Oranye |
| 6.0 – 6.9 | Kuat | 🔴 Merah |
| ≥ 7.0 | Sangat kuat | 🔴 Merah tua |

## 📈 Halaman Statistik Gempa (UAS)

`StatistikScreen` dibuka dari beranda lewat **ikon grafik** di AppBar atau chip **Statistik** di baris filter. Halaman ini membawa filter yang sedang aktif (periode, magnitudo minimum, Indonesia), mengambil data dari USGS, lalu mengolahnya di sisi aplikasi menjadi:

| Bagian | Isi |
|---|---|
| **Ringkasan** | Total gempa, gempa terkuat, rata-rata magnitudo, rata-rata kedalaman, dan jumlah peringatan tsunami. |
| **Distribusi magnitudo** | Jumlah gempa pada enam kelas kekuatan, dengan warna yang sama seperti di beranda. |
| **Distribusi kedalaman** | Dangkal (< 70 km), menengah (70–300 km), dan dalam (> 300 km). |
| **Frekuensi waktu** | Diagram batang per jam (periode hingga 24 jam) atau per hari (7 dan 30 hari). |
| **Wilayah teratas** | Lima wilayah dengan gempa terbanyak; pada filter Indonesia dikelompokkan per lokasi terdekat. |
| **5 gempa terkuat** | Dapat diketuk untuk membuka `DetailScreen`. |

Halaman ini memiliki filter sendiri, mendukung tarik-untuk-muat-ulang, dan menampilkan status loading, error, serta data kosong. Jika data mencapai batas **2000 gempa**, muncul catatan bahwa statistik hanya mencakup gempa terbaru.

> 💡 Diagram dibuat dari widget bawaan Flutter (`LinearProgressIndicator`, `FractionallySizedBox`, `Row`) dan perhitungan memakai Dart murni, tanpa package grafik tambahan. Aplikasi tetap ringan dan logikanya bisa diuji tanpa perangkat.

### Tangkapan layar

| Beranda | Detail gempa | Navigasi ke statistik |
|:---:|:---:|:---:|
| <img src="docs/screenshots/01-beranda.png" width="200"> | <img src="docs/screenshots/02-detail.png" width="200"> | <img src="docs/screenshots/03-navigasi-statistik.png" width="200"> |

| Statistik (atas) | Statistik (bawah) | Loading | Error |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/04-statistik-atas.png" width="160"> | <img src="docs/screenshots/05-statistik-bawah.png" width="160"> | <img src="docs/screenshots/06-loading.png" width="160"> | <img src="docs/screenshots/07-error.png" width="160"> |

### Alur navigasi

```mermaid
flowchart LR
    H[HomeScreen] -->|ikon / chip Statistik| S[StatistikScreen]
    H -->|ketuk gempa| D[DetailScreen]
    S -->|ketuk gempa terkuat| D
    D -->|kembali| S
    S -->|kembali| H
```

## ⚙️ Cara Kerja

```mermaid
flowchart LR
    A[HomeScreen] -->|filter berubah| B[UsgsService]
    B -->|GET ?format=geojson&...| C[(USGS API)]
    C -->|GeoJSON| B
    B -->|jsonDecode + fromJson| D["List&lt;Earthquake&gt;"]
    D --> E{FutureBuilder}
    E -->|menunggu| F[Loading]
    E -->|ApiException| G[Error + Coba lagi]
    E -->|kosong| K[Data kosong]
    E -->|data| H[Daftar + ringkasan]
    H -->|ikon Statistik| I[StatistikScreen]
    I -->|fetchStatistics| B
    B -->|EarthquakeStats.fromQuakes| J[Ringkasan, distribusi, grafik]
```

Setiap perubahan filter membuat `Future` baru, dan `FutureBuilder` membangun ulang tampilan sesuai statusnya (menunggu, error, kosong, atau berhasil).

## 🛡️ Penanganan Error dan Data Kosong

`UsgsService` mengubah semua kegagalan menjadi `ApiException` dengan pesan berbahasa Indonesia, lalu ditampilkan oleh widget `MessageView` beserta tombol aksi.

| Kondisi | Penyebab | Tampilan |
|---|---|---|
| Tanpa internet | `SocketException` | "Tidak ada koneksi internet. Periksa jaringan Anda." + **Coba lagi** |
| Gagal terhubung | `ClientException` | "Gagal terhubung ke server USGS." |
| Timeout | Lebih dari 20 detik | "Permintaan melebihi batas waktu. Coba lagi." |
| Status HTTP selain 200/204 | Error server | "Server USGS merespons dengan kode ...". |
| JSON tidak valid | `FormatException` / `TypeError` | "Format data dari server tidak valid." |
| **Data kosong** | Status `204` (filter tanpa hasil) | "Tidak ada gempa yang sesuai dengan filter." — bukan error |

## 🧰 Teknologi

| Teknologi | Dipakai untuk |
|---|---|
| [Flutter](https://flutter.dev) & [Dart](https://dart.dev) | Framework dan bahasa (Material 3) |
| [`http`](https://pub.dev/packages/http) | Request ke API USGS |
| [`intl`](https://pub.dev/packages/intl) | Format tanggal berbahasa Indonesia |
| [USGS FDSN Event API](https://earthquake.usgs.gov/fdsnws/event/1/) | Sumber data gempa (format GeoJSON) |

## 🗂️ Struktur Proyek

```
lib/
├── main.dart
├── models/
│   ├── earthquake.dart          # model dan fromJson
│   └── earthquake_stats.dart    # pengolahan statistik (UAS)
├── services/
│   └── usgservices.dart         # request API, ApiException, fetchStatistics
├── screens/
│   ├── home_screen.dart         # daftar gempa dan FutureBuilder
│   ├── detail_screen.dart       # detail gempa
│   └── statistik_screen.dart    # halaman statistik (UAS)
├── widgets/
│   ├── earthquake_tile.dart
│   ├── summary_card.dart
│   ├── message_view.dart        # tampilan error / data kosong
│   ├── bucket_bar_list.dart     # diagram batang horizontal
│   └── timeline_chart.dart      # diagram batang vertikal
└── utils/
    ├── magnitude_utils.dart     # kategori magnitudo, waktu relatif
    └── filter_options.dart      # opsi filter bersama
docs/screenshots/               # gambar untuk README
test/
├── earthquake_stats_test.dart
└── widget_test.dart
```

## 🚀 Menjalankan Aplikasi

**Prasyarat:** Flutter SDK 3.22 atau lebih baru, serta emulator/perangkat dengan koneksi internet.

```bash
# 1. Clone repositori
git clone https://github.com/MnaufalH/Earthquake-Tracker.git
cd Earthquake-Tracker

# 2. (hanya jika folder android/ atau ios/ belum ada)
flutter create --project-name earthquaketracker .

# 3. Pasang dependensi
flutter pub get

# 4. Jalankan
flutter run
```

Untuk membuat APK rilis:

```bash
flutter build apk --release
```

## 🧪 Pengujian

```bash
flutter test
```

| Jenis | Berkas | Yang diuji |
|---|---|---|
| Unit | `test/earthquake_stats_test.dart` | Ringkasan, distribusi magnitudo dan kedalaman, wilayah teratas, timeline harian dan per jam |
| Widget | `test/widget_test.dart` | `BucketBarList` dan `TimelineChart` |
| Manual | — | Navigasi, filter, error (mode pesawat), dan data kosong (mis. 1 Jam + M6+) |

**Menguji kondisi error dan kosong secara manual**

- *Error:* aktifkan mode pesawat, lalu tarik layar untuk memuat ulang. Pesan koneksi dan tombol **Coba lagi** harus muncul.
- *Kosong:* pilih periode **1 Jam** dan magnitudo **M6+**. Pesan "Tidak ada gempa yang sesuai dengan filter." harus muncul.

`UsgsService` menerima `http.Client`, sehingga respons server dapat dipalsukan dengan `MockClient` untuk pengujian otomatis.

## ⚠️ Batasan dan Rencana Pengembangan

**Batasan**

- Beranda mengambil maksimal 300 gempa per permintaan, halaman statistik maksimal 2000.
- Aplikasi memerlukan koneksi internet (belum ada penyimpanan lokal).
- Data berasal dari USGS, sehingga gempa kecil di Indonesia dapat kurang lengkap dibanding data BMKG.

**Rencana pengembangan**

- [ ] Tampilan peta sebaran episentrum (mis. `flutter_map`)
- [ ] Grafik interaktif (mis. `fl_chart`)
- [ ] Perbandingan antarperiode dan ekspor statistik
- [ ] Cache lokal agar data terakhir tetap bisa dilihat offline
- [ ] Notifikasi gempa di sekitar lokasi pengguna
- [ ] Tema gelap
- [ ] Integrasi data BMKG untuk wilayah Indonesia

## 📡 Sumber Data

Data gempa disediakan oleh **U.S. Geological Survey (USGS)** melalui [Earthquake Catalog API](https://earthquake.usgs.gov/fdsnws/event/1/). Aplikasi ini tidak berafiliasi dengan USGS dan bukan sistem peringatan dini resmi. Untuk informasi resmi di Indonesia, rujuk [BMKG](https://www.bmkg.go.id).

## 👤 Pembuat

**Muhammad Naufal Hanif** — NIM 24060510097 · Kelas C
Jurusan Teknik Informatika, Fakultas Sains dan Teknologi
Universitas Islam Negeri Maulana Malik Ibrahim Malang · Semester Ganjil 2026/2027

Proyek ini dibuat untuk keperluan Ujian Akhir Semester mata kuliah Pemrograman Mobile.
