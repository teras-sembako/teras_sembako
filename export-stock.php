<?php
require __DIR__.'/config.php';
if(empty($_SESSION['stock_admin'])){http_response_code(401);exit('Akses ditolak. Silakan login admin.');}
$year=max(2020,min(2100,(int)($_GET['year']??date('Y'))));
$month=max(1,min(12,(int)($_GET['month']??date('n'))));
$type=$_GET['type']??'daily';
if(!in_array($type,['daily','monthly'],true)){http_response_code(400);exit('Jenis laporan tidak valid.');}
try{
 $pdo=db();
 $stmt=$pdo->prepare("SELECT p.id,p.name,p.unit,p.weight,ms.opening,ms.note FROM products p JOIN monthly_stock ms ON ms.product_id=p.id AND ms.year=? AND ms.month=? WHERE p.active=1 ORDER BY p.id");
 $stmt->execute([$year,$month]);$products=$stmt->fetchAll();
 $moves=$pdo->prepare("SELECT day,stock_in,stock_out FROM stock_movements WHERE product_id=? AND year=? AND month=? ORDER BY day");
 $monthNames=[1=>'Januari',2=>'Februari',3=>'Maret',4=>'April',5=>'Mei',6=>'Juni',7=>'Juli',8=>'Agustus',9=>'September',10=>'Oktober',11=>'November',12=>'Desember'];
 $period=$monthNames[$month].' '.$year;
 $filename=($type==='daily'?'stock-opname-harian-':'rekap-stock-opname-bulanan-').$year.'-'.sprintf('%02d',$month).'.csv';
 header('Content-Type: text/csv; charset=UTF-8');header('Content-Disposition: attachment; filename="'.$filename.'"');header('Cache-Control: no-store');
 $out=fopen('php://output','w');fwrite($out,"\xEF\xBB\xBF");$sep=';';
 if($type==='daily'){
  fputcsv($out,['STOCK OPNAME HARIAN - TERAS SEMBAKO',$period],$sep);
  fputcsv($out,['NO','NAMA BARANG','SATUAN','BERAT','STOK AWAL','TANGGAL','IN','OUT','STOK BERJALAN','KETERANGAN'],$sep);
  $no=0;foreach($products as $p){$no++;$moves->execute([$p['id'],$year,$month]);$byDay=[];foreach($moves->fetchAll() as $m)$byDay[(int)$m['day']]=$m;$running=(float)$p['opening'];
   for($day=1;$day<=31;$day++){$m=$byDay[$day]??['stock_in'=>0,'stock_out'=>0];$in=(float)$m['stock_in'];$outQty=(float)$m['stock_out'];$running+=$in-$outQty;fputcsv($out,[$no,$p['name'],$p['unit'],$p['weight'],$p['opening'],$day,$in,$outQty,$running,$p['note']],$sep);}
  }
 }else{
  fputcsv($out,['REKAP STOCK OPNAME BULANAN - TERAS SEMBAKO',$period],$sep);
  fputcsv($out,['NO','NAMA BARANG','SATUAN','BERAT','STOK AWAL','TOTAL IN','TOTAL OUT','STOK AKHIR','STATUS','KETERANGAN'],$sep);
  $no=0;foreach($products as $p){$no++;$moves->execute([$p['id'],$year,$month]);$totalIn=0;$totalOut=0;foreach($moves->fetchAll() as $m){$totalIn+=(float)$m['stock_in'];$totalOut+=(float)$m['stock_out'];}$ending=(float)$p['opening']+$totalIn-$totalOut;fputcsv($out,[$no,$p['name'],$p['unit'],$p['weight'],$p['opening'],$totalIn,$totalOut,$ending,$ending<=0?'STOK HABIS':'TERSEDIA',$p['note']],$sep);}
 }
 fclose($out);exit;
}catch(Throwable $e){http_response_code(500);echo 'Gagal membuat laporan: '.htmlspecialchars($e->getMessage(),ENT_QUOTES,'UTF-8');}
