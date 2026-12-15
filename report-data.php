<?php
require __DIR__.'/config.php';
header('Content-Type: application/json; charset=utf-8');
if(empty($_SESSION['stock_admin'])){http_response_code(401);echo json_encode(['ok'=>false,'message'=>'Silakan login admin.']);exit;}
$year=max(2020,min(2100,(int)($_GET['year']??date('Y'))));
$month=max(1,min(12,(int)($_GET['month']??date('n'))));
$type=$_GET['type']??'monthly';
if(!in_array($type,['daily','monthly'],true)){http_response_code(400);echo json_encode(['ok'=>false,'message'=>'Jenis laporan tidak valid.']);exit;}
try{
 $pdo=db();$stmt=$pdo->prepare("SELECT p.id,p.name,p.unit,p.weight,ms.opening,ms.note FROM products p JOIN monthly_stock ms ON ms.product_id=p.id AND ms.year=? AND ms.month=? WHERE p.active=1 ORDER BY p.id");
 $stmt->execute([$year,$month]);$products=$stmt->fetchAll();
 $moves=$pdo->prepare("SELECT day,stock_in,stock_out FROM stock_movements WHERE product_id=? AND year=? AND month=? ORDER BY day");
 $names=[1=>'Januari',2=>'Februari',3=>'Maret',4=>'April',5=>'Mei',6=>'Juni',7=>'Juli',8=>'Agustus',9=>'September',10=>'Oktober',11=>'November',12=>'Desember'];
 $items=[];
 foreach($products as $p){
  $moves->execute([$p['id'],$year,$month]);$byDay=[];
  foreach($moves->fetchAll() as $m)$byDay[(int)$m['day']]=$m;
  $running=(float)$p['opening'];$totalIn=0;$totalOut=0;$days=[];
  for($d=1;$d<=31;$d++){
   $m=$byDay[$d]??['stock_in'=>0,'stock_out'=>0];$in=(float)$m['stock_in'];$out=(float)$m['stock_out'];
   $running+=$in-$out;$totalIn+=$in;$totalOut+=$out;
   $days[]=['day'=>$d,'in'=>$in,'out'=>$out,'running'=>$running];
  }
  $items[]=['name'=>$p['name'],'unit'=>$p['unit'],'weight'=>$p['weight'],'opening'=>(float)$p['opening'],'total_in'=>$totalIn,'total_out'=>$totalOut,'ending'=>$running,'status'=>$running<=0?'STOK HABIS':'TERSEDIA','note'=>$p['note'],'days'=>$days];
 }
 echo json_encode(['ok'=>true,'type'=>$type,'year'=>$year,'month'=>$month,'period'=>$names[$month].' '.$year,'items'=>$items],JSON_UNESCAPED_UNICODE|JSON_INVALID_UTF8_SUBSTITUTE);
}catch(Throwable $e){http_response_code(500);echo json_encode(['ok'=>false,'message'=>'Gagal menyiapkan laporan.']);}
