# Ikhwan Gadget Solution - Service Manager

> **UAS Mobile Programming**  
> Nama  : Rizki Ikhwan Nurudin  
> Kelas : 04SIFE008  
> NIM   : 241011701070  

---

## Deskripsi Aplikasi

Aplikasi **Ikhwan Gadget Solution - Service Manager** adalah sistem manajemen servis perangkat elektronik untuk teknisi/admin. Dibangun dengan arsitektur **Flutter (frontend)** + **Node.js/Express (backend REST-API)** + **SQLite (database)** + **Firebase Authentication**.

---

## Implementasi 6 Materi Setelah UTS

| No | Materi | Implementasi |
|----|--------|-------------|
| 1 | **Firebase Authentication** | Register & Login teknisi/admin menggunakan `firebase_auth` — file: `lib/services/auth_service.dart`, `lib/pages/login_page.dart`, `lib/pages/register_page.dart` |
| 2 | **REST API dengan Node.js** | Backend Express.js dengan 5 endpoint CRUD (`GET`, `POST`, `PUT`, `DELETE`) — file: `backend/server.js` |
| 3 | **HTTP Client & JSON Parsing** | Flutter memanggil REST-API menggunakan paket `http`, response JSON di-parse ke model Dart — file: `lib/services/api_service.dart`, `lib/models/servis_model.dart` |
| 4 | **Asynchronous Programming** | `Future`, `async`, `await`, `FutureBuilder` digunakan untuk semua pemanggilan API dan Firebase — seluruh file service & page |
| 5 | **Navigator & Routing** | Navigasi antar halaman menggunakan `Navigator.pushReplacementNamed`, `Navigator.push`, `Navigator.pop` dengan named routes — file: `lib/main.dart` |
| 6 | **State Management dengan Provider** | `ChangeNotifierProvider` dan `Provider.of<AuthService>` untuk mengelola auth state secara reaktif — file: `lib/services/auth_service.dart`, `lib/pages/auth_wrapper.dart` |

---

## Widget Flutter yang Diimplementasikan

| Widget | Lokasi |
|--------|--------|
| **ListView Preview** | `dashboard_page.dart`, `nota_list_page.dart`, `profil_teknisi_page.dart` |
| **CheckBox** | `servis_form_page.dart` (garansi), `profil_teknisi_page.dart` (keahlian) |
| **Switch / TouchBar** | `profil_teknisi_page.dart` (status aktif, order online, notifikasi) |
| **AlertDialog** | `dashboard_page.dart`, `main_page.dart`, `profil_teknisi_page.dart` |
| **Radio Button** | `servis_form_page.dart` (status pengerjaan), `profil_teknisi_page.dart` (level pengalaman) |
| **Peringatan (Warning Dialog)** | `profil_teknisi_page.dart` (dialog reset profil) |
| **Spinner (CircularProgressIndicator)** | `dashboard_page.dart`, `servis_form_page.dart`, `profil_teknisi_page.dart` |
| **TimePicker** | `profil_teknisi_page.dart` (jam buka & tutup toko) |
| **Toast / SnackBar** | `servis_form_page.dart`, `profil_teknisi_page.dart` |
| **AutoComplete** | `profil_teknisi_page.dart` (pilih kota/lokasi toko) |
| **DatePicker** | `servis_form_page.dart` (tanggal transaksi), `dashboard_page.dart` (filter tanggal) |
| **DropdownButton** | `nota_list_page.dart`, `dashboard_page.dart`, `servis_form_page.dart` |

---

## Fitur Aplikasi

- 🔐 **Register** akun teknisi/admin baru (Firebase Auth)
- 🔑 **Login** dengan email & password (Firebase Auth)
- 📋 **Dashboard** menampilkan statistik & daftar data servis
- ➕ **Tambah** data servis baru (Create)
- ✏️ **Edit** data servis yang ada (Update)
- 🗑️ **Hapus** data servis (Delete)
- 🔍 **Filter** berdasarkan status & rentang tanggal
- 📄 **Daftar Nota** dengan filter status
- 👤 **Profil Teknisi** — kelola data diri, keahlian, jam operasional
- 🌙 **Dark Mode** toggle tema gelap/terang
- 🔄 **Refresh** data dengan pull-to-refresh
- 🚪 **Logout** dari akun

---

## Struktur Folder

```
UAS_MobileProgramming_Rizki_Ikhwan_Nurudin_04SIFE008_241011701070/
├── README.md
├── backend/
│   ├── package.json
│   ├── server.js          ← REST API (Express + SQLite)
│   ├── servis.db          ← Database SQLite (auto-generated)
│   └── .gitignore
└── frontend/
    ├── pubspec.yaml
    ├── assets/
    │   └── images/
    │       ├── logo.png              ← Logo aplikasi
    │       └── foto_teknisi.jpg      ← Foto profil teknisi
    └── lib/
        ├── main.dart                 ← Entry point + routing Navigator
        ├── firebase_options.dart     ← Konfigurasi Firebase
        ├── models/
        │   ├── servis_model.dart     ← Model data servis
        │   └── sparepart_model.dart  ← Model data sparepart
        ├── services/
        │   ├── auth_service.dart     ← Firebase Authentication
        │   ├── api_service.dart      ← HTTP Client ke REST-API
        │   └── theme_provider.dart   ← State management dark mode
        └── pages/
            ├── auth_wrapper.dart         ← Route guard login/dashboard
            ├── login_page.dart           ← Halaman Login
            ├── register_page.dart        ← Halaman Register
            ├── main_page.dart            ← Bottom Navigation utama
            ├── dashboard_page.dart       ← Dashboard & statistik
            ├── nota_list_page.dart       ← Daftar semua nota servis
            ├── servis_form_page.dart     ← Form Tambah/Edit Servis
            └── profil_teknisi_page.dart  ← Profil teknisi + demo widget
```

---

## Cara Menjalankan

### 1. Jalankan Backend Node.js

```bash
cd backend
npm install
node server.js
```

Server berjalan di: `http://0.0.0.0:3000`

**Endpoint REST-API:**

| Method | Endpoint    | Fungsi           |
|--------|-------------|------------------|
| GET    | /servis     | Ambil semua data |
| GET    | /servis/:id | Ambil data by ID |
| POST   | /servis     | Tambah data baru |
| PUT    | /servis/:id | Update data      |
| DELETE | /servis/:id | Hapus data       |

### 2. Jalankan Frontend Flutter

```bash
cd frontend
flutter pub get
flutter run
```

> ⚠️ **Penting:** HP dan komputer harus terhubung ke **WiFi yang sama**.  
> Ubah IP di `lib/services/api_service.dart` sesuai IP komputer Anda.  
> Cek IP: buka CMD → `ipconfig` → lihat **IPv4 Address**

---

## Konfigurasi Koneksi Jaringan

```dart
// lib/services/api_service.dart
const String baseUrl = 'http://192.168.1.8:3000/servis';
// Ganti IP sesuai komputer Anda
// HP fisik     → IP komputer (192.168.x.x)
// Emulator     → 10.0.2.2
```

---

## Kontak

- **Nama**: Rizki Ikhwan Nurudin
- **Kelas**: 04SIFE008
- **NIM**: 241011701070
- **Mata Kuliah**: Mobile Programming
