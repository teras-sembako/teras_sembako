INSTALASI STOCK OPNAME TERAS SEMBAKO
=====================================

1. Ekstrak folder teras-sembako-stock-opname ke:
   C:\xampp\htdocs\teras-sembako

2. Pastikan file website lain (css/style.css, css/chat.css, folder assets,
   gambar logo, produk, dan file JS yang digunakan website) ikut berada di
   folder yang sama. File index.html di paket ini berasal dari unggahan Anda.

3. Buka XAMPP Control Panel, jalankan Apache dan MySQL.

4. Buka http://localhost/phpmyadmin
   - Buat/import database melalui menu Import.
   - Pilih file database.sql dari folder ini.
   Database teras_sembako dan data stok Juli-Desember 2026 akan dibuat.

5. Jika username/password MySQL Anda berbeda, edit config.php:
   DB_HOST, DB_NAME, DB_USER, DB_PASS.

6. Buka halaman admin:
   http://localhost/teras-sembako/admin-stok.php
   Login awal:
   Username: admin
   Password: GantiPasswordAdmin!2026

7. Pilih bulan dan tahun. Isi angka pada IN dan OUT per tanggal.
   Stok akhir dihitung otomatis: Stok Awal + total IN - total OUT.
   Baris stok akhir 0 atau minus akan berubah merah.
   Tekan Simpan Perubahan untuk menyimpan ke MySQL.

8. Website customer:
   http://localhost/teras-sembako/
   Status ketersediaan pada produk unggulan membaca stok dari database.
   Kategori customer dipetakan ke nama barang stock opname:
   Beras, Minyak, Telor/Telur, Gula, Terigu/Tarigu.

CATATAN PENTING
- Data Excel yang diimpor: lembar Stock Opname Juli, Agustus, September,
  Oktober, November, dan Desember 2026. Kolom IN/OUT tanggal 1-31 dan
  Keterangan dipertahankan.
- Master Produk pada Excel berisi daftar harga; halaman ini berfokus pada
  stok opname dan belum mengubah harga katalog customer.
- Stok 0 atau minus ditandai merah di admin dan dipetakan menjadi STOK HABIS
  pada website customer.
- Untuk website online, unggah seluruh folder ke hosting yang mendukung PHP
  dan MySQL. Localhost hanya bisa diakses dari komputer sendiri.
- Ganti password admin sebelum dipublikasikan. Untuk keamanan lanjutan,
  gunakan password hash dan konfigurasi environment, bukan password default.
- Uji koneksi PHP/MySQL dan tampilan setelah import di komputer Anda.

9. Unduh laporan dari halaman admin:
   - Unduh Stock Harian: detail per barang dan per tanggal (IN, OUT, stok berjalan).
   - Unduh Rekap Bulanan: stok awal, total IN, total OUT, stok akhir, status, dan keterangan.
   Kedua laporan diunduh sebagai CSV UTF-8 yang dapat dibuka di Microsoft Excel.
   Pilih bulan dan tahun terlebih dahulu sebelum menekan tombol unduh.

10. FITUR EKSPOR LAPORAN:
    Pilih Stock Opname Harian atau Rekap Bulanan pada dropdown laporan,
    kemudian pilih PDF, Excel, JPG, atau PNG.
    PDF membuka dialog cetak browser; pilih "Save as PDF".
    Excel diunduh sebagai file .xls yang dapat dibuka di Microsoft Excel.
    JPG/PNG diunduh sebagai gambar laporan.
11. Logo TERAS SEMBAKO sudah dipasang di header admin dan halaman login
    menggunakan file logo-teras-sembako.webp.


PEMBARUAN PAKET TERBARU
- index.html diperbarui menggunakan file index(6).html yang Anda unggah.
- Logo WebP yang Anda kirim dipasang pada header admin, halaman login admin,
  dan referensi logo di website customer.
- Tombol ekspor laporan: pilih jenis Stock Opname Harian atau Rekap Bulanan,
  lalu klik PDF, Excel, JPG, atau PNG.
- Perbaikan JavaScript: fungsi tautan unduhan lama yang tidak digunakan
  dihapus agar pemuatan tabel admin tidak terhenti.
- JPG/PNG menampilkan logo toko pada bagian judul laporan.
- PDF membuka jendela cetak; pilih Save as PDF.
- Excel berupa .xls kompatibel Excel.
CATATAN: folder css, assets, gambar produk, dan file pendukung customer dari
website Anda perlu tetap disalin ke folder proyek. File index.html saja tidak
menyertakan seluruh aset eksternal lokal.

PERBAIKAN ERROR "Cannot set properties of null (setting 'href')
----------------------------------------------------------------
Paket ini sudah diberi pemeriksaan elemen sebelum mengatur tautan .href.
Saat memasang, timpa SELURUH file admin-stok.php, admin.js, index.html,
dan file pendukung dari ZIP ini; jangan hanya menyalin satu file.
Setelah itu tekan Ctrl+F5 untuk memuat ulang JavaScript tanpa cache.
Pastikan admin-stok.php dan admin.js berasal dari folder proyek yang sama.

PEMBARUAN REALTIME ADMIN
- Judul form diubah menjadi "Form Stock Opname".
- Perubahan nilai stok, IN, OUT, nama barang, dan keterangan disimpan otomatis
  sekitar 0,9 detik setelah pengguna berhenti mengetik.
- Tombol Simpan Perubahan tetap tersedia untuk menyimpan secara manual.
- Admin memeriksa perubahan database dari tab/perangkat lain setiap 8 detik
  selama tidak ada pengeditan aktif, sehingga data antar admin ikut diperbarui.
- Status penyimpanan tampil pada bagian status halaman admin.

JAM DAN TANGGAL LIVE PADA ADMIN
- Halaman admin menampilkan jam digital yang diperbarui setiap detik.
- Hari, tanggal, bulan, dan tahun diperbarui otomatis.
- Zona waktu ditetapkan ke Asia/Jakarta (WIB), sehingga mengikuti waktu
  Indonesia bagian barat dan tidak bergantung pada zona waktu browser.

POSISI JAM LIVE
Jam digital, hari, tanggal, dan tahun sekarang berada di dalam header admin, tepat di samping tautan "Lihat Website Customer". Pada layar kecil, jam akan turun ke baris berikutnya agar tetap terbaca.
