TERAS SEMBAKO - HTML, CSS + WHATSAPP

Tombol "Chat via WhatsApp" pada situs membuka percakapan WhatsApp ke nomor toko
6281563991640 dengan pesan awal. Tombol ini dapat digunakan langsung dari situs
statis tanpa server chat.
Menu Produk membuka halaman produk khusus yang mengelompokkan barang berdasarkan
kategori. Pelanggan dapat mengatur jumlah dan menambahkan barang ke keranjang
tanpa login. Tombol "Beli Sekarang" atau melanjutkan checkout meminta login atau
pendaftaran. Beli Sekarang meneruskan produk pilihan ke form checkout di Beranda;
checkout keranjang meneruskan semua produk yang sudah dipilih.
Kartu produk unggulan di Beranda juga menyediakan jumlah, tambah ke keranjang
tanpa login, dan Beli Sekarang dengan login. Form checkout merangkum seluruh
barang di keranjang.
Menu Kontak membuka halaman contact.html yang terpisah dari Beranda. Halaman
Kontak menampilkan nomor telepon/WhatsApp toko serta form nama, email, nomor HP,
dan pesan/saran. Setelah form valid dikirim, WhatsApp terbuka dengan pesan yang
sudah disiapkan; pelanggan tetap perlu menekan tombol kirim di WhatsApp agar
pesan terkirim ke toko.
Testimoni dapat dikirim oleh pelanggan yang sudah login. Nama akun tampil pada
testimoni publik, sedangkan nomor HP hanya ditampilkan pada form dan tidak
dipublikasikan. Testimoni disimpan di testimonials.json pada server; hosting
dengan filesystem sementara dapat menghapus data tersebut saat server dibuat
ulang.
Keranjang menampilkan daftar barang tanpa tabel. Tombol konfirmasi membuka
WhatsApp dengan rincian pesanan berupa daftar: nama barang, jumlah dan satuan,
harga satuan, serta subtotal tiap produk. Pesan juga memuat nomor struk dan data
pelanggan. Pilihan pengiriman: diantar toko, Shopee, GoSend, GrabExpress, atau
ambil di toko.
Untuk Shopee/GoSend/GrabExpress, tabel ongkir menjelaskan bahwa tarif per kilometer
yang dipakai toko adalah Rp 3.000/km; pelanggan mengecek jarak rute di aplikasi
dan memasukkannya ke checkout agar ongkir dihitung otomatis. Tarif tersebut adalah
tarif toko, bukan tarif resmi aplikasi.
Nama, nomor WhatsApp, alamat untuk pengiriman, metode pengiriman, dan centang
konfirmasi pembayaran wajib diisi; catatan pesanan dan referensi pembayaran
opsional. Situs tidak memproses atau memverifikasi pembayaran otomatis.
Riwayat checkout tersimpan per akun di browser perangkat yang sama dan tidak
tersinkron ke perangkat lain. Ongkir Shopee, GoSend, atau GrabExpress dihitung
otomatis sebagai tarif toko Rp 3.000 dikali jarak rute (km) yang dimasukkan
pelanggan. Harga ini bukan tarif resmi aplikasi dan dapat berbeda dari tarif aktual
yang ditetapkan layanan. Ongkir pengantaran toko dikonfirmasi oleh toko.
Tombol akun membuka profil pelanggan beserta username, email, nomor HP, pesanan
berjalan, dan riwayat dengan filter status. Pesanan yang dikirim setelah pelanggan
mencentang konfirmasi pembayaran masuk ke status awal "Dikemas"; ini merupakan
laporan pelanggan dan bukan verifikasi pembayaran atau konfirmasi pengemasan oleh
toko. Status pengiriman, penyelesaian, pengembalian, dan pembatalan tidak berubah
otomatis karena belum ada integrasi pembayaran atau pengelolaan pesanan toko.
Penilaian bintang tersedia untuk pesanan berstatus selesai dan disimpan pada
browser perangkat yang sama.
Header Beranda dan Produk menampilkan ikon keranjang serta tombol Pesanan Saya.
Tombol Pesanan Saya membuka profil setelah login, dengan tab pesanan berjalan dan
tab riwayat pesanan.
Header halaman publik menampilkan tanggal dan jam real-time hingga detik dalam
zona waktu WIB.
Invoice PNG memuat nomor invoice, tanggal, data pelanggan, alamat dan kontak toko,
rincian barang dan harga, pengiriman, status pembayaran, catatan, serta QRIS jika
dipilih. Setelah checkout, pelanggan dapat membagikan file melalui menu berbagi
perangkat dan memilih WhatsApp. Jika berbagi file tidak tersedia, invoice
diunduh untuk dilampirkan manual di chat WhatsApp; tautan WhatsApp tidak dapat
melampirkan file secara otomatis.

Menjalankan situs dan admin chat realtime di komputer:
1. Install Node.js versi 18 atau lebih baru.
2. Buka PowerShell di folder proyek ini.
3. Install dependensi dengan: npm.cmd install
4. Atur folder data persisten proyek: $env:TERAS_DATA_DIR = (Join-Path (Get-Location) 'data')
5. Atur password admin: $env:CHAT_ADMIN_PASSWORD = "gunakan-password-yang-kuat"
6. Jalankan server dengan: npm.cmd start
7. Biarkan terminal tetap terbuka, lalu buka http://localhost:3000
8. Untuk masuk ke halaman admin, buka http://localhost:3000/admin.html.

Gunakan npm.cmd di PowerShell Windows agar tidak terkena pembatasan
Execution Policy pada npm.ps1.

Halaman admin juga digunakan untuk mengelola katalog produk dan banner promosi.
Masuk memakai CHAT_ADMIN_PASSWORD, lalu pilih menu Produk atau Promosi. Produk
dikelompokkan berdasarkan kategori; gunakan pilihan kategori yang tersedia atau
buat kategori baru saat menambahkan produk. Produk dapat diedit atau dihapus
dari grup kategorinya. Perubahan ditampilkan di halaman Beranda dan Produk.
Data akun pelanggan, katalog produk, promosi, dan testimoni disimpan di
database SQLite lokal data/teras-sembako.sqlite. Saat pertama kali dijalankan,
server mengimpor data lama dari customers.json, data/customers.json,
data/catalog.json, dan testimonials.json jika file tersebut tersedia. File lama
tidak dihapus; perubahan berikutnya disimpan ke database SQLite. Gambar yang
diunggah disimpan di folder uploads/content/ di lokasi data tersebut.
Untuk memakai disk persisten dari hosting, atur variabel lingkungan
TERAS_DATA_DIR ke path mount disk yang disediakan hosting (contoh /var/data).
Database dan gambar baru akan disimpan di sana. Jika database SQLite lama masih
tersedia di data/, server menyalinnya ke lokasi persisten saat startup pertama;
gambar unggahan lama juga disalin tanpa menimpa file yang sudah ada.
Jika database lokal tidak ikut tersedia di server, salin
data/teras-sembako.sqlite ke <TERAS_DATA_DIR>/teras-sembako.sqlite sebelum
menjalankan server. Salin juga data/uploads/content/ ke
<TERAS_DATA_DIR>/uploads/content/ untuk mempertahankan gambar lama. Jangan
unggah database atau data pelanggan ke repository.
Cadangkan database SQLite dan folder uploads/content/ secara berkala.
Untuk melihat tabel, hentikan server terlebih dahulu, lalu buka
data/teras-sembako.sqlite memakai DB Browser for SQLite dan pilih tab Browse
Data. Jangan memilih DB Browser for SQLCipher atau mengedit tabel saat website
sedang berjalan.

Admin chat realtime dan pengiriman gambar/dokumen hanya bekerja melalui server
Node.js, bukan dengan membuka file HTML langsung atau menggunakan Live Server.
Tombol chat pelanggan menggunakan WhatsApp, bukan admin chat realtime. Untuk
menjalankan situs, API, dan halaman admin, gunakan server Node.js lokal sesuai
langkah di atas.
Registrasi pelanggan memakai nama lengkap, email atau nomor HP, password, dan
ulangan password. Password minimal 6 karakter dan harus memuat huruf besar,
huruf kecil, serta angka.
Setelah pendaftaran berhasil, pelanggan otomatis login dan nama tampil pada
tombol akun. Tambah ke keranjang tersedia untuk pelanggan tanpa login; login
diperlukan saat membeli atau mengirim pesanan. Login juga menerima username
akun lama, email, atau nomor HP.
Password di-hash dengan scrypt.
Akun lama tanpa username/email tetap dapat login memakai nomor HP.
Password akun tetap di-hash dengan scrypt dan data akun disimpan di database
SQLite lokal. Pesan chat dan unggahan tersimpan di folder data/ pada komputer
yang menjalankan server.
Pendaftaran/login tidak berfungsi jika halaman dibuka langsung sebagai file HTML
atau melalui Live Server. Ukuran lampiran maksimal 15 MB; format yang didukung:
JPG, PNG, GIF, WEBP, PDF, TXT, CSV, DOC/DOCX, XLS/XLSX, dan ZIP.

Folder assets/ menyimpan gambar produk dan banner. Ganti gambar dengan mengubah
atribut src di file contoh teras sembako baru.html.

Admin chat menyediakan pilihan emoji berdasarkan kategori dan pencarian, serta
mendukung gambar, PDF, dokumen, spreadsheet, TXT, CSV, dan ZIP hingga 15 MB.
Gunakan tombol emoji pada kotak pesan; tombol lampiran untuk memilih file.
Jika muncul HTTP 403/Forbidden saat admin chat dibuka, pastikan domain menjalankan
server Node.js proyek ini dan bukan hanya menyajikan file HTML secara statis.
Jika muncul "Failed to fetch" di admin chat, jalankan npm.cmd start dan buka
halaman admin melalui http://localhost:3000; API chat tidak tersedia melalui
file HTML atau Live Server.

Deploy server menggunakan Render:
1. Gunakan repository GitHub private
   https://github.com/teras-sembako/terassembako030-gmail.com.git dan unggah kode
   proyek. Jangan unggah folder data/, node_modules/, file .env, atau data akun pelanggan.
2. Di Render, buat Blueprint dari repository yang memuat render.yaml dan isi
   CHAT_ADMIN_PASSWORD sebagai secret.
3. Setelah deploy berhasil, gunakan alamat .onrender.com yang diberikan Render.
Database SQLite berada di filesystem server. Penyimpanan Render Free bersifat
sementara, sehingga database dan unggahan dapat hilang saat server dibuat ulang.
Render Free tidak menyediakan disk persisten. Jika memakai paket atau hosting
yang menyediakan disk persisten, atur TERAS_DATA_DIR ke path mount disk tersebut
agar database dan gambar tetap tersimpan setelah server dibuat ulang.

Deploy tampilan statis gratis ke Netlify:
1. Jalankan npm run build:netlify di folder proyek ini (Node.js 18+).
2. Folder dist berisi halaman Beranda, Produk, Kontak, aset, dan katalog publik.
   Proses build hanya menyalin file publik yang diperlukan; data pelanggan,
   chat, server, rahasia, dan halaman admin tidak disertakan.
3. Masuk ke Netlify, pilih Add new site > Deploy manually, lalu unggah folder
   dist. Netlify akan membuat alamat gratis berakhiran .netlify.app. Untuk
   memilih nama, atur Site configuration > Site details > Change site name
   setelah deploy; nama hanya bisa dipakai jika tersedia.
4. Build Netlify dari repository memakai netlify.toml; perintah build-nya
   adalah npm run build:netlify.

Versi Netlify ini hanya tampilan statis. Login pelanggan, checkout yang
memerlukan akun, admin, upload produk/promo, testimoni server, dan chat admin
tidak berfungsi. Katalog publik saat build dan tautan WhatsApp tetap tersedia.
Jangan unggah seluruh folder proyek secara manual; unggah folder dist saja.
