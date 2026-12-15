<?php
require __DIR__.'/config.php';
header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store, no-cache, must-revalidate');
try{
 $mode=$_GET['mode']??'month';
 $year=max(2020,min(2100,(int)($_GET['year']??date('Y'))));
 $month=max(1,min(12,(int)($_GET['month']??date('n'))));
 if($mode==='summary'){
  $stmt=db()->prepare("SELECT p.name,p.unit,ms.opening,
   COALESCE(SUM(CASE WHEN sm.day<=DAY(CURDATE()) THEN sm.stock_in ELSE 0 END),0) ins,
   COALESCE(SUM(CASE WHEN sm.day<=DAY(CURDATE()) THEN sm.stock_out ELSE 0 END),0) outs
   FROM products p JOIN monthly_stock ms ON ms.product_id=p.id AND ms.year=? AND ms.month=?
   LEFT JOIN stock_movements sm ON sm.product_id=p.id AND sm.year=ms.year AND sm.month=ms.month
   WHERE p.active=1 GROUP BY p.id,p.name,p.unit,ms.opening");
  $stmt->execute([$year,$month]);$rows=$stmt->fetchAll();
  $groups=['beras'=>0,'minyak'=>0,'telur'=>0,'gula'=>0,'terigu'=>0];
  foreach($rows as &$r){
   $r['ending']=(float)$r['opening']+(float)$r['ins']-(float)$r['outs'];
   $n=mb_strtolower($r['name']);
   foreach(['beras'=>'beras','minyak'=>'minyak','telur'=>'telor|telur','gula'=>'gula','terigu'=>'terigu|tarigu'] as $k=>$pattern){
    if(preg_match('/'.$pattern.'/u',$n)){if($r['ending']>0)$groups[$k]=1;break;}
   }
  }
  echo json_encode(['ok'=>true,'year'=>$year,'month'=>$month,'groups'=>$groups,'items'=>$rows]);exit;
 }
 $stmt=db()->prepare("SELECT p.id,p.name,p.unit,p.weight,ms.opening,ms.note
  FROM products p JOIN monthly_stock ms ON ms.product_id=p.id AND ms.year=? AND ms.month=?
  WHERE p.active=1 ORDER BY p.id");
 $stmt->execute([$year,$month]);$items=$stmt->fetchAll();
 $move=db()->prepare("SELECT day,stock_in,stock_out FROM stock_movements WHERE product_id=? AND year=? AND month=?");
 foreach($items as &$p){
  $p['days']=array_fill(1,31,['in'=>null,'out'=>null]);
  $move->execute([$p['id'],$year,$month]);
  foreach($move->fetchAll() as $v)$p['days'][(int)$v['day']]=['in'=>(float)$v['stock_in'],'out'=>(float)$v['stock_out']];
  $p['ending']=(float)$p['opening'];
  foreach($p['days'] as $v)$p['ending']+=(float)($v['in']??0)-(float)($v['out']??0);
 }
 echo json_encode(['ok'=>true,'year'=>$year,'month'=>$month,'items'=>$items],JSON_INVALID_UTF8_SUBSTITUTE);
}catch(Throwable $e){http_response_code(500);echo json_encode(['ok'=>false,'message'=>'Gagal membaca data stok.','detail'=>$e->getMessage()]);}
