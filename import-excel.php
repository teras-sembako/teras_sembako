<?php
require_once __DIR__.'/config.php';
if (PHP_SAPI !== 'cli' && !admin_logged_in()) { http_response_code(403); exit('Login admin diperlukan. Jalankan melalui CLI atau login terlebih dahulu.'); }
$seedFile = __DIR__.'/seed-stock.json';
if (!is_file($seedFile)) exit('File seed-stock.json tidak ditemukan.');
$data = json_decode(file_get_contents($seedFile), true);
if (!$data || empty($data['months'])) exit('Data Excel tidak terbaca.');
$pdo=db();
$pdo->beginTransaction();
try {
  $productStmt=$pdo->prepare("INSERT INTO products(name,unit,weight) VALUES(?,?,?) ON DUPLICATE KEY UPDATE unit=VALUES(unit), weight=VALUES(weight)");
  $getProduct=$pdo->prepare("SELECT id FROM products WHERE name=?");
  $monthStmt=$pdo->prepare("INSERT INTO monthly_stock(product_id,stock_year,stock_month,opening_stock,closing_stock,note) VALUES(?,?,?,?,?,?) ON DUPLICATE KEY UPDATE opening_stock=VALUES(opening_stock),closing_stock=VALUES(closing_stock),note=VALUES(note)");
  $getMonth=$pdo->prepare("SELECT id FROM monthly_stock WHERE product_id=? AND stock_year=? AND stock_month=?");
  $moveStmt=$pdo->prepare("INSERT INTO stock_movements(monthly_stock_id,day_no,qty_in,qty_out) VALUES(?,?,?,?) ON DUPLICATE KEY UPDATE qty_in=VALUES(qty_in),qty_out=VALUES(qty_out)");
  foreach($data['months'] as $month){
    foreach($month['rows'] as $row){
      $productStmt->execute([$row['name'],$row['unit'],$row['weight']]);
      $getProduct->execute([$row['name']]); $pid=(int)$getProduct->fetchColumn();
      $monthStmt->execute([$pid,$month['year'],$month['month'],$row['opening']??0,$row['closing']??0,$row['note']??'']);
      $getMonth->execute([$pid,$month['year'],$month['month']]); $mid=(int)$getMonth->fetchColumn();
      for($day=1;$day<=31;$day++){
        $move=$row['days'][(string)$day]??['in'=>0,'out'=>0];
        $moveStmt->execute([$mid,$day,$move['in']??0,$move['out']??0]);
      }
    }
  }
  $pdo->commit();
  echo 'Import berhasil: '.count($data['months']).' periode stok opname dari file Excel.';
} catch(Throwable $e) { $pdo->rollBack(); http_response_code(500); echo 'Import gagal: '.$e->getMessage(); }
