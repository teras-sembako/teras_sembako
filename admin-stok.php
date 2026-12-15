<?php
require __DIR__.'/config.php';
if(isset($_POST['login'])){
 if(hash_equals(ADMIN_USER,(string)($_POST['username']??''))&&hash_equals(ADMIN_PASS,(string)($_POST['password']??''))){
  $_SESSION['stock_admin']=true;header('Location: admin-stok.php');exit;
 }$error='Username atau password salah.';
}
if(isset($_GET['logout'])){unset($_SESSION['stock_admin']);header('Location: admin-stok.php');exit;}
if(empty($_SESSION['stock_admin'])):
?><!doctype html><html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Login Admin | Teras Sembako</title><link rel="stylesheet" href="admin.css"></head><body class="login-page"><form method="post" class="login-card"><img class="login-logo" src="logo-teras-sembako.webp" alt="Logo Teras Sembako"><p class="eyebrow">TERAS SEMBAKO</p><h1>Login Admin Toko</h1><p>Masuk untuk mengelola stok opname harian.</p><?php if(!empty($error)):?><div class="alert"><?=e($error)?></div><?php endif;?><label>Username<input name="username" required autocomplete="username"></label><label>Password<input type="password" name="password" required autocomplete="current-password"></label><button name="login" value="1">Masuk ke Admin</button><small>Default: admin / GantiPasswordAdmin!2026</small><a href="index.html">← Kembali ke website customer</a></form></body></html><?php exit; endif; ?>
<!doctype html><html lang="id"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Admin Stock Opname | Teras Sembako</title><link rel="stylesheet" href="admin.css"></head>
<body><header class="top"><div><img class="header-logo" src="logo-teras-sembako.webp" alt="Logo Teras Sembako"><div><b>TERAS SEMBAKO</b><small>ADMIN STOCK OPNAME</small></div></div><nav><section class="live-clock" aria-live="off">
 <div class="clock-icon">◷</div>
 <div class="clock-content">
  <span class="clock-label">WAKTU SEKARANG · WIB</span>
  <strong id="liveTime">--:--:--</strong>
  <span id="liveDate">Memuat hari dan tanggal...</span>
 </div>
 <span class="live-indicator"><i></i> LIVE</span>
</section><a href="index.html" target="_blank">Lihat Website Customer ↗</a><a href="?logout=1">Keluar</a></nav></header>
<main class="wrap"><section class="intro"><div><p class="eyebrow">INVENTARIS TOKO</p><h1>Form Stock Opname</h1><p>Format mengikuti lembar Excel: stok awal, IN/OUT harian, stok akhir, dan keterangan.</p></div><div class="period"><label>Bulan<select id="month"><?php for($m=1;$m<=12;$m++):?><option value="<?=$m?>" <?=$m==(int)date('n')?'selected':''?>><?=['','Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'][$m]?></option><?php endfor;?></select></label><label>Tahun<input id="year" type="number" min="2020" max="2100" value="<?=date('Y')?>"></label><button id="loadBtn" class="secondary">Tampilkan</button></div></section>
<section class="stats"><article><span>Jumlah Barang</span><b id="totalProducts">0</b></article><article><span>Stok Tersedia</span><b id="availableCount">0</b></article><article class="danger-stat"><span>Stok Habis / Minus</span><b id="emptyCount">0</b></article><article><span>Periode Aktif</span><b id="periodLabel">—</b></article></section>
<div class="toolbar"><div><h2>Data Stok Opname</h2><p>Isi angka pada kolom IN (barang masuk) dan OUT (barang keluar). Kolom kosong dianggap tidak ada pergerakan.</p></div><div class="actions report-actions">
<label class="report-select">Jenis laporan<select id="reportType"><option value="daily">Stock Opname Harian</option><option value="monthly" selected>Rekap Bulanan</option></select></label>
<button type="button" class="secondary" id="exportPdf">PDF</button>
<button type="button" class="secondary" id="exportExcel">Excel</button>
<button type="button" class="secondary" id="exportJpg">JPG</button>
<button type="button" class="secondary" id="exportPng">PNG</button>
<button id="addProduct" class="secondary">+ Tambah Barang</button><button id="saveBtn">Simpan Perubahan</button></div></div>
<div class="legend"><span><i class="red-dot"></i> Stok akhir 0 atau minus / STOK HABIS</span><span><i class="green-dot"></i> Stok tersedia</span><span>Geser tabel ke samping untuk tanggal berikutnya.</span></div>
<div id="status" role="status"></div><div class="table-wrap"><table id="stockTable"><thead id="tableHead"></thead><tbody id="tableBody"><tr><td>Memuat data...</td></tr></tbody></table></div>
<p class="footnote">Rumus stok akhir: Stok Awal + total IN − total OUT. Data awal Juli–Desember 2026 diimpor dari file Excel yang Anda unggah. Keterangan Excel dipertahankan.</p>
</main>
<script src="admin.js"></script></body></html>
