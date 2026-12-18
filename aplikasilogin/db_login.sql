CREATE DATABASE IF NOT EXISTS `db_login`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE `db_login`;

CREATE TABLE IF NOT EXISTS `tb_login` (
  `id_login` INT(11) NOT NULL AUTO_INCREMENT,
  `email` VARCHAR(30) NOT NULL,
  `username` VARCHAR(35) NOT NULL,
  `password` VARCHAR(50) NOT NULL,
  `role` VARCHAR(16) NOT NULL,
  PRIMARY KEY (`id_login`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

INSERT INTO `tb_login` (`email`, `username`, `password`, `role`)
SELECT 'deviratna@gmail.com', 'deviratna', MD5('123'), 'admin'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM `tb_login` WHERE `username` = 'deviratna'
);

INSERT INTO `tb_login` (`email`, `username`, `password`, `role`)
SELECT 'agus@gmail.com', 'agus', MD5('123'), 'user'
FROM DUAL
WHERE NOT EXISTS (
  SELECT 1 FROM `tb_login` WHERE `username` = 'agus'
);
