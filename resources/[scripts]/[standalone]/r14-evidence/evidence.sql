ALTER TABLE `player_vehicles`
ADD `evidence` longtext;

CREATE TABLE IF NOT EXISTS `ev_identifiers` (
  `identifier` varchar(255) NOT NULL,
  `citizenid` varchar(50) NOT NULL,
  `bloodtype` varchar(50) NOT NULL,
  `fingerprint` varchar(50) NOT NULL,    
   PRIMARY KEY (`identifier`)
) ENGINE=InnoDB;

