# Troubleshooting - Database Tidak Muncul

Jika data dari database tidak muncul di aplikasi Flutter, ikuti langkah-langkah berikut:

## 1. Pastikan Laravel Server Berjalan

Jalankan Laravel server dengan perintah:
```bash
cd c:\laragon\www\service2310020076
php artisan serve
```

Server akan berjalan di `http://localhost:8000` atau `http://127.0.0.1:8000`

## 2. Periksa URL API di Flutter

Buka file `lib/controllers/room_controller.dart` dan sesuaikan URL API sesuai dengan environment Anda:

### Untuk Android Emulator:
```dart
return 'http://10.0.2.2:8000/api/rooms';
```

### Untuk Android Physical Device:
Gunakan IP komputer Anda (bukan localhost):
```dart
return 'http://192.168.1.XXX:8000/api/rooms'; // Ganti XXX dengan IP Anda
```

Cara mendapatkan IP komputer:
- Windows: Buka CMD, ketik `ipconfig`, cari "IPv4 Address"
- Mac/Linux: Buka Terminal, ketik `ifconfig` atau `ip addr`

### Untuk Web Browser:
```dart
return 'http://localhost:8000/api/rooms';
```

### Untuk iOS Simulator:
```dart
return 'http://localhost:8000/api/rooms';
```

### Untuk iOS Physical Device:
Gunakan IP komputer Anda:
```dart
return 'http://192.168.1.XXX:8000/api/rooms'; // Ganti XXX dengan IP Anda
```

## 3. Test API Endpoint

Buka browser dan akses:
```
http://localhost:8000/api/rooms
```

Atau jika menggunakan Android emulator, dari browser komputer akses:
```
http://10.0.2.2:8000/api/rooms
```

Anda harus melihat JSON data dari tabel rooms. Jika tidak muncul, ada masalah di backend Laravel.

## 4. Periksa Database Connection

Pastikan file `.env` di Laravel sudah dikonfigurasi dengan benar:
```env
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=service2310020076
DB_USERNAME=root
DB_PASSWORD=
```

## 5. Periksa Data di Database

Pastikan ada data di tabel `rooms`:
```sql
SELECT * FROM rooms;
```

## 6. Periksa CORS Configuration

File `config/cors.php` sudah dikonfigurasi untuk mengizinkan semua origin. Pastikan tidak ada masalah CORS.

## 7. Debug di Flutter

Saat aplikasi berjalan, periksa console/log untuk melihat:
- URL yang digunakan
- Response status code
- Response body
- Error messages

Semua informasi ini akan muncul di console Flutter saat aplikasi mencoba mengambil data.

## 8. Pastikan Device/Emulator Terhubung ke Network yang Sama

Jika menggunakan physical device, pastikan device dan komputer berada di network WiFi yang sama.

## 9. Periksa Firewall

Pastikan firewall tidak memblokir koneksi ke port 8000.

## 10. Test dengan Postman/Insomnia

Test API endpoint dengan Postman atau Insomnia untuk memastikan backend berfungsi dengan baik.

---

## Quick Fix Checklist

- [ ] Laravel server berjalan (`php artisan serve`)
- [ ] URL API di Flutter sesuai dengan environment
- [ ] Database connection di `.env` benar
- [ ] Ada data di tabel `rooms`
- [ ] API endpoint `/api/rooms` dapat diakses dari browser
- [ ] Device/Emulator terhubung ke network yang sama (untuk physical device)
- [ ] Tidak ada error di console Flutter


