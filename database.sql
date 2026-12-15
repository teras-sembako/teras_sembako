CREATE DATABASE IF NOT EXISTS teras_sembako CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE teras_sembako;

CREATE TABLE IF NOT EXISTS products (
 id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(180) NOT NULL UNIQUE,
 unit VARCHAR(40) DEFAULT '', weight DECIMAL(14,3) NULL, active TINYINT(1) NOT NULL DEFAULT 1,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS monthly_stock (
 id INT AUTO_INCREMENT PRIMARY KEY, product_id INT NOT NULL, year SMALLINT NOT NULL, month TINYINT NOT NULL,
 opening DECIMAL(14,3) NOT NULL DEFAULT 0, note TEXT NULL,
 UNIQUE KEY uq_product_period(product_id,year,month),
 CONSTRAINT fk_month_product FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stock_movements (
 id BIGINT AUTO_INCREMENT PRIMARY KEY, product_id INT NOT NULL, year SMALLINT NOT NULL, month TINYINT NOT NULL,
 day TINYINT NOT NULL, stock_in DECIMAL(14,3) NOT NULL DEFAULT 0, stock_out DECIMAL(14,3) NOT NULL DEFAULT 0,
 UNIQUE KEY uq_daily_movement(product_id,year,month,day),
 CONSTRAINT fk_movement_product FOREIGN KEY(product_id) REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;

INSERT IGNORE INTO products(id,name,unit,weight) VALUES
(1,'Beras Bulat','kg',25),
(2,'Beras Panjang','kg',25),
(3,'minyak Goreng curah 1/4','gr',3000),
(4,'Telor Ayam','gr',15000),
(5,'Tarigu Tulip bal','gr',25000),
(6,'Gula Putih curah','gr',3000),
(7,'minyak Goreng curah 1/2','gr',3000),
(8,'Garam Kemasan','pcs',NULL),
(9,'Terigu Tulip Kemasan','Pcs',10),
(10,'Terigu Segitiga biru kemasan','Pcs',12),
(11,'Minyak goreng kunci mas 2 ltr','Ltr / Pcs',6),
(12,'Minyak goreng Rizky 800 ml botol','Btl',12),
(13,'Santan Kara','Pcs',36),
(14,'Kecap Bango 700 ml','Pcs',12),
(15,'Gulaku Kuning','Kg',24),
(16,'Royco Ayam 220 gr','Pcs',24),
(17,'Sasa Mecin','Pcs',48),
(18,'Royco ayam sapi sachet','Pcs',NULL);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (1,2026,7,50,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(1,2026,7,24,0,2),
(1,2026,7,27,0,0.5),
(1,2026,7,29,0,1),
(1,2026,7,30,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (2,2026,7,50,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(2,2026,7,16,0,10),
(2,2026,7,17,0,11),
(2,2026,7,18,25,0),
(2,2026,7,21,0,10),
(2,2026,7,24,0,11),
(2,2026,7,26,0,10),
(2,2026,7,27,0,4),
(2,2026,7,28,0,6),
(2,2026,7,30,25,0),
(2,2026,7,31,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (3,2026,7,3000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(3,2026,7,24,0,250),
(3,2026,7,29,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (4,2026,7,15000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(4,2026,7,16,0,1000),
(4,2026,7,17,0,250),
(4,2026,7,18,0,3000),
(4,2026,7,23,0,2000),
(4,2026,7,24,0,1850),
(4,2026,7,25,0,2500),
(4,2026,7,26,22000,3500),
(4,2026,7,27,0,2500),
(4,2026,7,28,0,750),
(4,2026,7,29,0,1250),
(4,2026,7,30,0,1635),
(4,2026,7,31,0,2885) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (5,2026,7,25000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(5,2026,7,17,0,2000),
(5,2026,7,23,0,2000),
(5,2026,7,24,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (6,2026,7,3000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(6,2026,7,23,0,250),
(6,2026,7,26,0,1000) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (7,2026,7,3000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(7,2026,7,25,0,1000) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (1,2026,8,45.5,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(1,2026,8,1,0,2),
(1,2026,8,2,0,3),
(1,2026,8,4,0,2),
(1,2026,8,6,0,5),
(1,2026,8,8,0,0.5),
(1,2026,8,9,0,0.63),
(1,2026,8,10,0,12),
(1,2026,8,12,0,1),
(1,2026,8,13,0,1.5),
(1,2026,8,17,0,1),
(1,2026,8,18,0,1),
(1,2026,8,19,0,6),
(1,2026,8,20,50,1),
(1,2026,8,21,0,3),
(1,2026,8,23,0,1),
(1,2026,8,24,0,3.5),
(1,2026,8,26,0,5.5),
(1,2026,8,27,0,2.5),
(1,2026,8,28,0,1.5),
(1,2026,8,29,0,1),
(1,2026,8,30,0,3.5),
(1,2026,8,31,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (2,2026,8,41,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(2,2026,8,1,0,11),
(2,2026,8,3,0,2),
(2,2026,8,4,0,11),
(2,2026,8,6,0,1),
(2,2026,8,8,25,10),
(2,2026,8,9,0,1),
(2,2026,8,10,0,1.62),
(2,2026,8,11,0,6),
(2,2026,8,13,50,1),
(2,2026,8,14,0,10.5),
(2,2026,8,15,0,1),
(2,2026,8,18,0,10),
(2,2026,8,19,0,4),
(2,2026,8,20,0,1.5),
(2,2026,8,21,0,4),
(2,2026,8,23,25,10),
(2,2026,8,24,0,2),
(2,2026,8,25,0,1.5),
(2,2026,8,26,0,17),
(2,2026,8,27,0,1),
(2,2026,8,28,0,0.5),
(2,2026,8,29,0,10),
(2,2026,8,30,75,1),
(2,2026,8,31,0,6) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (3,2026,8,2500,'1500.0') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(3,2026,8,2,0,250),
(3,2026,8,5,0,250),
(3,2026,8,10,0,500),
(3,2026,8,11,0,250),
(3,2026,8,12,0,250),
(3,2026,8,13,0,250),
(3,2026,8,18,0,250),
(3,2026,8,19,0,500),
(3,2026,8,20,3000,0),
(3,2026,8,24,0,250),
(3,2026,8,25,0,750),
(3,2026,8,26,0,250),
(3,2026,8,27,0,250),
(3,2026,8,30,0,500) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (4,2026,8,13820,'-3879 (kurang timbangan)') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(4,2026,8,1,0,2000),
(4,2026,8,2,0,500),
(4,2026,8,3,0,3000),
(4,2026,8,4,28000,4540),
(4,2026,8,6,0,4000),
(4,2026,8,7,0,4620),
(4,2026,8,8,0,5000),
(4,2026,8,9,0,1000),
(4,2026,8,10,0,3000),
(4,2026,8,11,31245,7750),
(4,2026,8,12,0,2500),
(4,2026,8,13,0,3070),
(4,2026,8,14,0,140),
(4,2026,8,15,0,2500),
(4,2026,8,17,0,3000),
(4,2026,8,18,0,1500),
(4,2026,8,19,0,820),
(4,2026,8,20,0,7500),
(4,2026,8,21,22865,5070),
(4,2026,8,22,0,3500),
(4,2026,8,24,0,4350),
(4,2026,8,25,0,525),
(4,2026,8,26,0,4650),
(4,2026,8,28,0,3750),
(4,2026,8,29,0,1250),
(4,2026,8,30,0,3570) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (5,2026,8,20750,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(5,2026,8,7,0,1000),
(5,2026,8,12,0,250),
(5,2026,8,16,0,2000),
(5,2026,8,18,0,250),
(5,2026,8,19,0,250),
(5,2026,8,25,0,750),
(5,2026,8,30,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (6,2026,8,1750,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(6,2026,8,10,0,250),
(6,2026,8,13,0,1000),
(6,2026,8,16,3000,0),
(6,2026,8,19,0,500),
(6,2026,8,20,0,250),
(6,2026,8,21,0,500),
(6,2026,8,23,0,250),
(6,2026,8,25,0,250),
(6,2026,8,26,0,500),
(6,2026,8,27,0,250),
(6,2026,8,28,0,500),
(6,2026,8,29,6000,0),
(6,2026,8,30,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (7,2026,8,2000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(7,2026,8,17,0,500),
(7,2026,8,20,2000,0),
(7,2026,8,25,0,500) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (8,2026,8,7,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(8,2026,8,13,0,1),
(8,2026,8,20,0,1),
(8,2026,8,23,0,2),
(8,2026,8,28,0,1),
(8,2026,8,29,40,0),
(8,2026,8,30,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (9,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(9,2026,8,1,0,1),
(9,2026,8,10,10,0),
(9,2026,8,13,0,1),
(9,2026,8,15,0,2),
(9,2026,8,16,10,0),
(9,2026,8,20,0,3),
(9,2026,8,23,0,1),
(9,2026,8,26,0,2),
(9,2026,8,29,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (10,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(10,2026,8,8,24,0),
(10,2026,8,16,0,1),
(10,2026,8,18,0,2),
(10,2026,8,20,0,1),
(10,2026,8,23,0,1),
(10,2026,8,24,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (11,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(11,2026,8,4,12,0),
(11,2026,8,6,0,2),
(11,2026,8,8,0,3),
(11,2026,8,10,0,1),
(11,2026,8,12,0,1),
(11,2026,8,13,0,1),
(11,2026,8,15,0,2),
(11,2026,8,16,6,1),
(11,2026,8,18,0,1),
(11,2026,8,20,0,1),
(11,2026,8,21,0,3),
(11,2026,8,23,6,1),
(11,2026,8,24,0,2),
(11,2026,8,25,0,1),
(11,2026,8,27,0,1),
(11,2026,8,28,0,2),
(11,2026,8,29,6,0),
(11,2026,8,30,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (12,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(12,2026,8,4,12,0),
(12,2026,8,7,0,1),
(12,2026,8,10,0,1),
(12,2026,8,18,0,1),
(12,2026,8,19,0,1),
(12,2026,8,21,0,1),
(12,2026,8,24,0,1),
(12,2026,8,28,0,1),
(12,2026,8,29,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (13,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(13,2026,8,4,36,0),
(13,2026,8,8,0,2),
(13,2026,8,9,0,1),
(13,2026,8,15,0,1),
(13,2026,8,16,0,2),
(13,2026,8,20,0,1),
(13,2026,8,21,0,1),
(13,2026,8,25,0,2),
(13,2026,8,27,0,1),
(13,2026,8,30,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (14,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(14,2026,8,8,12,0),
(14,2026,8,10,0,1),
(14,2026,8,16,0,1),
(14,2026,8,20,0,2),
(14,2026,8,27,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (15,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(15,2026,8,8,24,0),
(15,2026,8,10,0,1),
(15,2026,8,15,0,3),
(15,2026,8,18,0,1),
(15,2026,8,20,0,2),
(15,2026,8,21,0,2),
(15,2026,8,24,0,3),
(15,2026,8,26,0,1),
(15,2026,8,29,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (16,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(16,2026,8,8,24,0),
(16,2026,8,10,0,2),
(16,2026,8,11,0,1),
(16,2026,8,15,0,2),
(16,2026,8,20,0,2),
(16,2026,8,26,0,2),
(16,2026,8,28,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (17,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(17,2026,8,8,48,0),
(17,2026,8,20,0,2),
(17,2026,8,28,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (18,2026,8,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(18,2026,8,20,72,2),
(18,2026,8,26,0,1),
(18,2026,8,28,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (1,2026,9,35.37,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(1,2026,9,2,0,3.5),
(1,2026,9,3,0,1),
(1,2026,9,5,0,1.5),
(1,2026,9,6,0,0.5),
(1,2026,9,9,0,0.5),
(1,2026,9,10,0,1),
(1,2026,9,13,0,1),
(1,2026,9,14,0,1),
(1,2026,9,15,0,1.63),
(1,2026,9,20,0,1),
(1,2026,9,21,0,1.5),
(1,2026,9,22,0,1),
(1,2026,9,23,0,1),
(1,2026,9,24,0,1),
(1,2026,9,25,0,1),
(1,2026,9,28,0,5.5),
(1,2026,9,29,0,1),
(1,2026,9,30,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (2,2026,9,91.38,'1kg tumpeng') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(2,2026,9,1,0,2),
(2,2026,9,2,0,7),
(2,2026,9,3,0,16.5),
(2,2026,9,5,0,6),
(2,2026,9,6,0,3),
(2,2026,9,7,0,11),
(2,2026,9,8,0,1),
(2,2026,9,9,0,5),
(2,2026,9,10,0,5),
(2,2026,9,11,0,1),
(2,2026,9,12,50,6),
(2,2026,9,13,0,3),
(2,2026,9,14,0,13),
(2,2026,9,15,0,3),
(2,2026,9,16,0,5),
(2,2026,9,17,0,6),
(2,2026,9,18,0,5),
(2,2026,9,19,0,5),
(2,2026,9,20,0,10),
(2,2026,9,21,0,6),
(2,2026,9,22,25,0),
(2,2026,9,23,0,1),
(2,2026,9,25,0,15),
(2,2026,9,28,0,5),
(2,2026,9,29,0,1),
(2,2026,9,30,50,0) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (3,2026,9,1000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(3,2026,9,4,0,250),
(3,2026,9,5,3000,0),
(3,2026,9,10,0,250),
(3,2026,9,14,0,250),
(3,2026,9,15,0,250),
(3,2026,9,18,0,250),
(3,2026,9,21,0,500),
(3,2026,9,22,0,250),
(3,2026,9,28,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (4,2026,9,12825,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(4,2026,9,1,0,3000),
(4,2026,9,2,0,3980),
(4,2026,9,3,0,2270),
(4,2026,9,4,3000,4030),
(4,2026,9,5,14525,490),
(4,2026,9,6,0,2750),
(4,2026,9,7,0,1000),
(4,2026,9,8,0,1300),
(4,2026,9,9,0,2570),
(4,2026,9,10,0,1750),
(4,2026,9,11,0,2500),
(4,2026,9,12,4724,500),
(4,2026,9,13,0,4270),
(4,2026,9,14,10165,3035),
(4,2026,9,15,0,1000),
(4,2026,9,16,0,4855),
(4,2026,9,18,0,500),
(4,2026,9,19,15114,3000),
(4,2026,9,20,0,250),
(4,2026,9,21,0,2250),
(4,2026,9,22,0,250),
(4,2026,9,23,0,500),
(4,2026,9,24,0,3000),
(4,2026,9,26,0,2000),
(4,2026,9,27,0,1000),
(4,2026,9,28,0,4250),
(4,2026,9,30,0,500) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (5,2026,9,16000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(5,2026,9,8,0,250),
(5,2026,9,10,0,250),
(5,2026,9,16,0,250),
(5,2026,9,19,0,500),
(5,2026,9,22,0,250),
(5,2026,9,23,0,250),
(5,2026,9,25,0,750),
(5,2026,9,27,0,3000),
(5,2026,9,28,0,2000),
(5,2026,9,29,0,1000) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (6,2026,9,6250,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(6,2026,9,1,0,500),
(6,2026,9,8,0,250),
(6,2026,9,12,0,2000),
(6,2026,9,15,10000,1250),
(6,2026,9,16,0,2750),
(6,2026,9,19,0,2500),
(6,2026,9,21,0,2500),
(6,2026,9,22,0,250),
(6,2026,9,25,0,500),
(6,2026,9,27,0,2000),
(6,2026,9,29,0,3000),
(6,2026,9,30,10000,0) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (7,2026,9,3000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(7,2026,9,4,0,1000),
(7,2026,9,8,0,500),
(7,2026,9,16,0,500),
(7,2026,9,19,0,500),
(7,2026,9,20,0,1000),
(7,2026,9,22,4000,0),
(7,2026,9,28,0,1000) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (8,2026,9,41,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(8,2026,9,3,0,2),
(8,2026,9,11,0,1),
(8,2026,9,17,0,1),
(8,2026,9,20,0,1),
(8,2026,9,22,0,1),
(8,2026,9,25,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (9,2026,9,8,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(9,2026,9,3,0,2),
(9,2026,9,4,0,1),
(9,2026,9,5,10,2),
(9,2026,9,11,0,1),
(9,2026,9,13,0,1),
(9,2026,9,19,0,3),
(9,2026,9,24,0,1),
(9,2026,9,28,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (10,2026,9,18,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(10,2026,9,2,0,1),
(10,2026,9,5,0,1),
(10,2026,9,17,0,1),
(10,2026,9,19,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (11,2026,9,6,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(11,2026,9,1,0,1),
(11,2026,9,4,0,1),
(11,2026,9,5,6,2),
(11,2026,9,9,0,1),
(11,2026,9,14,0,1),
(11,2026,9,15,0,1),
(11,2026,9,16,0,1),
(11,2026,9,19,6,2),
(11,2026,9,21,0,1),
(11,2026,9,24,0,2),
(11,2026,9,27,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (12,2026,9,4,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(12,2026,9,3,0,1),
(12,2026,9,4,0,1),
(12,2026,9,5,12,0),
(12,2026,9,9,0,2),
(12,2026,9,15,0,1),
(12,2026,9,16,0,1),
(12,2026,9,19,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (13,2026,9,24,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(13,2026,9,1,0,3),
(13,2026,9,6,0,1),
(13,2026,9,9,0,1),
(13,2026,9,19,0,2),
(13,2026,9,21,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (14,2026,9,6,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(14,2026,9,4,0,1),
(14,2026,9,9,0,2),
(14,2026,9,16,0,1),
(14,2026,9,19,12,2),
(14,2026,9,25,0,1),
(14,2026,9,26,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (15,2026,9,10,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(15,2026,9,1,0,3),
(15,2026,9,5,0,1),
(15,2026,9,10,0,1),
(15,2026,9,12,0,2),
(15,2026,9,13,0,1),
(15,2026,9,14,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (16,2026,9,13,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(16,2026,9,2,0,1),
(16,2026,9,3,0,2),
(16,2026,9,7,0,2),
(16,2026,9,13,0,2),
(16,2026,9,17,0,2),
(16,2026,9,24,0,2),
(16,2026,9,28,0,2),
(16,2026,9,30,24,0) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (17,2026,9,44,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(17,2026,9,11,0,1),
(17,2026,9,13,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (18,2026,9,68,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(18,2026,9,4,0,4),
(18,2026,9,8,0,2),
(18,2026,9,13,0,8),
(18,2026,9,14,0,2),
(18,2026,9,15,72,14),
(18,2026,9,16,0,1),
(18,2026,9,19,0,13),
(18,2026,9,21,0,2),
(18,2026,9,27,0,24),
(18,2026,9,28,0,12) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (1,2026,10,9.74,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(1,2026,10,1,0,1),
(1,2026,10,4,25,0),
(1,2026,10,5,0,1.72),
(1,2026,10,7,0,1),
(1,2026,10,8,0,1),
(1,2026,10,9,0,1.3),
(1,2026,10,10,0,2.75),
(1,2026,10,11,0,1),
(1,2026,10,12,0,2),
(1,2026,10,13,0,2.5),
(1,2026,10,14,0,1.5),
(1,2026,10,18,0,1),
(1,2026,10,19,0,1.5),
(1,2026,10,20,0,1),
(1,2026,10,21,0,1),
(1,2026,10,23,0,1),
(1,2026,10,24,50,0),
(1,2026,10,29,0,7),
(1,2026,10,31,0,6) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (2,2026,10,74.88,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(2,2026,10,1,0,25),
(2,2026,10,3,0,11),
(2,2026,10,4,25,0),
(2,2026,10,5,0,5),
(2,2026,10,6,0,5),
(2,2026,10,8,0,9),
(2,2026,10,9,0,5),
(2,2026,10,10,0,11),
(2,2026,10,11,0,1),
(2,2026,10,12,25,0),
(2,2026,10,13,0,6),
(2,2026,10,14,0,10),
(2,2026,10,16,0,5),
(2,2026,10,17,7.12,11),
(2,2026,10,18,0,1),
(2,2026,10,20,0,9),
(2,2026,10,22,0,10),
(2,2026,10,23,25,5),
(2,2026,10,24,0,10),
(2,2026,10,26,0,6),
(2,2026,10,27,0,7),
(2,2026,10,29,0,5),
(2,2026,10,30,25,0),
(2,2026,10,31,0,10) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (3,2026,10,1750,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(3,2026,10,13,0,500),
(3,2026,10,14,0,250),
(3,2026,10,17,3000,250),
(3,2026,10,18,0,250),
(3,2026,10,23,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (4,2026,10,3553,'4 pcs pecah lebih 5454') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(4,2026,10,3,14000,2000),
(4,2026,10,4,0,2525),
(4,2026,10,5,0,3000),
(4,2026,10,6,0,3500),
(4,2026,10,7,14996,1000),
(4,2026,10,8,0,3000),
(4,2026,10,9,0,3520),
(4,2026,10,10,0,3060),
(4,2026,10,11,0,3000),
(4,2026,10,12,0,500),
(4,2026,10,13,11500,2750),
(4,2026,10,14,0,600),
(4,2026,10,15,0,500),
(4,2026,10,16,0,2000),
(4,2026,10,18,0,250),
(4,2026,10,19,0,3000),
(4,2026,10,20,0,500),
(4,2026,10,21,0,500),
(4,2026,10,22,0,2500),
(4,2026,10,23,0,1450),
(4,2026,10,24,10000,0),
(4,2026,10,26,0,5250),
(4,2026,10,27,0,250),
(4,2026,10,28,0,3500),
(4,2026,10,29,0,440),
(4,2026,10,31,15350,3065) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (5,2026,10,7500,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(5,2026,10,8,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (6,2026,10,8750,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(6,2026,10,2,0,1000),
(6,2026,10,3,0,1000),
(6,2026,10,7,5000,0),
(6,2026,10,9,0,3000),
(6,2026,10,11,0,1000),
(6,2026,10,12,0,2000),
(6,2026,10,13,0,1000),
(6,2026,10,17,10000,2000),
(6,2026,10,21,0,2000),
(6,2026,10,23,0,2000),
(6,2026,10,26,0,3250),
(6,2026,10,27,0,250),
(6,2026,10,28,0,1000) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (7,2026,10,2500,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(7,2026,10,1,0,500),
(7,2026,10,8,0,1000),
(7,2026,10,17,3000,500),
(7,2026,10,19,0,500),
(7,2026,10,29,0,500) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (8,2026,10,33,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(8,2026,10,6,0,1),
(8,2026,10,10,0,1),
(8,2026,10,11,0,1),
(8,2026,10,12,0,1),
(8,2026,10,13,0,2),
(8,2026,10,26,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (9,2026,10,6,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(9,2026,10,2,0,1),
(9,2026,10,5,0,1),
(9,2026,10,9,0,1),
(9,2026,10,11,10,0),
(9,2026,10,12,0,1),
(9,2026,10,16,0,1),
(9,2026,10,19,0,1),
(9,2026,10,26,0,1),
(9,2026,10,29,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (10,2026,10,13,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(10,2026,10,2,0,1),
(10,2026,10,9,0,1),
(10,2026,10,16,0,1),
(10,2026,10,23,0,1),
(10,2026,10,26,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (11,2026,10,4,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(11,2026,10,1,0,2),
(11,2026,10,4,0,1),
(11,2026,10,6,0,1),
(11,2026,10,7,6,0),
(11,2026,10,10,0,2),
(11,2026,10,11,6,0),
(11,2026,10,12,0,1),
(11,2026,10,13,0,1),
(11,2026,10,16,0,2),
(11,2026,10,19,0,1),
(11,2026,10,20,0,1),
(11,2026,10,23,0,2),
(11,2026,10,24,6,0),
(11,2026,10,28,0,2),
(11,2026,10,31,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (12,2026,10,9,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(12,2026,10,8,0,1),
(12,2026,10,11,0,1),
(12,2026,10,17,0,1),
(12,2026,10,26,0,1),
(12,2026,10,30,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (13,2026,10,15,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(13,2026,10,10,0,2),
(13,2026,10,11,0,2),
(13,2026,10,29,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (14,2026,10,9,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(14,2026,10,3,0,2),
(14,2026,10,6,0,1),
(14,2026,10,9,0,1),
(14,2026,10,11,0,2),
(14,2026,10,19,0,2),
(14,2026,10,24,12,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (15,2026,10,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (16,2026,10,24,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(16,2026,10,3,0,2),
(16,2026,10,5,0,2),
(16,2026,10,13,0,2),
(16,2026,10,16,0,1),
(16,2026,10,19,0,2),
(16,2026,10,23,0,1),
(16,2026,10,26,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (17,2026,10,41,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(17,2026,10,3,0,2),
(17,2026,10,11,0,2),
(17,2026,10,13,0,1),
(17,2026,10,28,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (18,2026,10,58,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(18,2026,10,8,0,12),
(18,2026,10,13,0,17),
(18,2026,10,17,72,0),
(18,2026,10,23,0,11) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (1,2026,11,50.47,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(1,2026,11,1,0,2),
(1,2026,11,2,0,1.5),
(1,2026,11,4,0,1),
(1,2026,11,5,0,1),
(1,2026,11,6,0,1),
(1,2026,11,11,0,1),
(1,2026,11,13,0,1),
(1,2026,11,16,0,1),
(1,2026,11,17,0,2),
(1,2026,11,19,0,1),
(1,2026,11,20,0,2),
(1,2026,11,21,0,1),
(1,2026,11,22,0,4.56),
(1,2026,11,23,0,0.5),
(1,2026,11,24,0,3),
(1,2026,11,25,0,0.5),
(1,2026,11,26,0,0.65),
(1,2026,11,27,0,5),
(1,2026,11,28,0,2),
(1,2026,11,29,0,5) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (2,2026,11,15,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(2,2026,11,1,25,5),
(2,2026,11,2,0,10),
(2,2026,11,3,0,5),
(2,2026,11,4,0,5),
(2,2026,11,5,0,6),
(2,2026,11,7,0,6.85),
(2,2026,11,9,25,0),
(2,2026,11,10,0,12.18),
(2,2026,11,12,0,7),
(2,2026,11,14,0,5),
(2,2026,11,15,25,10),
(2,2026,11,16,0,6),
(2,2026,11,17,0,5),
(2,2026,11,18,25,3),
(2,2026,11,19,0,14),
(2,2026,11,22,25,5),
(2,2026,11,23,0,5),
(2,2026,11,24,0,10),
(2,2026,11,25,0,12),
(2,2026,11,26,0,4),
(2,2026,11,27,0,2),
(2,2026,11,28,25,0) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (3,2026,11,3250,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(3,2026,11,5,0,250),
(3,2026,11,7,0,250),
(3,2026,11,9,0,250),
(3,2026,11,10,0,500),
(3,2026,11,14,0,250),
(3,2026,11,16,0,250),
(3,2026,11,19,0,250),
(3,2026,11,22,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (4,2026,11,17739,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(4,2026,11,1,0,1000),
(4,2026,11,2,0,4375),
(4,2026,11,4,0,1250),
(4,2026,11,5,0,1350),
(4,2026,11,6,0,3280),
(4,2026,11,7,15368,0),
(4,2026,11,9,0,3000),
(4,2026,11,10,0,2850),
(4,2026,11,12,0,1060),
(4,2026,11,13,0,2250),
(4,2026,11,14,0,2250),
(4,2026,11,15,10265,5000),
(4,2026,11,16,0,5280),
(4,2026,11,17,0,1000),
(4,2026,11,18,10566,0),
(4,2026,11,20,0,1595),
(4,2026,11,21,0,2250),
(4,2026,11,22,0,2535),
(4,2026,11,24,0,500),
(4,2026,11,27,10045,1000),
(4,2026,11,28,0,1630) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (5,2026,11,7250,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(5,2026,11,5,0,250),
(5,2026,11,21,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (6,2026,11,4250,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(6,2026,11,3,25000,2000),
(6,2026,11,7,0,1000),
(6,2026,11,9,0,1000),
(6,2026,11,10,0,250),
(6,2026,11,12,0,2000),
(6,2026,11,13,0,1000),
(6,2026,11,15,0,2000),
(6,2026,11,16,0,1000),
(6,2026,11,21,0,1000),
(6,2026,11,23,0,2000),
(6,2026,11,24,0,1000),
(6,2026,11,27,0,2000) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (7,2026,11,2500,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(7,2026,11,2,0,500),
(7,2026,11,9,0,500) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (8,2026,11,25,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(8,2026,11,6,0,2),
(8,2026,11,16,0,1),
(8,2026,11,24,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (9,2026,11,8,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(9,2026,11,1,0,1),
(9,2026,11,9,0,1),
(9,2026,11,13,0,2),
(9,2026,11,19,0,1),
(9,2026,11,22,0,1),
(9,2026,11,24,0,1),
(9,2026,11,28,10,0) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (10,2026,11,8,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(10,2026,11,7,0,1),
(10,2026,11,13,0,1),
(10,2026,11,28,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (11,2026,11,4,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(11,2026,11,2,0,2),
(11,2026,11,3,6,1),
(11,2026,11,6,0,1),
(11,2026,11,7,0,1),
(11,2026,11,12,0,1),
(11,2026,11,13,0,1),
(11,2026,11,14,0,2),
(11,2026,11,15,0,1),
(11,2026,11,21,6,0),
(11,2026,11,25,0,2),
(11,2026,11,28,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (12,2026,11,4,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(12,2026,11,3,0,1),
(12,2026,11,10,0,1),
(12,2026,11,16,0,1),
(12,2026,11,17,0,1),
(12,2026,11,21,12,0),
(12,2026,11,26,0,1),
(12,2026,11,27,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (13,2026,11,9,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(13,2026,11,12,0,1),
(13,2026,11,14,0,2),
(13,2026,11,19,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (14,2026,11,12,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(14,2026,11,1,0,1),
(14,2026,11,7,0,2),
(14,2026,11,15,0,2),
(14,2026,11,21,0,2),
(14,2026,11,28,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (15,2026,11,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (16,2026,11,12,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(16,2026,11,9,0,1),
(16,2026,11,12,0,1),
(16,2026,11,16,0,1),
(16,2026,11,25,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (17,2026,11,34,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(17,2026,11,12,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (18,2026,11,90,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(18,2026,11,2,0,10),
(18,2026,11,3,72,0),
(18,2026,11,14,0,2),
(18,2026,11,20,0,3),
(18,2026,11,21,0,12),
(18,2026,11,24,0,2),
(18,2026,11,28,0,3) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (1,2026,12,14,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(1,2026,12,1,0,2.5),
(1,2026,12,4,0,2),
(1,2026,12,8,0,2),
(1,2026,12,9,0,1.5),
(1,2026,12,10,0,2.385),
(1,2026,12,11,0,3.615) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (2,2026,12,26.97,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(2,2026,12,2,0,7),
(2,2026,12,3,0,5),
(2,2026,12,4,0,2),
(2,2026,12,5,0,7),
(2,2026,12,6,50,8),
(2,2026,12,7,0,7),
(2,2026,12,9,0,5),
(2,2026,12,10,0,5) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (3,2026,12,1000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(3,2026,12,1,0,250),
(3,2026,12,8,0,500),
(3,2026,12,9,0,250) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (4,2026,12,7415,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(4,2026,12,1,0,2140),
(4,2026,12,3,0,1030) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (5,2026,12,6750,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(5,2026,12,7,0,250),
(5,2026,12,8,0,750) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (6,2026,12,13000,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(6,2026,12,1,0,1000),
(6,2026,12,2,0,2000),
(6,2026,12,4,0,1000),
(6,2026,12,5,0,2000),
(6,2026,12,6,0,1000),
(6,2026,12,9,0,2000) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (7,2026,12,1500,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(7,2026,12,8,0,500) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (8,2026,12,20,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(8,2026,12,9,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (9,2026,12,11,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(9,2026,12,2,0,1),
(9,2026,12,8,0,1),
(9,2026,12,9,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (10,2026,12,5,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(10,2026,12,1,0,1),
(10,2026,12,9,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (11,2026,12,2,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(11,2026,12,1,0,2),
(11,2026,12,3,6,0),
(11,2026,12,10,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (12,2026,12,10,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(12,2026,12,6,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (13,2026,12,4,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(13,2026,12,4,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (14,2026,12,4,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(14,2026,12,5,0,1),
(14,2026,12,8,0,2) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (15,2026,12,0,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (16,2026,12,8,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(16,2026,12,2,0,1),
(16,2026,12,3,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (17,2026,12,33,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(17,2026,12,3,0,1),
(17,2026,12,9,0,1) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);

INSERT INTO monthly_stock(product_id,year,month,opening,note) VALUES (18,2026,12,130,'') ON DUPLICATE KEY UPDATE opening=VALUES(opening),note=VALUES(note);

INSERT INTO stock_movements(product_id,year,month,day,stock_in,stock_out) VALUES
(18,2026,12,1,0,10),
(18,2026,12,8,0,12) ON DUPLICATE KEY UPDATE stock_in=VALUES(stock_in),stock_out=VALUES(stock_out);