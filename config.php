<?php
declare(strict_types=1);
session_start();
date_default_timezone_set('Asia/Jakarta');
const DB_HOST='localhost';
const DB_NAME='teras_sembako';
const DB_USER='root';
const DB_PASS='';
const ADMIN_USER='admin';
const ADMIN_PASS='GantiPasswordAdmin!2026'; // Ganti sebelum website dipublikasikan.
function db(): PDO {
 static $pdo=null;
 if($pdo===null){
  $pdo=new PDO('mysql:host='.DB_HOST.';dbname='.DB_NAME.';charset=utf8mb4',DB_USER,DB_PASS,[
   PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION,
   PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC
  ]);
 }
 return $pdo;
}
function require_admin(): void {
 if(empty($_SESSION['stock_admin'])){http_response_code(401);header('Content-Type: application/json');echo json_encode(['ok'=>false,'message'=>'Silakan login admin.']);exit;}
}
function e($v): string {return htmlspecialchars((string)$v,ENT_QUOTES,'UTF-8');}
