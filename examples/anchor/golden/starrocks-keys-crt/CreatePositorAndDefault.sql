-- POSITOR METADATA ---------------------------------------------------------------------------------------------------
--
-- Sets up a table containing the list of available positors. Since at least one positor must be available the table is
-- set up with a default positor with identity 0. It is a Primary Key table, so running the script again does not add
-- that positor twice. The latest, point-in-time and now perspectives show the views of the positors in this table.
--
-- Positor table ------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`_Positor` (
    `Positor` smallint NOT NULL
)
PRIMARY KEY (`Positor`)
DISTRIBUTED BY HASH(`Positor`) BUCKETS 1;
INSERT INTO `public`.`_Positor` (`Positor`) VALUES (0);
