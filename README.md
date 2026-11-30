# MyPortfolio Mobile App

[![CI](https://github.com/n6rdk/myportofolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/n6rdk/myportofolio_mobile/actions/workflows/main.yaml)

> Aplikasi mobile portofolio pribadi yang menampilkan informasi singkat pemilik serta menu prototipe untuk melihat atau menambahkan proyek, keahlian, dan pengalaman.

## About the Project

Project ini merupakan aplikasi portofolio pribadi versi mobile yang dikembangkan sebagai bagian dari penugasan mata kuliah **Pemrograman Berbasis Platform**.

Aplikasi ini dibangun menggunakan Flutter dan terhubung ke backend Django REST Framework. Aplikasi menampilkan data proyek, skill, dan pengalaman dari API portofolio dengan tema gelap yang terinspirasi dari tampilan terminal.

## Features

* Daftar proyek, skill, dan pengalaman yang dimuat dari API.
* Detail pengalaman yang dibuka dari daftar.
* Form Experience yang mengirim data menggunakan token DRF; operasi tulis hanya diizinkan untuk superuser.
* Daftar dengan loading, error/retry, empty state, dan pull-to-refresh.
* Tema gelap Material 3 dan Google Fonts.

## Tech Stack

| Technology          | Purpose                                                |
| ------------------- | ------------------------------------------------------ |
| Flutter             | Framework untuk membangun aplikasi mobile              |
| Dart                | Bahasa pemrograman yang digunakan                      |
| Django REST Framework | Backend API untuk data portofolio dan autentikasi token |
| `json_serializable` | Mengubah model Dart ke/dari JSON API                   |
| `http` dan `provider` | Request HTTP dan state autentikasi                     |
| Material 3          | Sistem desain dan komponen UI                          |
| `google_fonts`       | Menyediakan font dari Google Fonts                     |

## Project Structure

```text
myportofolio_mobile/
├── lib/
│   ├── models/       # Model JSON dan part file hasil code generation
│   ├── screens/      # Home, daftar/detail, form, dan login
│   ├── services/     # ApiClient dan AuthState
│   └── widgets/      # Drawer, kartu aksi, dan auth guard
├── .github/workflows/main.yaml
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

## Getting Started

### Prerequisites

Pastikan sudah memiliki:

* Flutter SDK
* Git
* Android Studio atau VS Code (dengan ekstensi Flutter)
* Developer Mode aktif (khusus Windows, diperlukan untuk symlink saat build dengan plugin)

### Setup dan menjalankan aplikasi

Clone repository mobile dan masuk ke folder proyek:

```bash
git clone https://github.com/n6rdk/myportofolio_mobile.git
cd myportofolio_mobile
```

Install dependencies dan generate model JSON:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

Backend Django yang dipakai aplikasi:

* Repository: <https://github.com/n6rdk/myportofolio>
* Base URL API PWS: <https://nabila-oktavia51-myportofolio.pws.cs.ui.ac.id>
* Experience: <https://nabila-oktavia51-myportofolio.pws.cs.ui.ac.id/api/v1/experiences/>
* Projects: <https://nabila-oktavia51-myportofolio.pws.cs.ui.ac.id/api/v1/projects/>
* Skills: <https://nabila-oktavia51-myportofolio.pws.cs.ui.ac.id/api/v1/skills/>
* Login token: `POST /api/v1/auth/token/`

Read pada endpoint daftar bersifat publik. POST memerlukan `Authorization: Token <key>` dan backend membatasi pembuatan data kepada superuser.

Untuk menjalankan Flutter Web terhadap API PWS:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://nabila-oktavia51-myportofolio.pws.cs.ui.ac.id
```

Untuk Android emulator yang memakai backend lokal, default `API_BASE_URL` adalah `http://10.0.2.2:8000`. Untuk APK release terhadap PWS:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://nabila-oktavia51-myportofolio.pws.cs.ui.ac.id
```

Workflow GitHub Actions membaca variable repository `API_BASE_URL` saat membangun APK. Set nilainya ke base URL PWS di **Settings → Secrets and variables → Actions → Variables**. Jangan tambahkan garis miring di akhir URL.

## Weekly Progress

### Week 1

* Setup project.
* Mendesign layout, color palette, dan font yang digunakan pada aplikasi ini.
* Mengatur tema gelap Material 3 dengan color scheme kustom.
* Menambahkan Google Fonts menggunakan package `google_fonts`.
* Implementasi Tutorial 8.

### Week 2

* Implementasi Tutorial 9.
* Menambah form untuk menambah skill & experience dan menambah navigasi ke form tersebut pada Home dan Drawer.

### Week 3

* Implementasi Tutorial 10.
* Mengintegrasikan data proyek, skill, dan experience dengan API Django REST Framework.
* Menambahkan autentikasi token untuk operasi tambah (create) yang dibatasi bagi superuser.
* Menyiapkan GitHub Actions untuk pemeriksaan aplikasi dan build APK release.

---

# Jawaban Pertanyaan Reflektif

## Tugas 7

> 1. Jelaskan apa yang dimaksud dengan widget tree pada Flutter dan bagaimana hubungan induk-anak (parent-child) bekerja antar-widget!

Widget tree adalah representasi logis dari semua widget penyusun UI di Flutter, di mana tiap widget menjadi node dalam struktur pohon yang dipakai saat layout, rendering, dan hit testing. Dalam hubungan parent-child, widget parent memberi properti atau deskripsi ke childnya, sehingga child pada StatelessWidget tidak mengubah dirinya sendiri. Kalau state sebuah StatefulWidget berubah, widget tersebut beserta child-nya akan di-rebuild, sedangkan data yang dibutuhkan banyak widget di bawah (misalnya Theme) bisa diteruskan lewat InheritedWidget.

> 2. Sebutkan semua widget yang kamu gunakan dalam proyek ini dan jelaskan fungsinya masing-masing!

- `MaterialApp`: Mengatur konfigurasi utama aplikasi, seperti tema, judul, dan halaman awal.
- `MyHomePage`: Custom widget yang menampilkan halaman utama portofolio berisi informasi profil dan menu.
- `Scaffold`: Menyediakan struktur dasar halaman aplikasi untuk menampilkan konten.
- `SafeArea`: Memastikan konten tidak tertutup oleh notch atau area sistem pada perangkat.
- `SingleChildScrollView`: Memungkinkan halaman digulir secara vertikal ketika konten melebihi ukuran layar.
- `Column`: Menyusun widget secara vertikal dari atas ke bawah.
- `Row`: Menyusun widget secara horizontal dari kiri ke kanan.
- `Expanded`: Memperluas widget agar mengisi ruang kosong yang tersedia dalam `Row` atau `Column`.
- `Text`: Menampilkan teks seperti judul, nama, NPM, kelas, dan informasi menu.
- `InkWell`: Memberikan respons interaksi ketika pengguna menekan suatu widget.
- `CircleAvatar`: Menampilkan elemen berbentuk lingkaran untuk inisial profil dan ikon menu.
- `Icon`: Menampilkan ikon tertentu, seperti ikon logout, folder, dan tambah.
- `SizedBox`: Memberikan jarak antarwidget.
- `Container`: Mengatur ukuran, padding, warna, dan dekorasi suatu widget.
- `Wrap`: Menyusun widget secara berurutan dan memindahkannya ke baris berikutnya jika ruang tidak mencukupi.
- `GridView.count`: Menampilkan kumpulan item dalam bentuk grid dengan jumlah kolom yang ditentukan.
- `Material`: Menyediakan permukaan visual untuk kartu menu, termasuk warna dan sudut melengkung.
- `Spacer`: Memberikan ruang kosong fleksibel di antara widget dalam `Row` atau `Column`.
- `SnackBar`: Menampilkan pesan singkat sementara sebagai respons terhadap interaksi pengguna.
- `InfoCard`: Custom widget yang menampilkan informasi profil seperti NPM, nama, dan kelas.
- `ItemCard`: Custom widget yang menampilkan item menu dalam bentuk kartu interaktif.

> 3. Apa fungsi dari widget MaterialApp? Jelaskan mengapa widget ini umumnya digunakan sebagai root widget pada aplikasi Flutter!

`MaterialApp` berfungsi membungkus tampilan aplikasi Flutter dan menyediakan dasar Material Design seperti komponen `Scaffold`, navigasi, tema, dan lainnya. Widget ini umumnya dijadikan root agar fiturnya bisa digunakan secara konsisten di seluruh aplikasi.

> 4. Jelaskan perbedaan antara StatelessWidget dan StatefulWidget! Kapan kita sebaiknya memilih StatelessWidget dan kapan harus menggunakan StatefulWidget?

`StatelessWidget` adalah widget yang tidak punya state, jadi tampilannya tidak bisa berubah sendiri dan hanya berubah jika parent-nya memberi data baru. `StatefulWidget` sebaliknya, punya class State pendamping yang menyimpan kondisi widget saat ini, sehingga tampilannya bisa berubah dinamis dan akan di-rebuild setiap state-nya berubah. Pilih StatelessWidget jika tampilannya cuma bergantung pada data dari parent dan tidak perlu berubah sendiri, misalnya `Text` atau `MyApp`. Pakai `StatefulWidget` jika widget perlu merespons perubahan internal, contohnya input pengguna saat ini.

> 5. Apa itu BuildContext dan mengapa penting di Flutter? Bagaimana penggunaannya di dalam metode build?

BuildContext adalah objek yang menunjukkan posisi sebuah widget di dalam widget tree, dan penting karena lewat context ini widget bisa mengakses data dari widget di atasnya, misalnya tema lewat `Theme.of(context)`. Di dalam metode build, context diterima sebagai parameter (`Widget build(BuildContext context)`), lalu dipakai untuk mengambil data yang diteruskan lewat `InheritedWidget` tanpa harus dikirim manual dari parent.

> 6. Jelaskan konsep hot reload di Flutter dan apa perbedaannya dengan hot restart! Kapan kita tidak bisa hanya mengandalkan hot reload dan harus melakukan hot restart atau full restart?

Hot reload adalah fitur Flutter yang menerapkan perubahan kode ke dalam VM dan membangun ulang widget tree tanpa menghilangkan state aplikasi, serta tidak menjalankan ulang main() maupun initState(). Sementara itu, hot restart memulai ulang aplikasi sehingga state sebelumnya akan hilang. Hot restart diperlukan ketika perubahan kode tidak dapat diterapkan hanya dengan hot reload, misalnya perubahan pada inisialisasi aplikasi yang perlu menjalankan ulang main() atau initState(). Full restart diperlukan ketika perubahan juga melibatkan kode native seperti Java, Kotlin, Objective-C, atau Swift, karena proses ini membutuhkan kompilasi ulang.

## Tugas 8
> 1. Jelaskan perbedaan antara Navigator.push(), Navigator.pushReplacement(), dan Navigator.pop(). Metode apa yang digunakan untuk membuka formulir dari kartu aksi? Jelaskan juga bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama.

`Navigator.push()` menambahkan route baru di atas stack, sedangkan `Navigator.pushReplacement()` mengganti route saat ini dengan route baru. `Navigator.pop()` menutup route paling atas dan kembali ke halaman sebelumnya. Card **Add Skills** membuka formulir dengan `Navigator.push()`. Opsi **Home** di drawer menggunakan `Navigator.pushReplacement()` untuk mengganti halaman formulir dengan halaman utama.

> 2. Bagaimana susunan Scaffold, AppBar, dan Drawer membantu menjaga struktur halaman tetap konsisten? Berikan satu contoh penggunaan warna tema portofolio di lebih dari satu halaman.

`Scaffold` menjadi kerangka halaman dan menempatkan `AppBar`, konten, serta `Drawer` dalam susunan yang konsisten. `AppBar` menampilkan judul halaman, sementara `Drawer` menyediakan navigasi yang bisa dibuka dari Home maupun form. Contohnya penggunaan warna tema di lebih dari satu halaman, yaitu judul Home dan tombol Save di form Skill sama-sama memakai warna primary dari tema. Karena warnanya berasal dari `Theme.of(context).colorScheme`, tampilan antarhalaman tetap konsisten.

> 3. Mengapa tata letak tersebut dipilih untuk formulir? Jelaskan peran widget pengatur jarak dan widget penggulir ketika ruang layar terbatas.

Tata letak widget tersebut dipilih agar input formulir tersusun rapi dari atas ke bawah. `Padding` memberi jarak di antara tiap field, sedangkan `SingleChildScrollView` memungkinkan formulir digulir saat layar sempit atau keyboard terbuka. Jadi, semua input dan tombol tetap bisa dijangkau.

> 4. Apa peran `GlobalKey<FormState>`, `validator`, dan `validate()` saat tombol Simpan ditekan? Berikan satu contoh nilai yang ditolak oleh validasi dan jelaskan mengapa memilih jenis input atau papan ketik saja belum cukup.

`GlobalKey<FormState>` memberi akses ke state `Form`, `validator` memeriksa tiap input, dan `validate()` menjalankan semua pemeriksaan saat tombol Simpan ditekan. Jika ada yang gagal, pesan kesalahan muncul dan dialog ringkasan tidak muncul. Contohnya, nama experience yang hanya berisi spasi ditolak karena setelah trim(), nilainya kosong. Jenis papan ketik hanya membantu memasukkan format tertentu, ia tidak menjamin nilainya valid, jadi validator tetap diperlukan.

## Tugas 9

> 1. Mengapa menggunakan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)`?

@JsonSerializable(fieldRename: FieldRename.snake) mengubah nama field camelCase di Dart menjadi snake_case agar sesuai dengan serializer Django, misalnya startedAt menjadi started_at. Code generation memastikan pemetaan JSON konsisten saat membaca maupun mengirim data. Sementara itu, @JsonKey(includeToJson: false) mencegah UUID yang dibuat server ikut dikirim kembali saat POST, sehingga ID tetap dikelola oleh server.

> 2. Mengapa `Future` dibuat di `initState()` dan mengapa `ApiClient` melempar `ApiException`?

`Future` dibuat di `initState()` agar request GET tidak terulang setiap kali widget melakukan rebuild. Dengan begitu, `FutureBuilder` menggunakan Future yang sama sampai refresh dilakukan secara sengaja. Sementara itu, `ApiException` mempertahankan status HTTP dan pesan server agar UI dapat menangani error secara spesifik, seperti `401` dengan meminta pengguna login kembali, bukan menganggap respons gagal sebagai data kosong.

> 3. Apa beda `SessionAuthentication` dan `TokenAuthentication` pada aplikasi ini?

`SessionAuthentication` memakai cookie sesi Django dan perlindungan CSRF, cocok untuk halaman web yang login melalui browser. Flutter mengirim request API secara langsung dan memakai token dari `/api/v1/auth/token/` pada header `Authorization: Token <key>`, sehingga tidak bergantung pada cookie sesi browser. Backend tetap mengaktifkan `SessionAuthentication` agar autentikasi halaman web Django tetap berfungsi, sementara `TokenAuthentication` melayani klien API seperti aplikasi mobile.

> 4. Apa peran job `build` dan `build_apk`, dan mengapa `*.g.dart` diabaikan Git?

Job `build` menjalankan code generation, formatting, analyze, dan test. Job `build_apk` berjalan setelah `build` sukses untuk membuat APK release dan mengunggahnya sebagai artifact. File `*.g.dart` diabaikan Git karena merupakan hasil code generation yang dapat dibuat ulang oleh CI, sehingga tidak perlu disimpan sebagai source code.
---

# AI Disclosure

Claude digunakan sebagai alat bantu untuk memahami konsep Flutter dan membantu proses pengembangan. Saran Claude ditinjau kembali dan disesuaikan dengan kebutuhan proyek.

Log penggunaan AI:
<br>https://claude.ai/share/5e5be8c2-3b3c-431c-ae62-f9ede7904555
<br>https://claude.ai/share/85921b8c-19d4-499e-a8a3-5aec8a4c3074
<br>https://claude.ai/share/9a10bde8-cc60-4227-8e38-2139ad7e92ac

## Peran AI

Claude membantu beberapa hal berikut:

* Menjelaskan penggunaan warna hex dan `ColorScheme` di Flutter.
* Membantu memahami pengaturan font dan `TextTheme`.
* Membantu debugging masalah instalasi `google_fonts` dan ketidakcocokan tipe `TextTheme`.
* Membantu membuat kerangka dan sebagian isi `README.md`.
* Menganalisis popup error Gradle dari Java language server di VS Code.
* Memberikan saran alur navigasi antara kartu aksi di halaman Home dan drawer.
* Menjelaskan penggunaan `List` di Dart untuk merepresentasikan array.

## Keterbatasan AI

Claude dapat memberikan saran yang kurang sesuai dengan konteks proyek atau versi Flutter dan package yang digunakan. Karena itu, hasilnya perlu diperiksa dan mungkin perlu disesuaikan sebelum diterapkan.

## Manual Improvements

Saran Claude disesuaikan secara manual dengan versi package yang terpasang dan desain aplikasi. Warna, tema, serta tipografi dipilih dan dirapikan agar sesuai dengan tampilan portofolio yang diinginkan.

---

## License

This project is developed for educational purposes as part of the Pemrograman Berbasis Platform course.
