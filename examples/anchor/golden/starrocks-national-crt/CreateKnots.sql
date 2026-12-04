-- KNOTS --------------------------------------------------------------------------------------------------------------
--
-- Knots are used to store finite sets of values, normally used to describe states
-- of entities (through knotted attributes) or relationships (through knotted ties).
-- Knots have their own surrogate identities and are therefore immutable.
-- Values can be added to the set over time though.
-- Knots should have values that are mutually exclusive and exhaustive.
--
-- StarRocks has no sequences: an identity is given by the load. A knot is a Primary Key table, so an identity is stored once
-- (a row with an identity that is there already replaces it). That a value is there once is declared, which tells the
-- optimizer, but not enforced: the load adds only values that are not there, and ic_<knot> finds a value stored twice.
-- A knot is small, so it has one bucket, and the optimizer sends it whole to each backend that joins it. A checksum is
-- computed from the value (a generated column, which StarRocks makes nullable).
--
-- Knot table ---------------------------------------------------------------------------------------------------------
-- PAT_Föräldratyp table
-----------------------------------------------------------------------------------------------------------------------
-- Note: that PAT_Föräldratyp is unique is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `knots`.`PAT_Föräldratyp` (
    `PAT_ID` smallint NOT NULL,
    `Metadata_PAT` int NOT NULL,
    `PAT_Föräldratyp` varchar(168) NOT NULL COMMENT 'Kind of parent-child relationship between two actors, such as biological or adoptive parent.'
)
PRIMARY KEY (`PAT_ID`)
COMMENT 'Kind of parent-child relationship between two actors, such as biological or adoptive parent.'
DISTRIBUTED BY HASH(`PAT_ID`) BUCKETS 1;
-- Knot table ---------------------------------------------------------------------------------------------------------
-- GEN_Kön table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`GEN_Kön` (
    `GEN_ID` smallint NOT NULL,
    `Metadata_GEN` int NOT NULL,
    `GEN_Kön` varchar(168) NOT NULL COMMENT 'Gender of an actor.',
    `GEN_Checksum` bigint AS xx_hash3_64(CAST(`GEN_Kön` AS VARCHAR))
)
PRIMARY KEY (`GEN_ID`)
COMMENT 'Gender of an actor.'
DISTRIBUTED BY HASH(`GEN_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "GEN_Checksum"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- PLV_Yrkesnivå table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`PLV_Yrkesnivå` (
    `PLV_ID` smallint NOT NULL,
    `Metadata_PLV` int NOT NULL,
    `PLV_Yrkesnivå` varchar(1048576) NOT NULL COMMENT 'Professional level of an actor, describing experience and seniority, such as amateur, trained or professional.',
    `PLV_Checksum` bigint AS xx_hash3_64(CAST(`PLV_Yrkesnivå` AS VARCHAR))
)
PRIMARY KEY (`PLV_ID`)
COMMENT 'Professional level of an actor, describing experience and seniority, such as amateur, trained or professional.'
DISTRIBUTED BY HASH(`PLV_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "PLV_Checksum"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- UTL_Utnyttjande table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`UTL_Utnyttjande` (
    `UTL_ID` smallint NOT NULL,
    `Metadata_UTL` int NOT NULL,
    `UTL_Utnyttjande` smallint NOT NULL COMMENT 'Utilization expressed as a percentage (0-100) of the capacity of a stage that is in use.'
)
PRIMARY KEY (`UTL_ID`)
COMMENT 'Utilization expressed as a percentage (0-100) of the capacity of a stage that is in use.'
DISTRIBUTED BY HASH(`UTL_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "UTL_Utnyttjande"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- ONG_Pågående table
-----------------------------------------------------------------------------------------------------------------------
-- Note: that ONG_Pågående is unique is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `knots`.`ONG_Pågående` (
    `ONG_ID` smallint NOT NULL,
    `Metadata_ONG` int NOT NULL,
    `ONG_Pågående` varchar(12) NOT NULL COMMENT 'Yes or No flag indicating whether a relationship is still ongoing or has ended.'
)
PRIMARY KEY (`ONG_ID`)
COMMENT 'Yes or No flag indicating whether a relationship is still ongoing or has ended.'
DISTRIBUTED BY HASH(`ONG_ID`) BUCKETS 1;
-- Knot table ---------------------------------------------------------------------------------------------------------
-- RAT_Betyg table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`RAT_Betyg` (
    `RAT_ID` smallint NOT NULL,
    `Metadata_RAT` int NOT NULL,
    `RAT_Betyg` varchar(168) NOT NULL COMMENT 'Rating of how well an actor performs a part in a program, such as good, mediocre or bad.',
    `RAT_Checksum` bigint AS xx_hash3_64(CAST(`RAT_Betyg` AS VARCHAR))
)
PRIMARY KEY (`RAT_ID`)
COMMENT 'Rating of how well an actor performs a part in a program, such as good, mediocre or bad.'
DISTRIBUTED BY HASH(`RAT_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "RAT_Checksum"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- ETY_Händelsetyp table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`ETY_Händelsetyp` (
    `ETY_ID` smallint NOT NULL,
    `Metadata_ETY` int NOT NULL,
    `ETY_Händelsetyp` varchar(168) NOT NULL,
    `ETY_Checksum` bigint AS xx_hash3_64(CAST(`ETY_Händelsetyp` AS VARCHAR))
)
PRIMARY KEY (`ETY_ID`)
DISTRIBUTED BY HASH(`ETY_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "ETY_Checksum"
);
