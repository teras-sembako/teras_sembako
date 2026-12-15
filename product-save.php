<?php
require __DIR__.'/config.php';admin_required();header('Content-Type: application/json; charset=utf-8');
try{
 $d=json_decode(file_get_contents('php://input'),true,512,JSON_THROW_ON_ERROR);
 $name=trim((string)($d['name']??''));if($name==='')throw new Exception('Nama produk wajib diisi.');
 $pdo=db();$pdo->beginTransaction();
 $q=$pdo->prepare("INSERT INTO products(name,unit,weight,price) VALUES(?,?,?,0)");$q->execute([$name,trim((string)($d['unit']??'')),trim((string)($d['weight']??''))]);
 $id=(int)$pdo->lastInsertId();
 $pdo->prepare("INSERT INTO monthly_stock(product_id,year,month,opening) VALUES(?,?,?,0)")->execute([$id,(int)$d['year'],(int)$d['month']]);
 $pdo->commit();echo json_encode(['ok'=>true,'id'=>$id]);
}catch(Throwable $e){if(isset($pdo)&&$pdo->inTransaction())$pdo->rollBack();http_response_code(400);echo json_encode(['ok'=>false,'message'=>$e->getMessage()]);}
