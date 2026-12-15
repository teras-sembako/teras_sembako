<?php
require __DIR__.'/config.php';
header('Content-Type: application/json; charset=utf-8');
require_admin();
try{
 $data=json_decode(file_get_contents('php://input'),true,512,JSON_THROW_ON_ERROR);
 $year=(int)($data['year']??date('Y'));$month=(int)($data['month']??date('n'));
 if($year<2020||$year>2100||$month<1||$month>12)throw new RuntimeException('Periode tidak valid.');
 $pdo=db();$pdo->beginTransaction();
 $upMonth=$pdo->prepare("INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES(?,?,?,?,?) ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note)");
 $del=$pdo->prepare("DELETE FROM stock_movements WHERE product_id=? AND year=? AND month=?");
 $ins=$pdo->prepare("INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES(?,?,?,?,?,?)");
 foreach(($data['items']??[]) as $item){
  $id=(int)$item['id'];$opening=max(0,(float)($item['opening']??0));$note=substr((string)($item['note']??''),0,2000);
  $upMonth->execute([$id,$year,$month,$opening,$note]);
  $del->execute([$id,$year,$month]);
  foreach(($item['days']??[]) as $day=>$values){
   $day=(int)$day;if($day<1||$day>31)continue;
   $in=($values['in']??'')===''?0:max(0,(float)$values['in']);
   $out=($values['out']??'')===''?0:max(0,(float)$values['out']);
   if($in!=0||$out!=0)$ins->execute([$id,$year,$month,$day,$in,$out]);
  }
 }
 $pdo->commit();echo json_encode(['ok'=>true,'message'=>'Stock opname berhasil disimpan.']);
}catch(Throwable $e){if(isset($pdo)&&$pdo->inTransaction())$pdo->rollBack();http_response_code(400);echo json_encode(['ok'=>false,'message'=>$e->getMessage()]);}
