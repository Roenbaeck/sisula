-- DATABASES ----------------------------------------------------------------------------------------------------------
--
-- StarRocks has no schemas: a name is catalog, database, table. Each capsule of the model is a database, made before
-- anything is made in it.
--
-- Table pruning, which leaves out the joins of a perspective that a query does not use, is off by default. Turn it on for
-- every session (or SET both in the session that queries). Both are needed: the first leaves out the joins of a
-- historized attribute and of a knot, the second those of a static attribute that has a knot.
--
--   SET GLOBAL enable_rbo_table_prune = true;
--   SET GLOBAL enable_cbo_table_prune = true;
--
CREATE DATABASE IF NOT EXISTS `dw`;
CREATE DATABASE IF NOT EXISTS `knots`;
CREATE DATABASE IF NOT EXISTS `anchors`;
CREATE DATABASE IF NOT EXISTS `nexuses`;
CREATE DATABASE IF NOT EXISTS `attributes`;
CREATE DATABASE IF NOT EXISTS `ties`;
-- POSITOR METADATA ---------------------------------------------------------------------------------------------------
--
-- Sets up a table containing the list of available positors. Since at least one positor must be available the table is
-- set up with a default positor with identity 0. It is a Primary Key table, so running the script again does not add
-- that positor twice. The latest, point-in-time and now perspectives show the views of the positors in this table.
--
-- Positor table ------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `dw`.`_Positor` (
    `Positor` smallint NOT NULL
)
PRIMARY KEY (`Positor`)
DISTRIBUTED BY HASH(`Positor`) BUCKETS 1;
INSERT INTO `dw`.`_Positor` (`Positor`) VALUES (0);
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
-- ANCHORS ------------------------------------------------------------------------------------------------------------
--
-- Anchors are used to store the identities of entities.
-- Anchors are immutable.
--
-- StarRocks has no sequences: the load gives an identity to every new entity. An anchor is hashed on its identity into
-- buckets, and its attributes, and the ties placed with it, are in its colocation group: the same identity is in the same
-- bucket, on the same backend, in all of them, so they are joined where they are.
--
-- Anchor table -------------------------------------------------------------------------------------------------------
-- PN_Person table (with 0 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `anchors`.`PN_Person` (
    `PN_ID` bigint NOT NULL,
    `Metadata_PN` int NOT NULL
)
PRIMARY KEY (`PN_ID`)
COMMENT 'A person. Persons who perform are also registered as actors.'
DISTRIBUTED BY HASH(`PN_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PN_Person"
);
-- Anchor table -------------------------------------------------------------------------------------------------------
-- ST_Scen table (with 4 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `anchors`.`ST_Scen` (
    `ST_ID` int NOT NULL,
    `Metadata_ST` int NOT NULL
)
PRIMARY KEY (`ST_ID`)
COMMENT 'A stage or venue where programs are played and events are held.'
DISTRIBUTED BY HASH(`ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen"
);
-- Anchor table -------------------------------------------------------------------------------------------------------
-- AC_Skådespelare table (with 3 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `anchors`.`AC_Skådespelare` (
    `AC_ID` smallint NOT NULL,
    `Metadata_AC` int NOT NULL
)
PRIMARY KEY (`AC_ID`)
COMMENT 'An actor, a person who performs parts in programs and is cast in events.'
DISTRIBUTED BY HASH(`AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare"
);
-- Anchor table -------------------------------------------------------------------------------------------------------
-- PR_Föreställning table (with 2 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `anchors`.`PR_Föreställning` (
    `PR_ID` bigint NOT NULL,
    `Metadata_PR` int NOT NULL
)
PRIMARY KEY (`PR_ID`)
DISTRIBUTED BY HASH(`PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Föreställning"
);
-- NEXUSES ------------------------------------------------------------------------------------------------------------
--
-- Nexuses are used to store identities for event-like entities.
-- Nexuses are immutable.
--
-- StarRocks has no sequences: the load gives an identity to every new event. A nexus is hashed on its identity, and its
-- attributes are in its colocation group, as an anchor's are. The references of its roles are declared, not enforced:
-- ic_<nexus> finds a role that refers to nothing.
--
-- Nexus table --------------------------------------------------------------------------------------------------------
-- EV_Händelse table (with 6 attributes and 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of ST_ID_hölls to ST_Scen is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PR_ID_spelades to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of ETY_ID_of to ETY_Händelsetyp is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `nexuses`.`EV_Händelse` (
    `EV_ID` bigint NOT NULL,
    `ST_ID_hölls` int NOT NULL COMMENT 'The stage at which the event was held.',
    `PR_ID_spelades` bigint NOT NULL COMMENT 'The program that was played at the event.',
    `ETY_ID_of` smallint NOT NULL,
    `Metadata_EV` int NOT NULL
)
PRIMARY KEY (`EV_ID`)
COMMENT 'An event, a single performance of a program held at a stage at a specific date and time.'
DISTRIBUTED BY HASH(`EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse"
);
-- ATTRIBUTES ---------------------------------------------------------------------------------------------------------
--
-- Attributes are mutable properties on anchors or nexuses.
-- Attributes have four flavors: static, historized, knotted static, and knotted historized.
--
-- In a concurrent-reliance-temporal model an attribute is two tables. The posit table holds what is said, under an
-- identity of the posit's own: the value (a reference to a knot, if the attribute is knotted) of an anchor or nexus, and
-- the changing time if the attribute is historized. The annex table holds who said it (the positor), when (the positing
-- time), and how reliable the positor thinks it is. The assertion is computed from the reliability: positive (+) above
-- the reliability of a retraction (the model's deleteReliability), a retraction (?) at it, and negative (-) below it, a
-- generated column, which StarRocks puts after the others and makes nullable. StarRocks has no sequences, so the identity
-- of a posit is given by the load, as every identity is.
--
-- Both are Primary Key tables: a row with a key that is there already replaces it. The posit table is hashed on the
-- identity of the anchor or nexus into its buckets, in the same colocation group, so that it is joined to it where it is;
-- since a Primary Key table is distributed by key columns, its key is that identity and then the posit's. The posit's
-- identity is unique alone, which is declared, and the annex refers to it. The annex is hashed on the posit's identity, in
-- no group. Keys and references are declared, not enforced: the integrity checks find what breaks them. A checksum is
-- computed from the value (a generated column, which StarRocks makes nullable).
--
-- Static attribute posit table ---------------------------------------------------------------------------------------
-- EV_DAT_Händelse_Datum_Posit table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_DAT_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_DAT_Händelse_Datum_Posit` (
    `EV_DAT_EV_ID` bigint NOT NULL,
    `EV_DAT_ID` int NOT NULL,
    `EV_DAT_Händelse_Datum` datetime NOT NULL COMMENT 'Date and time when the event took place.'
)
PRIMARY KEY (`EV_DAT_EV_ID`, `EV_DAT_ID`)
DISTRIBUTED BY HASH(`EV_DAT_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse",
    "unique_constraints" = "EV_DAT_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_DAT_Händelse_Datum_Annex table (of EV_DAT_Händelse_Datum_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_DAT_ID to EV_DAT_Händelse_Datum_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_DAT_Händelse_Datum_Annex` (
    `EV_DAT_ID` int NOT NULL,
    `EV_DAT_Positor` smallint NOT NULL,
    `EV_DAT_PositedAt` datetime NOT NULL,
    `EV_DAT_Reliability` decimal(5,2) NOT NULL,
    `Metadata_EV_DAT` int NOT NULL,
    `EV_DAT_Assertion` char(1) AS (
        CASE
            WHEN `EV_DAT_Reliability` > 0 THEN '+'
            WHEN `EV_DAT_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_DAT_ID`, `EV_DAT_Positor`, `EV_DAT_PositedAt`)
DISTRIBUTED BY HASH(`EV_DAT_ID`) BUCKETS 8;
-- Static attribute posit table ---------------------------------------------------------------------------------------
-- EV_AUD_Händelse_Publik_Posit table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_AUD_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_AUD_Händelse_Publik_Posit` (
    `EV_AUD_EV_ID` bigint NOT NULL,
    `EV_AUD_ID` int NOT NULL,
    `EV_AUD_Händelse_Publik` int NOT NULL COMMENT 'Number of people in the audience at the event.'
)
PRIMARY KEY (`EV_AUD_EV_ID`, `EV_AUD_ID`)
DISTRIBUTED BY HASH(`EV_AUD_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse",
    "unique_constraints" = "EV_AUD_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_AUD_Händelse_Publik_Annex table (of EV_AUD_Händelse_Publik_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_AUD_ID to EV_AUD_Händelse_Publik_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_AUD_Händelse_Publik_Annex` (
    `EV_AUD_ID` int NOT NULL,
    `EV_AUD_Positor` smallint NOT NULL,
    `EV_AUD_PositedAt` datetime NOT NULL,
    `EV_AUD_Reliability` decimal(5,2) NOT NULL,
    `Metadata_EV_AUD` int NOT NULL,
    `EV_AUD_Assertion` char(1) AS (
        CASE
            WHEN `EV_AUD_Reliability` > 0 THEN '+'
            WHEN `EV_AUD_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_AUD_ID`, `EV_AUD_Positor`, `EV_AUD_PositedAt`)
DISTRIBUTED BY HASH(`EV_AUD_ID`) BUCKETS 8;
-- Static attribute posit table ---------------------------------------------------------------------------------------
-- EV_REV_Händelse_Intäkt_Posit table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_REV_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_REV_Händelse_Intäkt_Posit` (
    `EV_REV_EV_ID` bigint NOT NULL,
    `EV_REV_ID` int NOT NULL,
    `EV_REV_Händelse_Intäkt` decimal(19,4) NOT NULL COMMENT 'Revenue from ticket sales for the event.'
)
PRIMARY KEY (`EV_REV_EV_ID`, `EV_REV_ID`)
DISTRIBUTED BY HASH(`EV_REV_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse",
    "unique_constraints" = "EV_REV_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_REV_Händelse_Intäkt_Annex table (of EV_REV_Händelse_Intäkt_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_REV_ID to EV_REV_Händelse_Intäkt_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_REV_Händelse_Intäkt_Annex` (
    `EV_REV_ID` int NOT NULL,
    `EV_REV_Positor` smallint NOT NULL,
    `EV_REV_PositedAt` datetime NOT NULL,
    `EV_REV_Reliability` decimal(5,2) NOT NULL,
    `Metadata_EV_REV` int NOT NULL,
    `EV_REV_Assertion` char(1) AS (
        CASE
            WHEN `EV_REV_Reliability` > 0 THEN '+'
            WHEN `EV_REV_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_REV_ID`, `EV_REV_Positor`, `EV_REV_PositedAt`)
DISTRIBUTED BY HASH(`EV_REV_ID`) BUCKETS 8;
-- Historized attribute posit table -----------------------------------------------------------------------------------
-- EV_STA_Händelse_Status_Posit table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_STA_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_STA_Händelse_Status_Posit` (
    `EV_STA_EV_ID` bigint NOT NULL,
    `EV_STA_ID` int NOT NULL,
    `EV_STA_ChangedAt` datetime NOT NULL,
    `EV_STA_Händelse_Status` varchar(80) NOT NULL COMMENT 'Status of the event, which may change until it has taken place.'
)
PRIMARY KEY (`EV_STA_EV_ID`, `EV_STA_ID`)
DISTRIBUTED BY HASH(`EV_STA_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse",
    "unique_constraints" = "EV_STA_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_STA_Händelse_Status_Annex table (of EV_STA_Händelse_Status_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_STA_ID to EV_STA_Händelse_Status_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_STA_Händelse_Status_Annex` (
    `EV_STA_ID` int NOT NULL,
    `EV_STA_Positor` smallint NOT NULL,
    `EV_STA_PositedAt` datetime NOT NULL,
    `EV_STA_Reliability` decimal(5,2) NOT NULL,
    `Metadata_EV_STA` int NOT NULL,
    `EV_STA_Assertion` char(1) AS (
        CASE
            WHEN `EV_STA_Reliability` > 0 THEN '+'
            WHEN `EV_STA_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_STA_ID`, `EV_STA_Positor`, `EV_STA_PositedAt`)
DISTRIBUTED BY HASH(`EV_STA_ID`) BUCKETS 8;
-- Knotted static attribute posit table -------------------------------------------------------------------------------
-- EV_UTL_Händelse_Utnyttjande_Posit table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_UTL_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` (
    `EV_UTL_EV_ID` bigint NOT NULL,
    `EV_UTL_ID` int NOT NULL,
    `EV_UTL_UTL_ID` smallint NOT NULL
)
PRIMARY KEY (`EV_UTL_EV_ID`, `EV_UTL_ID`)
DISTRIBUTED BY HASH(`EV_UTL_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse",
    "unique_constraints" = "EV_UTL_ID",
    "foreign_key_constraints" = "(EV_UTL_UTL_ID) REFERENCES knots.UTL_Utnyttjande(UTL_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_UTL_Händelse_Utnyttjande_Annex table (of EV_UTL_Händelse_Utnyttjande_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_UTL_ID to EV_UTL_Händelse_Utnyttjande_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex` (
    `EV_UTL_ID` int NOT NULL,
    `EV_UTL_Positor` smallint NOT NULL,
    `EV_UTL_PositedAt` datetime NOT NULL,
    `EV_UTL_Reliability` decimal(5,2) NOT NULL,
    `Metadata_EV_UTL` int NOT NULL,
    `EV_UTL_Assertion` char(1) AS (
        CASE
            WHEN `EV_UTL_Reliability` > 0 THEN '+'
            WHEN `EV_UTL_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_UTL_ID`, `EV_UTL_Positor`, `EV_UTL_PositedAt`)
DISTRIBUTED BY HASH(`EV_UTL_ID`) BUCKETS 8;
-- Knotted historized attribute posit table ---------------------------------------------------------------------------
-- EV_LVL_Händelse_Level_Posit table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_LVL_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of EV_LVL_PLV_ID to PLV_Yrkesnivå is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_LVL_Händelse_Level_Posit` (
    `EV_LVL_EV_ID` bigint NOT NULL,
    `EV_LVL_ID` int NOT NULL,
    `EV_LVL_ChangedAt` date NOT NULL,
    `EV_LVL_PLV_ID` smallint NOT NULL COMMENT 'Professional level required for the event, over time.'
)
PRIMARY KEY (`EV_LVL_EV_ID`, `EV_LVL_ID`)
DISTRIBUTED BY HASH(`EV_LVL_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse",
    "unique_constraints" = "EV_LVL_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_LVL_Händelse_Level_Annex table (of EV_LVL_Händelse_Level_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_LVL_ID to EV_LVL_Händelse_Level_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_LVL_Händelse_Level_Annex` (
    `EV_LVL_ID` int NOT NULL,
    `EV_LVL_Positor` smallint NOT NULL,
    `EV_LVL_PositedAt` datetime NOT NULL,
    `EV_LVL_Reliability` decimal(5,2) NOT NULL,
    `Metadata_EV_LVL` int NOT NULL,
    `EV_LVL_Assertion` char(1) AS (
        CASE
            WHEN `EV_LVL_Reliability` > 0 THEN '+'
            WHEN `EV_LVL_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_LVL_ID`, `EV_LVL_Positor`, `EV_LVL_PositedAt`)
DISTRIBUTED BY HASH(`EV_LVL_ID`) BUCKETS 8;
-- Historized attribute posit table -----------------------------------------------------------------------------------
-- ST_NAM_Scen_Namn_Posit table (on ST_Scen)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_NAM_Scen_Namn_Posit` (
    `ST_NAM_ST_ID` int NOT NULL,
    `ST_NAM_ID` int NOT NULL,
    `ST_NAM_ChangedAt` datetime NOT NULL,
    `ST_NAM_Scen_Namn` varchar(168) NOT NULL COMMENT 'Name of the stage. Historized, since a stage may be renamed over time.'
)
PRIMARY KEY (`ST_NAM_ST_ID`, `ST_NAM_ID`)
DISTRIBUTED BY HASH(`ST_NAM_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "unique_constraints" = "ST_NAM_ID",
    "foreign_key_constraints" = "(ST_NAM_ST_ID) REFERENCES anchors.ST_Scen(ST_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- ST_NAM_Scen_Namn_Annex table (of ST_NAM_Scen_Namn_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_NAM_Scen_Namn_Annex` (
    `ST_NAM_ID` int NOT NULL,
    `ST_NAM_Positor` smallint NOT NULL,
    `ST_NAM_PositedAt` datetime NOT NULL,
    `ST_NAM_Reliability` decimal(5,2) NOT NULL,
    `Metadata_ST_NAM` int NOT NULL,
    `ST_NAM_Assertion` char(1) AS (
        CASE
            WHEN `ST_NAM_Reliability` > 0 THEN '+'
            WHEN `ST_NAM_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_NAM_ID`, `ST_NAM_Positor`, `ST_NAM_PositedAt`)
DISTRIBUTED BY HASH(`ST_NAM_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_NAM_ID) REFERENCES attributes.ST_NAM_Scen_Namn_Posit(ST_NAM_ID)"
);
-- Static attribute posit table ---------------------------------------------------------------------------------------
-- ST_LOC_Scen_Plats_Posit table (on ST_Scen)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_LOC_Scen_Plats_Posit` (
    `ST_LOC_ST_ID` int NOT NULL,
    `ST_LOC_ID` int NOT NULL,
    `ST_LOC_Scen_Plats` varchar(1048576) NOT NULL COMMENT 'Geographic location of the stage as a geography point.',
    `ST_LOC_Checksum` bigint AS xx_hash3_64(CAST(`ST_LOC_Scen_Plats` AS VARCHAR))
)
PRIMARY KEY (`ST_LOC_ST_ID`, `ST_LOC_ID`)
DISTRIBUTED BY HASH(`ST_LOC_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "unique_constraints" = "ST_LOC_ID",
    "foreign_key_constraints" = "(ST_LOC_ST_ID) REFERENCES anchors.ST_Scen(ST_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- ST_LOC_Scen_Plats_Annex table (of ST_LOC_Scen_Plats_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_LOC_Scen_Plats_Annex` (
    `ST_LOC_ID` int NOT NULL,
    `ST_LOC_Positor` smallint NOT NULL,
    `ST_LOC_PositedAt` datetime NOT NULL,
    `ST_LOC_Reliability` decimal(5,2) NOT NULL,
    `Metadata_ST_LOC` int NOT NULL,
    `ST_LOC_Assertion` char(1) AS (
        CASE
            WHEN `ST_LOC_Reliability` > 0 THEN '+'
            WHEN `ST_LOC_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_LOC_ID`, `ST_LOC_Positor`, `ST_LOC_PositedAt`)
DISTRIBUTED BY HASH(`ST_LOC_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_LOC_ID) REFERENCES attributes.ST_LOC_Scen_Plats_Posit(ST_LOC_ID)"
);
-- Knotted historized attribute posit table ---------------------------------------------------------------------------
-- ST_AVG_Scen_Medel_Posit table (on ST_Scen)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_AVG_Scen_Medel_Posit` (
    `ST_AVG_ST_ID` int NOT NULL,
    `ST_AVG_ID` int NOT NULL,
    `ST_AVG_ChangedAt` datetime NOT NULL,
    `ST_AVG_UTL_ID` smallint NOT NULL COMMENT 'Average utilization of the stage capacity, recalculated over time.'
)
PRIMARY KEY (`ST_AVG_ST_ID`, `ST_AVG_ID`)
DISTRIBUTED BY HASH(`ST_AVG_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "unique_constraints" = "ST_AVG_ID",
    "foreign_key_constraints" = "(ST_AVG_ST_ID) REFERENCES anchors.ST_Scen(ST_ID);(ST_AVG_UTL_ID) REFERENCES knots.UTL_Utnyttjande(UTL_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- ST_AVG_Scen_Medel_Annex table (of ST_AVG_Scen_Medel_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_AVG_Scen_Medel_Annex` (
    `ST_AVG_ID` int NOT NULL,
    `ST_AVG_Positor` smallint NOT NULL,
    `ST_AVG_PositedAt` datetime NOT NULL,
    `ST_AVG_Reliability` decimal(5,2) NOT NULL,
    `Metadata_ST_AVG` int NOT NULL,
    `ST_AVG_Assertion` char(1) AS (
        CASE
            WHEN `ST_AVG_Reliability` > 0 THEN '+'
            WHEN `ST_AVG_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_AVG_ID`, `ST_AVG_Positor`, `ST_AVG_PositedAt`)
DISTRIBUTED BY HASH(`ST_AVG_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_AVG_ID) REFERENCES attributes.ST_AVG_Scen_Medel_Posit(ST_AVG_ID)"
);
-- Knotted static attribute posit table -------------------------------------------------------------------------------
-- ST_MIN_Scen_Minimum_Posit table (on ST_Scen)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_MIN_Scen_Minimum_Posit` (
    `ST_MIN_ST_ID` int NOT NULL,
    `ST_MIN_ID` int NOT NULL,
    `ST_MIN_UTL_ID` smallint NOT NULL COMMENT 'Minimum utilization of the stage capacity required for a performance to take place.'
)
PRIMARY KEY (`ST_MIN_ST_ID`, `ST_MIN_ID`)
DISTRIBUTED BY HASH(`ST_MIN_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "unique_constraints" = "ST_MIN_ID",
    "foreign_key_constraints" = "(ST_MIN_ST_ID) REFERENCES anchors.ST_Scen(ST_ID);(ST_MIN_UTL_ID) REFERENCES knots.UTL_Utnyttjande(UTL_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- ST_MIN_Scen_Minimum_Annex table (of ST_MIN_Scen_Minimum_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_MIN_Scen_Minimum_Annex` (
    `ST_MIN_ID` int NOT NULL,
    `ST_MIN_Positor` smallint NOT NULL,
    `ST_MIN_PositedAt` datetime NOT NULL,
    `ST_MIN_Reliability` decimal(5,2) NOT NULL,
    `Metadata_ST_MIN` int NOT NULL,
    `ST_MIN_Assertion` char(1) AS (
        CASE
            WHEN `ST_MIN_Reliability` > 0 THEN '+'
            WHEN `ST_MIN_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_MIN_ID`, `ST_MIN_Positor`, `ST_MIN_PositedAt`)
DISTRIBUTED BY HASH(`ST_MIN_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_MIN_ID) REFERENCES attributes.ST_MIN_Scen_Minimum_Posit(ST_MIN_ID)"
);
-- AC_NAM_Skådespelare_Namn is in the encryption group PII, which is not used: this database does not encrypt
-- in this temporalization, so the values are stored as they are
-- Historized attribute posit table -----------------------------------------------------------------------------------
-- AC_NAM_Skådespelare_Namn_Posit table (on AC_Skådespelare)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_NAM_AC_ID to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`AC_NAM_Skådespelare_Namn_Posit` (
    `AC_NAM_AC_ID` smallint NOT NULL,
    `AC_NAM_ID` int NOT NULL,
    `AC_NAM_ChangedAt` datetime NOT NULL,
    `AC_NAM_Skådespelare_Namn` varchar(168) NOT NULL COMMENT 'Name of the actor, such as a stage name. Historized, since it may change over time.'
)
PRIMARY KEY (`AC_NAM_AC_ID`, `AC_NAM_ID`)
DISTRIBUTED BY HASH(`AC_NAM_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_NAM_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- AC_NAM_Skådespelare_Namn_Annex table (of AC_NAM_Skådespelare_Namn_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_NAM_ID to AC_NAM_Skådespelare_Namn_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`AC_NAM_Skådespelare_Namn_Annex` (
    `AC_NAM_ID` int NOT NULL,
    `AC_NAM_Positor` smallint NOT NULL,
    `AC_NAM_PositedAt` datetime NOT NULL,
    `AC_NAM_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_NAM` int NOT NULL,
    `AC_NAM_Assertion` char(1) AS (
        CASE
            WHEN `AC_NAM_Reliability` > 0 THEN '+'
            WHEN `AC_NAM_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_NAM_ID`, `AC_NAM_Positor`, `AC_NAM_PositedAt`)
DISTRIBUTED BY HASH(`AC_NAM_ID`) BUCKETS 8;
-- Knotted static attribute posit table -------------------------------------------------------------------------------
-- AC_GEN_Skådespelare_Kön_Posit table (on AC_Skådespelare)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_GEN_AC_ID to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_GEN_GEN_ID to GEN_Kön is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`AC_GEN_Skådespelare_Kön_Posit` (
    `AC_GEN_AC_ID` smallint NOT NULL,
    `AC_GEN_ID` int NOT NULL,
    `AC_GEN_GEN_ID` smallint NOT NULL COMMENT 'Gender of the actor.'
)
PRIMARY KEY (`AC_GEN_AC_ID`, `AC_GEN_ID`)
DISTRIBUTED BY HASH(`AC_GEN_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_GEN_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- AC_GEN_Skådespelare_Kön_Annex table (of AC_GEN_Skådespelare_Kön_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_GEN_ID to AC_GEN_Skådespelare_Kön_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`AC_GEN_Skådespelare_Kön_Annex` (
    `AC_GEN_ID` int NOT NULL,
    `AC_GEN_Positor` smallint NOT NULL,
    `AC_GEN_PositedAt` datetime NOT NULL,
    `AC_GEN_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_GEN` int NOT NULL,
    `AC_GEN_Assertion` char(1) AS (
        CASE
            WHEN `AC_GEN_Reliability` > 0 THEN '+'
            WHEN `AC_GEN_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_GEN_ID`, `AC_GEN_Positor`, `AC_GEN_PositedAt`)
DISTRIBUTED BY HASH(`AC_GEN_ID`) BUCKETS 8;
-- Knotted historized attribute posit table ---------------------------------------------------------------------------
-- AC_PLV_Skådespelare_Yrkesnivå_Posit table (on AC_Skådespelare)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_PLV_AC_ID to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_PLV_PLV_ID to PLV_Yrkesnivå is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` (
    `AC_PLV_AC_ID` smallint NOT NULL,
    `AC_PLV_ID` int NOT NULL,
    `AC_PLV_ChangedAt` datetime NOT NULL,
    `AC_PLV_PLV_ID` smallint NOT NULL COMMENT 'Professional level of the actor, which may change as the actor gains experience.'
)
PRIMARY KEY (`AC_PLV_AC_ID`, `AC_PLV_ID`)
DISTRIBUTED BY HASH(`AC_PLV_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_PLV_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- AC_PLV_Skådespelare_Yrkesnivå_Annex table (of AC_PLV_Skådespelare_Yrkesnivå_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_PLV_ID to AC_PLV_Skådespelare_Yrkesnivå_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex` (
    `AC_PLV_ID` int NOT NULL,
    `AC_PLV_Positor` smallint NOT NULL,
    `AC_PLV_PositedAt` datetime NOT NULL,
    `AC_PLV_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_PLV` int NOT NULL,
    `AC_PLV_Assertion` char(1) AS (
        CASE
            WHEN `AC_PLV_Reliability` > 0 THEN '+'
            WHEN `AC_PLV_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_PLV_ID`, `AC_PLV_Positor`, `AC_PLV_PositedAt`)
DISTRIBUTED BY HASH(`AC_PLV_ID`) BUCKETS 8;
-- Static attribute posit table ---------------------------------------------------------------------------------------
-- PR_NAM_Föreställning_Namn_Posit table (on PR_Föreställning)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_NAM_PR_ID to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`PR_NAM_Föreställning_Namn_Posit` (
    `PR_NAM_PR_ID` bigint NOT NULL,
    `PR_NAM_ID` int NOT NULL,
    `PR_NAM_Föreställning_Namn` varchar(168) NOT NULL COMMENT 'Name or title of the program.'
)
PRIMARY KEY (`PR_NAM_PR_ID`, `PR_NAM_ID`)
DISTRIBUTED BY HASH(`PR_NAM_PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Föreställning",
    "unique_constraints" = "PR_NAM_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- PR_NAM_Föreställning_Namn_Annex table (of PR_NAM_Föreställning_Namn_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_NAM_ID to PR_NAM_Föreställning_Namn_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`PR_NAM_Föreställning_Namn_Annex` (
    `PR_NAM_ID` int NOT NULL,
    `PR_NAM_Positor` smallint NOT NULL,
    `PR_NAM_PositedAt` datetime NOT NULL,
    `PR_NAM_Reliability` decimal(5,2) NOT NULL,
    `Metadata_PR_NAM` int NOT NULL,
    `PR_NAM_Assertion` char(1) AS (
        CASE
            WHEN `PR_NAM_Reliability` > 0 THEN '+'
            WHEN `PR_NAM_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`PR_NAM_ID`, `PR_NAM_Positor`, `PR_NAM_PositedAt`)
DISTRIBUTED BY HASH(`PR_NAM_ID`) BUCKETS 8;
-- Historized attribute posit table -----------------------------------------------------------------------------------
-- PR_LEN_Föreställning_Längd_Posit table (on PR_Föreställning)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_LEN_PR_ID to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`PR_LEN_Föreställning_Längd_Posit` (
    `PR_LEN_PR_ID` bigint NOT NULL,
    `PR_LEN_ID` int NOT NULL,
    `PR_LEN_ChangedAt` date NOT NULL,
    `PR_LEN_Föreställning_Längd` varchar(21) NOT NULL COMMENT 'Running time of the program. Historized, since the program may be shortened or extended over time.'
)
PRIMARY KEY (`PR_LEN_PR_ID`, `PR_LEN_ID`)
DISTRIBUTED BY HASH(`PR_LEN_PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Föreställning",
    "unique_constraints" = "PR_LEN_ID"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- PR_LEN_Föreställning_Längd_Annex table (of PR_LEN_Föreställning_Längd_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_LEN_ID to PR_LEN_Föreställning_Längd_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`PR_LEN_Föreställning_Längd_Annex` (
    `PR_LEN_ID` int NOT NULL,
    `PR_LEN_Positor` smallint NOT NULL,
    `PR_LEN_PositedAt` datetime NOT NULL,
    `PR_LEN_Reliability` decimal(5,2) NOT NULL,
    `Metadata_PR_LEN` int NOT NULL,
    `PR_LEN_Assertion` char(1) AS (
        CASE
            WHEN `PR_LEN_Reliability` > 0 THEN '+'
            WHEN `PR_LEN_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`PR_LEN_ID`, `PR_LEN_Positor`, `PR_LEN_PositedAt`)
DISTRIBUTED BY HASH(`PR_LEN_ID`) BUCKETS 8;
-- ATTRIBUTE ASSEMBLED VIEWS ------------------------------------------------------------------------------------------
--
-- The assembled view of an attribute combines its posit and annex tables: every annex row, with its posit. It has the
-- name that the attribute table has in uni-temporal modeling.
--
CREATE OR REPLACE VIEW `attributes`.`EV_DAT_Händelse_Datum` AS
SELECT
    a.`Metadata_EV_DAT`,
    p.`EV_DAT_ID`,
    p.`EV_DAT_EV_ID`,
    p.`EV_DAT_Händelse_Datum`,
    a.`EV_DAT_PositedAt`,
    a.`EV_DAT_Positor`,
    a.`EV_DAT_Reliability`,
    a.`EV_DAT_Assertion`
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Posit` p
JOIN
    `attributes`.`EV_DAT_Händelse_Datum_Annex` a
ON
    a.`EV_DAT_ID` = p.`EV_DAT_ID`
;
CREATE OR REPLACE VIEW `attributes`.`EV_AUD_Händelse_Publik` AS
SELECT
    a.`Metadata_EV_AUD`,
    p.`EV_AUD_ID`,
    p.`EV_AUD_EV_ID`,
    p.`EV_AUD_Händelse_Publik`,
    a.`EV_AUD_PositedAt`,
    a.`EV_AUD_Positor`,
    a.`EV_AUD_Reliability`,
    a.`EV_AUD_Assertion`
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Posit` p
JOIN
    `attributes`.`EV_AUD_Händelse_Publik_Annex` a
ON
    a.`EV_AUD_ID` = p.`EV_AUD_ID`
;
CREATE OR REPLACE VIEW `attributes`.`EV_REV_Händelse_Intäkt` AS
SELECT
    a.`Metadata_EV_REV`,
    p.`EV_REV_ID`,
    p.`EV_REV_EV_ID`,
    p.`EV_REV_Händelse_Intäkt`,
    a.`EV_REV_PositedAt`,
    a.`EV_REV_Positor`,
    a.`EV_REV_Reliability`,
    a.`EV_REV_Assertion`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
JOIN
    `attributes`.`EV_REV_Händelse_Intäkt_Annex` a
ON
    a.`EV_REV_ID` = p.`EV_REV_ID`
;
CREATE OR REPLACE VIEW `attributes`.`EV_STA_Händelse_Status` AS
SELECT
    a.`Metadata_EV_STA`,
    p.`EV_STA_ID`,
    p.`EV_STA_EV_ID`,
    p.`EV_STA_Händelse_Status`,
    p.`EV_STA_ChangedAt`,
    a.`EV_STA_PositedAt`,
    a.`EV_STA_Positor`,
    a.`EV_STA_Reliability`,
    a.`EV_STA_Assertion`
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit` p
JOIN
    `attributes`.`EV_STA_Händelse_Status_Annex` a
ON
    a.`EV_STA_ID` = p.`EV_STA_ID`
;
CREATE OR REPLACE VIEW `attributes`.`EV_UTL_Händelse_Utnyttjande` AS
SELECT
    a.`Metadata_EV_UTL`,
    p.`EV_UTL_ID`,
    p.`EV_UTL_EV_ID`,
    p.`EV_UTL_UTL_ID`,
    a.`EV_UTL_PositedAt`,
    a.`EV_UTL_Positor`,
    a.`EV_UTL_Reliability`,
    a.`EV_UTL_Assertion`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex` a
ON
    a.`EV_UTL_ID` = p.`EV_UTL_ID`
;
CREATE OR REPLACE VIEW `attributes`.`EV_LVL_Händelse_Level` AS
SELECT
    a.`Metadata_EV_LVL`,
    p.`EV_LVL_ID`,
    p.`EV_LVL_EV_ID`,
    p.`EV_LVL_PLV_ID`,
    p.`EV_LVL_ChangedAt`,
    a.`EV_LVL_PositedAt`,
    a.`EV_LVL_Positor`,
    a.`EV_LVL_Reliability`,
    a.`EV_LVL_Assertion`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit` p
JOIN
    `attributes`.`EV_LVL_Händelse_Level_Annex` a
ON
    a.`EV_LVL_ID` = p.`EV_LVL_ID`
;
CREATE OR REPLACE VIEW `attributes`.`ST_NAM_Scen_Namn` AS
SELECT
    a.`Metadata_ST_NAM`,
    p.`ST_NAM_ID`,
    p.`ST_NAM_ST_ID`,
    p.`ST_NAM_Scen_Namn`,
    p.`ST_NAM_ChangedAt`,
    a.`ST_NAM_PositedAt`,
    a.`ST_NAM_Positor`,
    a.`ST_NAM_Reliability`,
    a.`ST_NAM_Assertion`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit` p
JOIN
    `attributes`.`ST_NAM_Scen_Namn_Annex` a
ON
    a.`ST_NAM_ID` = p.`ST_NAM_ID`
;
CREATE OR REPLACE VIEW `attributes`.`ST_LOC_Scen_Plats` AS
SELECT
    a.`Metadata_ST_LOC`,
    p.`ST_LOC_ID`,
    p.`ST_LOC_ST_ID`,
    p.`ST_LOC_Checksum`,
    p.`ST_LOC_Scen_Plats`,
    a.`ST_LOC_PositedAt`,
    a.`ST_LOC_Positor`,
    a.`ST_LOC_Reliability`,
    a.`ST_LOC_Assertion`
FROM
    `attributes`.`ST_LOC_Scen_Plats_Posit` p
JOIN
    `attributes`.`ST_LOC_Scen_Plats_Annex` a
ON
    a.`ST_LOC_ID` = p.`ST_LOC_ID`
;
CREATE OR REPLACE VIEW `attributes`.`ST_AVG_Scen_Medel` AS
SELECT
    a.`Metadata_ST_AVG`,
    p.`ST_AVG_ID`,
    p.`ST_AVG_ST_ID`,
    p.`ST_AVG_UTL_ID`,
    p.`ST_AVG_ChangedAt`,
    a.`ST_AVG_PositedAt`,
    a.`ST_AVG_Positor`,
    a.`ST_AVG_Reliability`,
    a.`ST_AVG_Assertion`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit` p
JOIN
    `attributes`.`ST_AVG_Scen_Medel_Annex` a
ON
    a.`ST_AVG_ID` = p.`ST_AVG_ID`
;
CREATE OR REPLACE VIEW `attributes`.`ST_MIN_Scen_Minimum` AS
SELECT
    a.`Metadata_ST_MIN`,
    p.`ST_MIN_ID`,
    p.`ST_MIN_ST_ID`,
    p.`ST_MIN_UTL_ID`,
    a.`ST_MIN_PositedAt`,
    a.`ST_MIN_Positor`,
    a.`ST_MIN_Reliability`,
    a.`ST_MIN_Assertion`
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Posit` p
JOIN
    `attributes`.`ST_MIN_Scen_Minimum_Annex` a
ON
    a.`ST_MIN_ID` = p.`ST_MIN_ID`
;
CREATE OR REPLACE VIEW `attributes`.`AC_NAM_Skådespelare_Namn` AS
SELECT
    a.`Metadata_AC_NAM`,
    p.`AC_NAM_ID`,
    p.`AC_NAM_AC_ID`,
    p.`AC_NAM_Skådespelare_Namn`,
    p.`AC_NAM_ChangedAt`,
    a.`AC_NAM_PositedAt`,
    a.`AC_NAM_Positor`,
    a.`AC_NAM_Reliability`,
    a.`AC_NAM_Assertion`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
JOIN
    `attributes`.`AC_NAM_Skådespelare_Namn_Annex` a
ON
    a.`AC_NAM_ID` = p.`AC_NAM_ID`
;
CREATE OR REPLACE VIEW `attributes`.`AC_GEN_Skådespelare_Kön` AS
SELECT
    a.`Metadata_AC_GEN`,
    p.`AC_GEN_ID`,
    p.`AC_GEN_AC_ID`,
    p.`AC_GEN_GEN_ID`,
    a.`AC_GEN_PositedAt`,
    a.`AC_GEN_Positor`,
    a.`AC_GEN_Reliability`,
    a.`AC_GEN_Assertion`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
JOIN
    `attributes`.`AC_GEN_Skådespelare_Kön_Annex` a
ON
    a.`AC_GEN_ID` = p.`AC_GEN_ID`
;
CREATE OR REPLACE VIEW `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` AS
SELECT
    a.`Metadata_AC_PLV`,
    p.`AC_PLV_ID`,
    p.`AC_PLV_AC_ID`,
    p.`AC_PLV_PLV_ID`,
    p.`AC_PLV_ChangedAt`,
    a.`AC_PLV_PositedAt`,
    a.`AC_PLV_Positor`,
    a.`AC_PLV_Reliability`,
    a.`AC_PLV_Assertion`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
JOIN
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex` a
ON
    a.`AC_PLV_ID` = p.`AC_PLV_ID`
;
CREATE OR REPLACE VIEW `attributes`.`PR_NAM_Föreställning_Namn` AS
SELECT
    a.`Metadata_PR_NAM`,
    p.`PR_NAM_ID`,
    p.`PR_NAM_PR_ID`,
    p.`PR_NAM_Föreställning_Namn`,
    a.`PR_NAM_PositedAt`,
    a.`PR_NAM_Positor`,
    a.`PR_NAM_Reliability`,
    a.`PR_NAM_Assertion`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
JOIN
    `attributes`.`PR_NAM_Föreställning_Namn_Annex` a
ON
    a.`PR_NAM_ID` = p.`PR_NAM_ID`
;
CREATE OR REPLACE VIEW `attributes`.`PR_LEN_Föreställning_Längd` AS
SELECT
    a.`Metadata_PR_LEN`,
    p.`PR_LEN_ID`,
    p.`PR_LEN_PR_ID`,
    p.`PR_LEN_Föreställning_Längd`,
    p.`PR_LEN_ChangedAt`,
    a.`PR_LEN_PositedAt`,
    a.`PR_LEN_Positor`,
    a.`PR_LEN_Reliability`,
    a.`PR_LEN_Assertion`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
JOIN
    `attributes`.`PR_LEN_Föreställning_Längd_Annex` a
ON
    a.`PR_LEN_ID` = p.`PR_LEN_ID`
;
-- ATTRIBUTE REWINDERS AND FORWARDERS ---------------------------------------------------------------------------------
--
-- A rewinder rewinds an attribute to a changing and a positing time: r<posit table> has the posits up to
-- @changingTimepoint, r<annex table> the annex rows up to @positingTimepoint, and r<attribute> each posit up to
-- @changingTimepoint with the latest of its annex rows up to @positingTimepoint, of each positor, or of @positor alone
-- when it is set. A forwarder (f) has the posits after @changingTimepoint instead. They are views that read the times
-- from the session that queries them, since StarRocks has no function that returns a table:
--
--   SET @positor = NULL, @changingTimepoint = '2024-06-01', @positingTimepoint = '2024-07-01';
--   SELECT * FROM rAC_NAM_Actor_Name;
--
-- A static attribute has no changing time, so its r<attribute> does not read @changingTimepoint, and it has no forwarder.
-- The latest annex row of a posit is found with a GROUP BY of the posit and the positor, and max_by() of the positing time.
--
CREATE OR REPLACE VIEW `attributes`.`rEV_DAT_Händelse_Datum_Annex` AS
SELECT
    `Metadata_EV_DAT`,
    `EV_DAT_ID`,
    `EV_DAT_PositedAt`,
    `EV_DAT_Positor`,
    `EV_DAT_Reliability`,
    `EV_DAT_Assertion`
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Annex`
WHERE
    `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_DAT_Händelse_Datum` AS
SELECT
    a.`Metadata_EV_DAT`,
    p.`EV_DAT_ID`,
    a.`EV_DAT_PositedAt`,
    a.`EV_DAT_Positor`,
    a.`EV_DAT_Reliability`,
    a.`EV_DAT_Assertion`,
    p.`EV_DAT_EV_ID`,
    p.`EV_DAT_Händelse_Datum`
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_DAT_ID`,
        `EV_DAT_Positor`,
        max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
        max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
        max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
    FROM
        `attributes`.`EV_DAT_Händelse_Datum_Annex`
    WHERE
        `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_DAT_Positor` = COALESCE(CAST(@positor AS smallint), `EV_DAT_Positor`)
    GROUP BY
        `EV_DAT_ID`,
        `EV_DAT_Positor`
) a
ON
    a.`EV_DAT_ID` = p.`EV_DAT_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_AUD_Händelse_Publik_Annex` AS
SELECT
    `Metadata_EV_AUD`,
    `EV_AUD_ID`,
    `EV_AUD_PositedAt`,
    `EV_AUD_Positor`,
    `EV_AUD_Reliability`,
    `EV_AUD_Assertion`
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Annex`
WHERE
    `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_AUD_Händelse_Publik` AS
SELECT
    a.`Metadata_EV_AUD`,
    p.`EV_AUD_ID`,
    a.`EV_AUD_PositedAt`,
    a.`EV_AUD_Positor`,
    a.`EV_AUD_Reliability`,
    a.`EV_AUD_Assertion`,
    p.`EV_AUD_EV_ID`,
    p.`EV_AUD_Händelse_Publik`
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_AUD_ID`,
        `EV_AUD_Positor`,
        max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
        max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
        max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
    FROM
        `attributes`.`EV_AUD_Händelse_Publik_Annex`
    WHERE
        `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_AUD_Positor` = COALESCE(CAST(@positor AS smallint), `EV_AUD_Positor`)
    GROUP BY
        `EV_AUD_ID`,
        `EV_AUD_Positor`
) a
ON
    a.`EV_AUD_ID` = p.`EV_AUD_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_REV_Händelse_Intäkt_Annex` AS
SELECT
    `Metadata_EV_REV`,
    `EV_REV_ID`,
    `EV_REV_PositedAt`,
    `EV_REV_Positor`,
    `EV_REV_Reliability`,
    `EV_REV_Assertion`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
WHERE
    `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_REV_Händelse_Intäkt` AS
SELECT
    a.`Metadata_EV_REV`,
    p.`EV_REV_ID`,
    a.`EV_REV_PositedAt`,
    a.`EV_REV_Positor`,
    a.`EV_REV_Reliability`,
    a.`EV_REV_Assertion`,
    p.`EV_REV_EV_ID`,
    p.`EV_REV_Händelse_Intäkt`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_REV_ID`,
        `EV_REV_Positor`,
        max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
        max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
        max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
    FROM
        `attributes`.`EV_REV_Händelse_Intäkt_Annex`
    WHERE
        `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_REV_Positor` = COALESCE(CAST(@positor AS smallint), `EV_REV_Positor`)
    GROUP BY
        `EV_REV_ID`,
        `EV_REV_Positor`
) a
ON
    a.`EV_REV_ID` = p.`EV_REV_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Händelse_Status_Posit` AS
SELECT
    `EV_STA_ID`,
    `EV_STA_EV_ID`,
    `EV_STA_Händelse_Status`,
    `EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit`
WHERE
    `EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_STA_Händelse_Status_Posit` AS
SELECT
    `EV_STA_ID`,
    `EV_STA_EV_ID`,
    `EV_STA_Händelse_Status`,
    `EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit`
WHERE
    `EV_STA_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Händelse_Status_Annex` AS
SELECT
    `Metadata_EV_STA`,
    `EV_STA_ID`,
    `EV_STA_PositedAt`,
    `EV_STA_Positor`,
    `EV_STA_Reliability`,
    `EV_STA_Assertion`
FROM
    `attributes`.`EV_STA_Händelse_Status_Annex`
WHERE
    `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Händelse_Status` AS
SELECT
    a.`Metadata_EV_STA`,
    p.`EV_STA_ID`,
    a.`EV_STA_PositedAt`,
    a.`EV_STA_Positor`,
    a.`EV_STA_Reliability`,
    a.`EV_STA_Assertion`,
    p.`EV_STA_EV_ID`,
    p.`EV_STA_Händelse_Status`,
    p.`EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_STA_ID`,
        `EV_STA_Positor`,
        max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
        max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
        max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
    FROM
        `attributes`.`EV_STA_Händelse_Status_Annex`
    WHERE
        `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_STA_Positor` = COALESCE(CAST(@positor AS smallint), `EV_STA_Positor`)
    GROUP BY
        `EV_STA_ID`,
        `EV_STA_Positor`
) a
ON
    a.`EV_STA_ID` = p.`EV_STA_ID`
WHERE
    p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_STA_Händelse_Status` AS
SELECT
    a.`Metadata_EV_STA`,
    p.`EV_STA_ID`,
    a.`EV_STA_PositedAt`,
    a.`EV_STA_Positor`,
    a.`EV_STA_Reliability`,
    a.`EV_STA_Assertion`,
    p.`EV_STA_EV_ID`,
    p.`EV_STA_Händelse_Status`,
    p.`EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_STA_ID`,
        `EV_STA_Positor`,
        max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
        max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
        max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
    FROM
        `attributes`.`EV_STA_Händelse_Status_Annex`
    WHERE
        `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_STA_Positor` = COALESCE(CAST(@positor AS smallint), `EV_STA_Positor`)
    GROUP BY
        `EV_STA_ID`,
        `EV_STA_Positor`
) a
ON
    a.`EV_STA_ID` = p.`EV_STA_ID`
WHERE
    p.`EV_STA_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_UTL_Händelse_Utnyttjande_Annex` AS
SELECT
    `Metadata_EV_UTL`,
    `EV_UTL_ID`,
    `EV_UTL_PositedAt`,
    `EV_UTL_Positor`,
    `EV_UTL_Reliability`,
    `EV_UTL_Assertion`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
WHERE
    `EV_UTL_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_UTL_Händelse_Utnyttjande` AS
SELECT
    a.`Metadata_EV_UTL`,
    p.`EV_UTL_ID`,
    a.`EV_UTL_PositedAt`,
    a.`EV_UTL_Positor`,
    a.`EV_UTL_Reliability`,
    a.`EV_UTL_Assertion`,
    p.`EV_UTL_EV_ID`,
    p.`EV_UTL_UTL_ID`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_UTL_ID`,
        `EV_UTL_Positor`,
        max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
        max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
        max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
    FROM
        `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
    WHERE
        `EV_UTL_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_UTL_Positor` = COALESCE(CAST(@positor AS smallint), `EV_UTL_Positor`)
    GROUP BY
        `EV_UTL_ID`,
        `EV_UTL_Positor`
) a
ON
    a.`EV_UTL_ID` = p.`EV_UTL_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Händelse_Level_Posit` AS
SELECT
    `EV_LVL_ID`,
    `EV_LVL_EV_ID`,
    `EV_LVL_PLV_ID`,
    `EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit`
WHERE
    `EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_LVL_Händelse_Level_Posit` AS
SELECT
    `EV_LVL_ID`,
    `EV_LVL_EV_ID`,
    `EV_LVL_PLV_ID`,
    `EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit`
WHERE
    `EV_LVL_ChangedAt` > CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Händelse_Level_Annex` AS
SELECT
    `Metadata_EV_LVL`,
    `EV_LVL_ID`,
    `EV_LVL_PositedAt`,
    `EV_LVL_Positor`,
    `EV_LVL_Reliability`,
    `EV_LVL_Assertion`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Annex`
WHERE
    `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Händelse_Level` AS
SELECT
    a.`Metadata_EV_LVL`,
    p.`EV_LVL_ID`,
    a.`EV_LVL_PositedAt`,
    a.`EV_LVL_Positor`,
    a.`EV_LVL_Reliability`,
    a.`EV_LVL_Assertion`,
    p.`EV_LVL_EV_ID`,
    p.`EV_LVL_PLV_ID`,
    p.`EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_LVL_ID`,
        `EV_LVL_Positor`,
        max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
        max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
        max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
    FROM
        `attributes`.`EV_LVL_Händelse_Level_Annex`
    WHERE
        `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_LVL_Positor` = COALESCE(CAST(@positor AS smallint), `EV_LVL_Positor`)
    GROUP BY
        `EV_LVL_ID`,
        `EV_LVL_Positor`
) a
ON
    a.`EV_LVL_ID` = p.`EV_LVL_ID`
WHERE
    p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fEV_LVL_Händelse_Level` AS
SELECT
    a.`Metadata_EV_LVL`,
    p.`EV_LVL_ID`,
    a.`EV_LVL_PositedAt`,
    a.`EV_LVL_Positor`,
    a.`EV_LVL_Reliability`,
    a.`EV_LVL_Assertion`,
    p.`EV_LVL_EV_ID`,
    p.`EV_LVL_PLV_ID`,
    p.`EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_LVL_ID`,
        `EV_LVL_Positor`,
        max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
        max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
        max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
    FROM
        `attributes`.`EV_LVL_Händelse_Level_Annex`
    WHERE
        `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_LVL_Positor` = COALESCE(CAST(@positor AS smallint), `EV_LVL_Positor`)
    GROUP BY
        `EV_LVL_ID`,
        `EV_LVL_Positor`
) a
ON
    a.`EV_LVL_ID` = p.`EV_LVL_ID`
WHERE
    p.`EV_LVL_ChangedAt` > CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Scen_Namn_Posit` AS
SELECT
    `ST_NAM_ID`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Scen_Namn`,
    `ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit`
WHERE
    `ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_NAM_Scen_Namn_Posit` AS
SELECT
    `ST_NAM_ID`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Scen_Namn`,
    `ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit`
WHERE
    `ST_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Scen_Namn_Annex` AS
SELECT
    `Metadata_ST_NAM`,
    `ST_NAM_ID`,
    `ST_NAM_PositedAt`,
    `ST_NAM_Positor`,
    `ST_NAM_Reliability`,
    `ST_NAM_Assertion`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Annex`
WHERE
    `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Scen_Namn` AS
SELECT
    a.`Metadata_ST_NAM`,
    p.`ST_NAM_ID`,
    a.`ST_NAM_PositedAt`,
    a.`ST_NAM_Positor`,
    a.`ST_NAM_Reliability`,
    a.`ST_NAM_Assertion`,
    p.`ST_NAM_ST_ID`,
    p.`ST_NAM_Scen_Namn`,
    p.`ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_NAM_ID`,
        `ST_NAM_Positor`,
        max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
        max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
        max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
    FROM
        `attributes`.`ST_NAM_Scen_Namn_Annex`
    WHERE
        `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `ST_NAM_Positor`)
    GROUP BY
        `ST_NAM_ID`,
        `ST_NAM_Positor`
) a
ON
    a.`ST_NAM_ID` = p.`ST_NAM_ID`
WHERE
    p.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_NAM_Scen_Namn` AS
SELECT
    a.`Metadata_ST_NAM`,
    p.`ST_NAM_ID`,
    a.`ST_NAM_PositedAt`,
    a.`ST_NAM_Positor`,
    a.`ST_NAM_Reliability`,
    a.`ST_NAM_Assertion`,
    p.`ST_NAM_ST_ID`,
    p.`ST_NAM_Scen_Namn`,
    p.`ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_NAM_ID`,
        `ST_NAM_Positor`,
        max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
        max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
        max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
    FROM
        `attributes`.`ST_NAM_Scen_Namn_Annex`
    WHERE
        `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `ST_NAM_Positor`)
    GROUP BY
        `ST_NAM_ID`,
        `ST_NAM_Positor`
) a
ON
    a.`ST_NAM_ID` = p.`ST_NAM_ID`
WHERE
    p.`ST_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_LOC_Scen_Plats_Annex` AS
SELECT
    `Metadata_ST_LOC`,
    `ST_LOC_ID`,
    `ST_LOC_PositedAt`,
    `ST_LOC_Positor`,
    `ST_LOC_Reliability`,
    `ST_LOC_Assertion`
FROM
    `attributes`.`ST_LOC_Scen_Plats_Annex`
WHERE
    `ST_LOC_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_LOC_Scen_Plats` AS
SELECT
    a.`Metadata_ST_LOC`,
    p.`ST_LOC_ID`,
    a.`ST_LOC_PositedAt`,
    a.`ST_LOC_Positor`,
    a.`ST_LOC_Reliability`,
    a.`ST_LOC_Assertion`,
    p.`ST_LOC_ST_ID`,
    p.`ST_LOC_Checksum`,
    p.`ST_LOC_Scen_Plats`
FROM
    `attributes`.`ST_LOC_Scen_Plats_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_LOC_ID`,
        `ST_LOC_Positor`,
        max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
        max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
        max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
    FROM
        `attributes`.`ST_LOC_Scen_Plats_Annex`
    WHERE
        `ST_LOC_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_LOC_Positor` = COALESCE(CAST(@positor AS smallint), `ST_LOC_Positor`)
    GROUP BY
        `ST_LOC_ID`,
        `ST_LOC_Positor`
) a
ON
    a.`ST_LOC_ID` = p.`ST_LOC_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Scen_Medel_Posit` AS
SELECT
    `ST_AVG_ID`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit`
WHERE
    `ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_AVG_Scen_Medel_Posit` AS
SELECT
    `ST_AVG_ID`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit`
WHERE
    `ST_AVG_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Scen_Medel_Annex` AS
SELECT
    `Metadata_ST_AVG`,
    `ST_AVG_ID`,
    `ST_AVG_PositedAt`,
    `ST_AVG_Positor`,
    `ST_AVG_Reliability`,
    `ST_AVG_Assertion`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Annex`
WHERE
    `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Scen_Medel` AS
SELECT
    a.`Metadata_ST_AVG`,
    p.`ST_AVG_ID`,
    a.`ST_AVG_PositedAt`,
    a.`ST_AVG_Positor`,
    a.`ST_AVG_Reliability`,
    a.`ST_AVG_Assertion`,
    p.`ST_AVG_ST_ID`,
    p.`ST_AVG_UTL_ID`,
    p.`ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_AVG_ID`,
        `ST_AVG_Positor`,
        max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
        max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
        max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
    FROM
        `attributes`.`ST_AVG_Scen_Medel_Annex`
    WHERE
        `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_AVG_Positor` = COALESCE(CAST(@positor AS smallint), `ST_AVG_Positor`)
    GROUP BY
        `ST_AVG_ID`,
        `ST_AVG_Positor`
) a
ON
    a.`ST_AVG_ID` = p.`ST_AVG_ID`
WHERE
    p.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fST_AVG_Scen_Medel` AS
SELECT
    a.`Metadata_ST_AVG`,
    p.`ST_AVG_ID`,
    a.`ST_AVG_PositedAt`,
    a.`ST_AVG_Positor`,
    a.`ST_AVG_Reliability`,
    a.`ST_AVG_Assertion`,
    p.`ST_AVG_ST_ID`,
    p.`ST_AVG_UTL_ID`,
    p.`ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_AVG_ID`,
        `ST_AVG_Positor`,
        max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
        max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
        max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
    FROM
        `attributes`.`ST_AVG_Scen_Medel_Annex`
    WHERE
        `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_AVG_Positor` = COALESCE(CAST(@positor AS smallint), `ST_AVG_Positor`)
    GROUP BY
        `ST_AVG_ID`,
        `ST_AVG_Positor`
) a
ON
    a.`ST_AVG_ID` = p.`ST_AVG_ID`
WHERE
    p.`ST_AVG_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_MIN_Scen_Minimum_Annex` AS
SELECT
    `Metadata_ST_MIN`,
    `ST_MIN_ID`,
    `ST_MIN_PositedAt`,
    `ST_MIN_Positor`,
    `ST_MIN_Reliability`,
    `ST_MIN_Assertion`
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Annex`
WHERE
    `ST_MIN_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_MIN_Scen_Minimum` AS
SELECT
    a.`Metadata_ST_MIN`,
    p.`ST_MIN_ID`,
    a.`ST_MIN_PositedAt`,
    a.`ST_MIN_Positor`,
    a.`ST_MIN_Reliability`,
    a.`ST_MIN_Assertion`,
    p.`ST_MIN_ST_ID`,
    p.`ST_MIN_UTL_ID`
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_MIN_ID`,
        `ST_MIN_Positor`,
        max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
        max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
        max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
    FROM
        `attributes`.`ST_MIN_Scen_Minimum_Annex`
    WHERE
        `ST_MIN_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_MIN_Positor` = COALESCE(CAST(@positor AS smallint), `ST_MIN_Positor`)
    GROUP BY
        `ST_MIN_ID`,
        `ST_MIN_Positor`
) a
ON
    a.`ST_MIN_ID` = p.`ST_MIN_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Skådespelare_Namn_Posit` AS
SELECT
    `AC_NAM_ID`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Skådespelare_Namn`,
    `AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit`
WHERE
    `AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_NAM_Skådespelare_Namn_Posit` AS
SELECT
    `AC_NAM_ID`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Skådespelare_Namn`,
    `AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit`
WHERE
    `AC_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Skådespelare_Namn_Annex` AS
SELECT
    `Metadata_AC_NAM`,
    `AC_NAM_ID`,
    `AC_NAM_PositedAt`,
    `AC_NAM_Positor`,
    `AC_NAM_Reliability`,
    `AC_NAM_Assertion`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
WHERE
    `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Skådespelare_Namn` AS
SELECT
    a.`Metadata_AC_NAM`,
    p.`AC_NAM_ID`,
    a.`AC_NAM_PositedAt`,
    a.`AC_NAM_Positor`,
    a.`AC_NAM_Reliability`,
    a.`AC_NAM_Assertion`,
    p.`AC_NAM_AC_ID`,
    p.`AC_NAM_Skådespelare_Namn`,
    p.`AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_NAM_ID`,
        `AC_NAM_Positor`,
        max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
        max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
        max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
    WHERE
        `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `AC_NAM_Positor`)
    GROUP BY
        `AC_NAM_ID`,
        `AC_NAM_Positor`
) a
ON
    a.`AC_NAM_ID` = p.`AC_NAM_ID`
WHERE
    p.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_NAM_Skådespelare_Namn` AS
SELECT
    a.`Metadata_AC_NAM`,
    p.`AC_NAM_ID`,
    a.`AC_NAM_PositedAt`,
    a.`AC_NAM_Positor`,
    a.`AC_NAM_Reliability`,
    a.`AC_NAM_Assertion`,
    p.`AC_NAM_AC_ID`,
    p.`AC_NAM_Skådespelare_Namn`,
    p.`AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_NAM_ID`,
        `AC_NAM_Positor`,
        max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
        max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
        max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
    WHERE
        `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `AC_NAM_Positor`)
    GROUP BY
        `AC_NAM_ID`,
        `AC_NAM_Positor`
) a
ON
    a.`AC_NAM_ID` = p.`AC_NAM_ID`
WHERE
    p.`AC_NAM_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_GEN_Skådespelare_Kön_Annex` AS
SELECT
    `Metadata_AC_GEN`,
    `AC_GEN_ID`,
    `AC_GEN_PositedAt`,
    `AC_GEN_Positor`,
    `AC_GEN_Reliability`,
    `AC_GEN_Assertion`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
WHERE
    `AC_GEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_GEN_Skådespelare_Kön` AS
SELECT
    a.`Metadata_AC_GEN`,
    p.`AC_GEN_ID`,
    a.`AC_GEN_PositedAt`,
    a.`AC_GEN_Positor`,
    a.`AC_GEN_Reliability`,
    a.`AC_GEN_Assertion`,
    p.`AC_GEN_AC_ID`,
    p.`AC_GEN_GEN_ID`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_GEN_ID`,
        `AC_GEN_Positor`,
        max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
        max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
        max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
    FROM
        `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
    WHERE
        `AC_GEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_GEN_Positor` = COALESCE(CAST(@positor AS smallint), `AC_GEN_Positor`)
    GROUP BY
        `AC_GEN_ID`,
        `AC_GEN_Positor`
) a
ON
    a.`AC_GEN_ID` = p.`AC_GEN_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Skådespelare_Yrkesnivå_Posit` AS
SELECT
    `AC_PLV_ID`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit`
WHERE
    `AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_PLV_Skådespelare_Yrkesnivå_Posit` AS
SELECT
    `AC_PLV_ID`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit`
WHERE
    `AC_PLV_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Skådespelare_Yrkesnivå_Annex` AS
SELECT
    `Metadata_AC_PLV`,
    `AC_PLV_ID`,
    `AC_PLV_PositedAt`,
    `AC_PLV_Positor`,
    `AC_PLV_Reliability`,
    `AC_PLV_Assertion`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
WHERE
    `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Skådespelare_Yrkesnivå` AS
SELECT
    a.`Metadata_AC_PLV`,
    p.`AC_PLV_ID`,
    a.`AC_PLV_PositedAt`,
    a.`AC_PLV_Positor`,
    a.`AC_PLV_Reliability`,
    a.`AC_PLV_Assertion`,
    p.`AC_PLV_AC_ID`,
    p.`AC_PLV_PLV_ID`,
    p.`AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_PLV_ID`,
        `AC_PLV_Positor`,
        max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
        max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
        max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
    WHERE
        `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_PLV_Positor` = COALESCE(CAST(@positor AS smallint), `AC_PLV_Positor`)
    GROUP BY
        `AC_PLV_ID`,
        `AC_PLV_Positor`
) a
ON
    a.`AC_PLV_ID` = p.`AC_PLV_ID`
WHERE
    p.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`fAC_PLV_Skådespelare_Yrkesnivå` AS
SELECT
    a.`Metadata_AC_PLV`,
    p.`AC_PLV_ID`,
    a.`AC_PLV_PositedAt`,
    a.`AC_PLV_Positor`,
    a.`AC_PLV_Reliability`,
    a.`AC_PLV_Assertion`,
    p.`AC_PLV_AC_ID`,
    p.`AC_PLV_PLV_ID`,
    p.`AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_PLV_ID`,
        `AC_PLV_Positor`,
        max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
        max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
        max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
    WHERE
        `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_PLV_Positor` = COALESCE(CAST(@positor AS smallint), `AC_PLV_Positor`)
    GROUP BY
        `AC_PLV_ID`,
        `AC_PLV_Positor`
) a
ON
    a.`AC_PLV_ID` = p.`AC_PLV_ID`
WHERE
    p.`AC_PLV_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_NAM_Föreställning_Namn_Annex` AS
SELECT
    `Metadata_PR_NAM`,
    `PR_NAM_ID`,
    `PR_NAM_PositedAt`,
    `PR_NAM_Positor`,
    `PR_NAM_Reliability`,
    `PR_NAM_Assertion`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
WHERE
    `PR_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_NAM_Föreställning_Namn` AS
SELECT
    a.`Metadata_PR_NAM`,
    p.`PR_NAM_ID`,
    a.`PR_NAM_PositedAt`,
    a.`PR_NAM_Positor`,
    a.`PR_NAM_Reliability`,
    a.`PR_NAM_Assertion`,
    p.`PR_NAM_PR_ID`,
    p.`PR_NAM_Föreställning_Namn`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_NAM_ID`,
        `PR_NAM_Positor`,
        max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
        max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
        max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
    FROM
        `attributes`.`PR_NAM_Föreställning_Namn_Annex`
    WHERE
        `PR_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_NAM_Positor` = COALESCE(CAST(@positor AS smallint), `PR_NAM_Positor`)
    GROUP BY
        `PR_NAM_ID`,
        `PR_NAM_Positor`
) a
ON
    a.`PR_NAM_ID` = p.`PR_NAM_ID`
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Föreställning_Längd_Posit` AS
SELECT
    `PR_LEN_ID`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Föreställning_Längd`,
    `PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit`
WHERE
    `PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fPR_LEN_Föreställning_Längd_Posit` AS
SELECT
    `PR_LEN_ID`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Föreställning_Längd`,
    `PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit`
WHERE
    `PR_LEN_ChangedAt` > CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Föreställning_Längd_Annex` AS
SELECT
    `Metadata_PR_LEN`,
    `PR_LEN_ID`,
    `PR_LEN_PositedAt`,
    `PR_LEN_Positor`,
    `PR_LEN_Reliability`,
    `PR_LEN_Assertion`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
WHERE
    `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Föreställning_Längd` AS
SELECT
    a.`Metadata_PR_LEN`,
    p.`PR_LEN_ID`,
    a.`PR_LEN_PositedAt`,
    a.`PR_LEN_Positor`,
    a.`PR_LEN_Reliability`,
    a.`PR_LEN_Assertion`,
    p.`PR_LEN_PR_ID`,
    p.`PR_LEN_Föreställning_Längd`,
    p.`PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_LEN_ID`,
        `PR_LEN_Positor`,
        max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
        max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
        max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd_Annex`
    WHERE
        `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_LEN_Positor` = COALESCE(CAST(@positor AS smallint), `PR_LEN_Positor`)
    GROUP BY
        `PR_LEN_ID`,
        `PR_LEN_Positor`
) a
ON
    a.`PR_LEN_ID` = p.`PR_LEN_ID`
WHERE
    p.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`fPR_LEN_Föreställning_Längd` AS
SELECT
    a.`Metadata_PR_LEN`,
    p.`PR_LEN_ID`,
    a.`PR_LEN_PositedAt`,
    a.`PR_LEN_Positor`,
    a.`PR_LEN_Reliability`,
    a.`PR_LEN_Assertion`,
    p.`PR_LEN_PR_ID`,
    p.`PR_LEN_Föreställning_Längd`,
    p.`PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_LEN_ID`,
        `PR_LEN_Positor`,
        max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
        max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
        max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd_Annex`
    WHERE
        `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_LEN_Positor` = COALESCE(CAST(@positor AS smallint), `PR_LEN_Positor`)
    GROUP BY
        `PR_LEN_ID`,
        `PR_LEN_Positor`
) a
ON
    a.`PR_LEN_ID` = p.`PR_LEN_ID`
WHERE
    p.`PR_LEN_ChangedAt` > CAST(@changingTimepoint AS date)
;
-- TIES ---------------------------------------------------------------------------------------------------------------
--
-- Ties are used to represent relationships between entities.
-- They come in four flavors: static, historized, knotted static, and knotted historized.
-- Ties have cardinality, constraining how members may participate in the relationship.
-- Every entity that is a member in a tie has a specified role in the relationship.
-- Ties must have at least two anchor roles and zero or more knot roles.
--
-- In a concurrent-reliance-temporal model a tie is two tables, as an attribute is. The posit table holds the roles, and
-- the changing time if the tie is historized, under an identity of the posit's own, given by the load; the annex table
-- holds who said it (the positor), when, how reliable the positor thinks it is, and the assertion that is computed from
-- that (+, ? or -, as for attributes). The posit table is hashed on the first role of the tie's
-- key that is an anchor or a nexus, in that one's colocation group, as the tie of uni is, and its primary key is that
-- role and the posit's identity: a Primary Key table is distributed by key columns, which come first. The annex is hashed
-- on the posit's identity, in no group. Keys and references are declared, not enforced: the integrity checks find what
-- breaks them.
--
-- Knotted historized tie posit table ---------------------------------------------------------------------------------
-- AC_partner_AC_with_ONG_currently_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_ID_partner to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_with to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of ONG_ID_currently to ONG_Pågående is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_partner_AC_with_ONG_currently_Posit` (
    `AC_ID_partner` smallint NOT NULL COMMENT 'One of the actors in the partnership.',
    `AC_partner_AC_with_ONG_currently_ID` int NOT NULL,
    `AC_ID_with` smallint NOT NULL COMMENT 'The other actor in the partnership.',
    `ONG_ID_currently` smallint NOT NULL COMMENT 'Whether the partnership is still ongoing (Yes) or has ended (No).',
    `AC_partner_AC_with_ONG_currently_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`AC_ID_partner`, `AC_partner_AC_with_ONG_currently_ID`)
COMMENT 'Marriage or domestic partnership between two actors. This is a one-to-one relationship, since an actor can have at most one partner at any point in time. History is never deleted, so the end of a partnership is recorded by changing its ongoing status to No.'
DISTRIBUTED BY HASH(`AC_ID_partner`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_partner_AC_with_ONG_currently_ID"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_partner_AC_with_ONG_currently_Annex table (of AC_partner_AC_with_ONG_currently_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_partner_AC_with_ONG_currently_Annex` (
    `AC_partner_AC_with_ONG_currently_ID` int NOT NULL,
    `AC_partner_AC_with_ONG_currently_Positor` smallint NOT NULL,
    `AC_partner_AC_with_ONG_currently_PositedAt` datetime NOT NULL,
    `AC_partner_AC_with_ONG_currently_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_partner_AC_with_ONG_currently` int NOT NULL,
    `AC_partner_AC_with_ONG_currently_Assertion` char(1) AS (
        CASE
            WHEN `AC_partner_AC_with_ONG_currently_Reliability` > 0 THEN '+'
            WHEN `AC_partner_AC_with_ONG_currently_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_partner_AC_with_ONG_currently_ID`, `AC_partner_AC_with_ONG_currently_Positor`, `AC_partner_AC_with_ONG_currently_PositedAt`)
DISTRIBUTED BY HASH(`AC_partner_AC_with_ONG_currently_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_partner_AC_with_ONG_currently_ID) REFERENCES ties.AC_partner_AC_with_ONG_currently_Posit(AC_partner_AC_with_ONG_currently_ID)"
);
-- Static tie posit table ---------------------------------------------------------------------------------------------
-- AC_subset_PN_of_Posit table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_ID_subset to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_subset_PN_of_Posit` (
    `AC_ID_subset` smallint NOT NULL COMMENT 'An actor, a person who performs parts in programs and is cast in events.',
    `AC_subset_PN_of_ID` int NOT NULL,
    `PN_ID_of` bigint NOT NULL COMMENT 'The person who is the actor.'
)
PRIMARY KEY (`AC_ID_subset`, `AC_subset_PN_of_ID`)
DISTRIBUTED BY HASH(`AC_ID_subset`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_subset_PN_of_ID",
    "foreign_key_constraints" = "(PN_ID_of) REFERENCES anchors.PN_Person(PN_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_subset_PN_of_Annex table (of AC_subset_PN_of_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_subset_PN_of_Annex` (
    `AC_subset_PN_of_ID` int NOT NULL,
    `AC_subset_PN_of_Positor` smallint NOT NULL,
    `AC_subset_PN_of_PositedAt` datetime NOT NULL,
    `AC_subset_PN_of_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_subset_PN_of` int NOT NULL,
    `AC_subset_PN_of_Assertion` char(1) AS (
        CASE
            WHEN `AC_subset_PN_of_Reliability` > 0 THEN '+'
            WHEN `AC_subset_PN_of_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_subset_PN_of_ID`, `AC_subset_PN_of_Positor`, `AC_subset_PN_of_PositedAt`)
DISTRIBUTED BY HASH(`AC_subset_PN_of_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_subset_PN_of_ID) REFERENCES ties.AC_subset_PN_of_Posit(AC_subset_PN_of_ID)"
);
-- Static tie posit table ---------------------------------------------------------------------------------------------
-- EV_in_AC_rollsattes_Posit table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_ID_in to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_rollsattes to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`EV_in_AC_rollsattes_Posit` (
    `EV_ID_in` bigint NOT NULL COMMENT 'The event the actor was cast in.',
    `EV_in_AC_rollsattes_ID` int NOT NULL,
    `AC_ID_rollsattes` smallint NOT NULL COMMENT 'An actor cast in the event.'
)
PRIMARY KEY (`EV_ID_in`, `EV_in_AC_rollsattes_ID`)
COMMENT 'The actors that were cast in an event, meaning those who performed at that performance.'
DISTRIBUTED BY HASH(`EV_ID_in`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse",
    "unique_constraints" = "EV_in_AC_rollsattes_ID"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- EV_in_AC_rollsattes_Annex table (of EV_in_AC_rollsattes_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`EV_in_AC_rollsattes_Annex` (
    `EV_in_AC_rollsattes_ID` int NOT NULL,
    `EV_in_AC_rollsattes_Positor` smallint NOT NULL,
    `EV_in_AC_rollsattes_PositedAt` datetime NOT NULL,
    `EV_in_AC_rollsattes_Reliability` decimal(5,2) NOT NULL,
    `Metadata_EV_in_AC_rollsattes` int NOT NULL,
    `EV_in_AC_rollsattes_Assertion` char(1) AS (
        CASE
            WHEN `EV_in_AC_rollsattes_Reliability` > 0 THEN '+'
            WHEN `EV_in_AC_rollsattes_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_in_AC_rollsattes_ID`, `EV_in_AC_rollsattes_Positor`, `EV_in_AC_rollsattes_PositedAt`)
DISTRIBUTED BY HASH(`EV_in_AC_rollsattes_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(EV_in_AC_rollsattes_ID) REFERENCES ties.EV_in_AC_rollsattes_Posit(EV_in_AC_rollsattes_ID)"
);
-- Knotted historized tie posit table ---------------------------------------------------------------------------------
-- AC_deltar_PR_in_RAT_fick_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_ID_deltar to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PR_ID_in to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_deltar_PR_in_RAT_fick_Posit` (
    `AC_ID_deltar` smallint NOT NULL COMMENT 'The actor having a part in the program.',
    `AC_deltar_PR_in_RAT_fick_ID` int NOT NULL,
    `PR_ID_in` bigint NOT NULL COMMENT 'The program the actor has a part in.',
    `RAT_ID_fick` smallint NOT NULL COMMENT 'The rating the actor got for the part.',
    `AC_deltar_PR_in_RAT_fick_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`AC_ID_deltar`, `AC_deltar_PR_in_RAT_fick_ID`)
COMMENT 'Actors having a part in a program, along with a rating of how well they perform the part. Historized, since the rating may change over time.'
DISTRIBUTED BY HASH(`AC_ID_deltar`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_deltar_PR_in_RAT_fick_ID",
    "foreign_key_constraints" = "(RAT_ID_fick) REFERENCES knots.RAT_Betyg(RAT_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_deltar_PR_in_RAT_fick_Annex table (of AC_deltar_PR_in_RAT_fick_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_deltar_PR_in_RAT_fick_Annex` (
    `AC_deltar_PR_in_RAT_fick_ID` int NOT NULL,
    `AC_deltar_PR_in_RAT_fick_Positor` smallint NOT NULL,
    `AC_deltar_PR_in_RAT_fick_PositedAt` datetime NOT NULL,
    `AC_deltar_PR_in_RAT_fick_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_deltar_PR_in_RAT_fick` int NOT NULL,
    `AC_deltar_PR_in_RAT_fick_Assertion` char(1) AS (
        CASE
            WHEN `AC_deltar_PR_in_RAT_fick_Reliability` > 0 THEN '+'
            WHEN `AC_deltar_PR_in_RAT_fick_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_deltar_PR_in_RAT_fick_ID`, `AC_deltar_PR_in_RAT_fick_Positor`, `AC_deltar_PR_in_RAT_fick_PositedAt`)
DISTRIBUTED BY HASH(`AC_deltar_PR_in_RAT_fick_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_deltar_PR_in_RAT_fick_ID) REFERENCES ties.AC_deltar_PR_in_RAT_fick_Posit(AC_deltar_PR_in_RAT_fick_ID)"
);
-- Historized tie posit table -----------------------------------------------------------------------------------------
-- ST_at_PR_spelas_Posit table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_ID_spelas to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`ST_at_PR_spelas_Posit` (
    `ST_ID_at` int NOT NULL COMMENT 'The stage where the program is playing.',
    `ST_at_PR_spelas_ID` int NOT NULL,
    `PR_ID_spelas` bigint NOT NULL COMMENT 'The program playing at the stage.',
    `ST_at_PR_spelas_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`ST_ID_at`, `ST_at_PR_spelas_ID`)
COMMENT 'Programs that are currently playing at stages, meaning which stage is running which program. Historized over time.'
DISTRIBUTED BY HASH(`ST_ID_at`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "unique_constraints" = "ST_at_PR_spelas_ID",
    "foreign_key_constraints" = "(ST_ID_at) REFERENCES anchors.ST_Scen(ST_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- ST_at_PR_spelas_Annex table (of ST_at_PR_spelas_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`ST_at_PR_spelas_Annex` (
    `ST_at_PR_spelas_ID` int NOT NULL,
    `ST_at_PR_spelas_Positor` smallint NOT NULL,
    `ST_at_PR_spelas_PositedAt` datetime NOT NULL,
    `ST_at_PR_spelas_Reliability` decimal(5,2) NOT NULL,
    `Metadata_ST_at_PR_spelas` int NOT NULL,
    `ST_at_PR_spelas_Assertion` char(1) AS (
        CASE
            WHEN `ST_at_PR_spelas_Reliability` > 0 THEN '+'
            WHEN `ST_at_PR_spelas_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_at_PR_spelas_ID`, `ST_at_PR_spelas_Positor`, `ST_at_PR_spelas_PositedAt`)
DISTRIBUTED BY HASH(`ST_at_PR_spelas_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_at_PR_spelas_ID) REFERENCES ties.ST_at_PR_spelas_Posit(ST_at_PR_spelas_ID)"
);
-- Knotted static tie posit table -------------------------------------------------------------------------------------
-- AC_förälder_AC_barn_PAT_har_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: that AC_förälder_AC_barn_PAT_har_ID is unique is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_förälder to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_barn to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PAT_ID_har to PAT_Föräldratyp is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_förälder_AC_barn_PAT_har_Posit` (
    `AC_ID_förälder` smallint NOT NULL COMMENT 'The actor who is the parent.',
    `AC_förälder_AC_barn_PAT_har_ID` int NOT NULL,
    `AC_ID_barn` smallint NOT NULL COMMENT 'The actor who is the child.',
    `PAT_ID_har` smallint NOT NULL COMMENT 'The type of parental relationship.'
)
PRIMARY KEY (`AC_ID_förälder`, `AC_förälder_AC_barn_PAT_har_ID`)
COMMENT 'Parent-child relationships between actors, along with the type of parental relationship.'
DISTRIBUTED BY HASH(`AC_ID_förälder`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_förälder_AC_barn_PAT_har_Annex table (of AC_förälder_AC_barn_PAT_har_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_förälder_AC_barn_PAT_har_ID to AC_förälder_AC_barn_PAT_har_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_förälder_AC_barn_PAT_har_Annex` (
    `AC_förälder_AC_barn_PAT_har_ID` int NOT NULL,
    `AC_förälder_AC_barn_PAT_har_Positor` smallint NOT NULL,
    `AC_förälder_AC_barn_PAT_har_PositedAt` datetime NOT NULL,
    `AC_förälder_AC_barn_PAT_har_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_förälder_AC_barn_PAT_har` int NOT NULL,
    `AC_förälder_AC_barn_PAT_har_Assertion` char(1) AS (
        CASE
            WHEN `AC_förälder_AC_barn_PAT_har_Reliability` > 0 THEN '+'
            WHEN `AC_förälder_AC_barn_PAT_har_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_förälder_AC_barn_PAT_har_ID`, `AC_förälder_AC_barn_PAT_har_Positor`, `AC_förälder_AC_barn_PAT_har_PositedAt`)
DISTRIBUTED BY HASH(`AC_förälder_AC_barn_PAT_har_ID`) BUCKETS 8;
-- Historized tie posit table -----------------------------------------------------------------------------------------
-- PR_innehåll_ST_plats_EV_of_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: that PR_innehåll_ST_plats_EV_of_ID is unique is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PR_ID_innehåll to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of EV_ID_of to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`PR_innehåll_ST_plats_EV_of_Posit` (
    `PR_ID_innehåll` bigint NOT NULL COMMENT 'The program that made up the content of the event.',
    `PR_innehåll_ST_plats_EV_of_ID` int NOT NULL,
    `ST_ID_plats` int NOT NULL COMMENT 'The stage where the event was located.',
    `EV_ID_of` bigint NOT NULL COMMENT 'The event.',
    `PR_innehåll_ST_plats_EV_of_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`PR_ID_innehåll`, `PR_innehåll_ST_plats_EV_of_ID`)
COMMENT 'The program content and stage location of an event, connecting each event to what was played and where. This deliberately repeats the wasHeldAt and wasPlayed roles of the Event nexus, to show that the same fact can be modeled either as nexus roles or as a tie.'
DISTRIBUTED BY HASH(`PR_ID_innehåll`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Föreställning",
    "foreign_key_constraints" = "(ST_ID_plats) REFERENCES anchors.ST_Scen(ST_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- PR_innehåll_ST_plats_EV_of_Annex table (of PR_innehåll_ST_plats_EV_of_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_innehåll_ST_plats_EV_of_ID to PR_innehåll_ST_plats_EV_of_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`PR_innehåll_ST_plats_EV_of_Annex` (
    `PR_innehåll_ST_plats_EV_of_ID` int NOT NULL,
    `PR_innehåll_ST_plats_EV_of_Positor` smallint NOT NULL,
    `PR_innehåll_ST_plats_EV_of_PositedAt` datetime NOT NULL,
    `PR_innehåll_ST_plats_EV_of_Reliability` decimal(5,2) NOT NULL,
    `Metadata_PR_innehåll_ST_plats_EV_of` int NOT NULL,
    `PR_innehåll_ST_plats_EV_of_Assertion` char(1) AS (
        CASE
            WHEN `PR_innehåll_ST_plats_EV_of_Reliability` > 0 THEN '+'
            WHEN `PR_innehåll_ST_plats_EV_of_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`PR_innehåll_ST_plats_EV_of_ID`, `PR_innehåll_ST_plats_EV_of_Positor`, `PR_innehåll_ST_plats_EV_of_PositedAt`)
DISTRIBUTED BY HASH(`PR_innehåll_ST_plats_EV_of_ID`) BUCKETS 8;
-- TIE ASSEMBLED VIEWS ------------------------------------------------------------------------------------------------
--
-- The assembled view of a tie combines its posit and annex tables: every annex row, with its posit. It has the name that
-- the tie table has in uni-temporal modeling.
--
CREATE OR REPLACE VIEW `ties`.`AC_partner_AC_with_ONG_currently` AS
SELECT
    a.`Metadata_AC_partner_AC_with_ONG_currently`,
    p.`AC_partner_AC_with_ONG_currently_ID`,
    p.`AC_ID_partner`,
    p.`AC_ID_with`,
    p.`ONG_ID_currently`,
    p.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    a.`AC_partner_AC_with_ONG_currently_PositedAt`,
    a.`AC_partner_AC_with_ONG_currently_Positor`,
    a.`AC_partner_AC_with_ONG_currently_Reliability`,
    a.`AC_partner_AC_with_ONG_currently_Assertion`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
JOIN
    `ties`.`AC_partner_AC_with_ONG_currently_Annex` a
ON
    a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
;
CREATE OR REPLACE VIEW `ties`.`AC_subset_PN_of` AS
SELECT
    a.`Metadata_AC_subset_PN_of`,
    p.`AC_subset_PN_of_ID`,
    p.`AC_ID_subset`,
    p.`PN_ID_of`,
    a.`AC_subset_PN_of_PositedAt`,
    a.`AC_subset_PN_of_Positor`,
    a.`AC_subset_PN_of_Reliability`,
    a.`AC_subset_PN_of_Assertion`
FROM
    `ties`.`AC_subset_PN_of_Posit` p
JOIN
    `ties`.`AC_subset_PN_of_Annex` a
ON
    a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
;
CREATE OR REPLACE VIEW `ties`.`EV_in_AC_rollsattes` AS
SELECT
    a.`Metadata_EV_in_AC_rollsattes`,
    p.`EV_in_AC_rollsattes_ID`,
    p.`EV_ID_in`,
    p.`AC_ID_rollsattes`,
    a.`EV_in_AC_rollsattes_PositedAt`,
    a.`EV_in_AC_rollsattes_Positor`,
    a.`EV_in_AC_rollsattes_Reliability`,
    a.`EV_in_AC_rollsattes_Assertion`
FROM
    `ties`.`EV_in_AC_rollsattes_Posit` p
JOIN
    `ties`.`EV_in_AC_rollsattes_Annex` a
ON
    a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
;
CREATE OR REPLACE VIEW `ties`.`AC_deltar_PR_in_RAT_fick` AS
SELECT
    a.`Metadata_AC_deltar_PR_in_RAT_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ID`,
    p.`AC_ID_deltar`,
    p.`PR_ID_in`,
    p.`RAT_ID_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    a.`AC_deltar_PR_in_RAT_fick_Positor`,
    a.`AC_deltar_PR_in_RAT_fick_Reliability`,
    a.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
JOIN
    `ties`.`AC_deltar_PR_in_RAT_fick_Annex` a
ON
    a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
;
CREATE OR REPLACE VIEW `ties`.`ST_at_PR_spelas` AS
SELECT
    a.`Metadata_ST_at_PR_spelas`,
    p.`ST_at_PR_spelas_ID`,
    p.`ST_ID_at`,
    p.`PR_ID_spelas`,
    p.`ST_at_PR_spelas_ChangedAt`,
    a.`ST_at_PR_spelas_PositedAt`,
    a.`ST_at_PR_spelas_Positor`,
    a.`ST_at_PR_spelas_Reliability`,
    a.`ST_at_PR_spelas_Assertion`
FROM
    `ties`.`ST_at_PR_spelas_Posit` p
JOIN
    `ties`.`ST_at_PR_spelas_Annex` a
ON
    a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
;
CREATE OR REPLACE VIEW `ties`.`AC_förälder_AC_barn_PAT_har` AS
SELECT
    a.`Metadata_AC_förälder_AC_barn_PAT_har`,
    p.`AC_förälder_AC_barn_PAT_har_ID`,
    p.`AC_ID_förälder`,
    p.`AC_ID_barn`,
    p.`PAT_ID_har`,
    a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    a.`AC_förälder_AC_barn_PAT_har_Positor`,
    a.`AC_förälder_AC_barn_PAT_har_Reliability`,
    a.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
JOIN
    `ties`.`AC_förälder_AC_barn_PAT_har_Annex` a
ON
    a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
;
CREATE OR REPLACE VIEW `ties`.`PR_innehåll_ST_plats_EV_of` AS
SELECT
    a.`Metadata_PR_innehåll_ST_plats_EV_of`,
    p.`PR_innehåll_ST_plats_EV_of_ID`,
    p.`PR_ID_innehåll`,
    p.`ST_ID_plats`,
    p.`EV_ID_of`,
    p.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    a.`PR_innehåll_ST_plats_EV_of_Positor`,
    a.`PR_innehåll_ST_plats_EV_of_Reliability`,
    a.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
JOIN
    `ties`.`PR_innehåll_ST_plats_EV_of_Annex` a
ON
    a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
;
-- TIE REWINDERS AND FORWARDERS ---------------------------------------------------------------------------------------
--
-- As for attributes: r<posit table> has the posits up to @changingTimepoint, f<posit table> those after it, r<annex
-- table> the annex rows up to @positingTimepoint, and r<tie> (f<tie>) each posit up to (after) @changingTimepoint with the
-- latest of its annex rows up to @positingTimepoint, of each positor, or of @positor alone when it is set. A static tie
-- has no changing time, so its r<tie> does not read @changingTimepoint, and it has no forwarder.
--
CREATE OR REPLACE VIEW `ties`.`rAC_partner_AC_with_ONG_currently_Posit` AS
SELECT
    `AC_partner_AC_with_ONG_currently_ID`,
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
WHERE
    `AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_partner_AC_with_ONG_currently_Posit` AS
SELECT
    `AC_partner_AC_with_ONG_currently_ID`,
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
WHERE
    `AC_partner_AC_with_ONG_currently_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_partner_AC_with_ONG_currently_Annex` AS
SELECT
    `Metadata_AC_partner_AC_with_ONG_currently`,
    `AC_partner_AC_with_ONG_currently_ID`,
    `AC_partner_AC_with_ONG_currently_PositedAt`,
    `AC_partner_AC_with_ONG_currently_Positor`,
    `AC_partner_AC_with_ONG_currently_Reliability`,
    `AC_partner_AC_with_ONG_currently_Assertion`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Annex`
WHERE
    `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_partner_AC_with_ONG_currently` AS
SELECT
    a.`Metadata_AC_partner_AC_with_ONG_currently`,
    p.`AC_partner_AC_with_ONG_currently_ID`,
    p.`AC_ID_partner`,
    p.`AC_ID_with`,
    p.`ONG_ID_currently`,
    p.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    a.`AC_partner_AC_with_ONG_currently_PositedAt`,
    a.`AC_partner_AC_with_ONG_currently_Positor`,
    a.`AC_partner_AC_with_ONG_currently_Reliability`,
    a.`AC_partner_AC_with_ONG_currently_Assertion`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Positor`,
        max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
        max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
        max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
        max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently_Annex`
    WHERE
        `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_partner_AC_with_ONG_currently_Positor` = COALESCE(CAST(@positor AS smallint), `AC_partner_AC_with_ONG_currently_Positor`)
    GROUP BY
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Positor`
) a
ON
    a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
WHERE
    p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_partner_AC_with_ONG_currently` AS
SELECT
    a.`Metadata_AC_partner_AC_with_ONG_currently`,
    p.`AC_partner_AC_with_ONG_currently_ID`,
    p.`AC_ID_partner`,
    p.`AC_ID_with`,
    p.`ONG_ID_currently`,
    p.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    a.`AC_partner_AC_with_ONG_currently_PositedAt`,
    a.`AC_partner_AC_with_ONG_currently_Positor`,
    a.`AC_partner_AC_with_ONG_currently_Reliability`,
    a.`AC_partner_AC_with_ONG_currently_Assertion`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Positor`,
        max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
        max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
        max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
        max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently_Annex`
    WHERE
        `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_partner_AC_with_ONG_currently_Positor` = COALESCE(CAST(@positor AS smallint), `AC_partner_AC_with_ONG_currently_Positor`)
    GROUP BY
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Positor`
) a
ON
    a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
WHERE
    p.`AC_partner_AC_with_ONG_currently_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_subset_PN_of_Annex` AS
SELECT
    `Metadata_AC_subset_PN_of`,
    `AC_subset_PN_of_ID`,
    `AC_subset_PN_of_PositedAt`,
    `AC_subset_PN_of_Positor`,
    `AC_subset_PN_of_Reliability`,
    `AC_subset_PN_of_Assertion`
FROM
    `ties`.`AC_subset_PN_of_Annex`
WHERE
    `AC_subset_PN_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_subset_PN_of` AS
SELECT
    a.`Metadata_AC_subset_PN_of`,
    p.`AC_subset_PN_of_ID`,
    p.`AC_ID_subset`,
    p.`PN_ID_of`,
    a.`AC_subset_PN_of_PositedAt`,
    a.`AC_subset_PN_of_Positor`,
    a.`AC_subset_PN_of_Reliability`,
    a.`AC_subset_PN_of_Assertion`
FROM
    `ties`.`AC_subset_PN_of_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_subset_PN_of_ID`,
        `AC_subset_PN_of_Positor`,
        max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
        max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
        max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`,
        max_by(`AC_subset_PN_of_Assertion`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Assertion`
    FROM
        `ties`.`AC_subset_PN_of_Annex`
    WHERE
        `AC_subset_PN_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_subset_PN_of_Positor` = COALESCE(CAST(@positor AS smallint), `AC_subset_PN_of_Positor`)
    GROUP BY
        `AC_subset_PN_of_ID`,
        `AC_subset_PN_of_Positor`
) a
ON
    a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
;
CREATE OR REPLACE VIEW `ties`.`rEV_in_AC_rollsattes_Annex` AS
SELECT
    `Metadata_EV_in_AC_rollsattes`,
    `EV_in_AC_rollsattes_ID`,
    `EV_in_AC_rollsattes_PositedAt`,
    `EV_in_AC_rollsattes_Positor`,
    `EV_in_AC_rollsattes_Reliability`,
    `EV_in_AC_rollsattes_Assertion`
FROM
    `ties`.`EV_in_AC_rollsattes_Annex`
WHERE
    `EV_in_AC_rollsattes_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rEV_in_AC_rollsattes` AS
SELECT
    a.`Metadata_EV_in_AC_rollsattes`,
    p.`EV_in_AC_rollsattes_ID`,
    p.`EV_ID_in`,
    p.`AC_ID_rollsattes`,
    a.`EV_in_AC_rollsattes_PositedAt`,
    a.`EV_in_AC_rollsattes_Positor`,
    a.`EV_in_AC_rollsattes_Reliability`,
    a.`EV_in_AC_rollsattes_Assertion`
FROM
    `ties`.`EV_in_AC_rollsattes_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_in_AC_rollsattes_ID`,
        `EV_in_AC_rollsattes_Positor`,
        max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
        max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
        max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`,
        max_by(`EV_in_AC_rollsattes_Assertion`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Assertion`
    FROM
        `ties`.`EV_in_AC_rollsattes_Annex`
    WHERE
        `EV_in_AC_rollsattes_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_in_AC_rollsattes_Positor` = COALESCE(CAST(@positor AS smallint), `EV_in_AC_rollsattes_Positor`)
    GROUP BY
        `EV_in_AC_rollsattes_ID`,
        `EV_in_AC_rollsattes_Positor`
) a
ON
    a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
;
CREATE OR REPLACE VIEW `ties`.`rAC_deltar_PR_in_RAT_fick_Posit` AS
SELECT
    `AC_deltar_PR_in_RAT_fick_ID`,
    `AC_ID_deltar`,
    `PR_ID_in`,
    `RAT_ID_fick`,
    `AC_deltar_PR_in_RAT_fick_ChangedAt`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit`
WHERE
    `AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_deltar_PR_in_RAT_fick_Posit` AS
SELECT
    `AC_deltar_PR_in_RAT_fick_ID`,
    `AC_ID_deltar`,
    `PR_ID_in`,
    `RAT_ID_fick`,
    `AC_deltar_PR_in_RAT_fick_ChangedAt`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit`
WHERE
    `AC_deltar_PR_in_RAT_fick_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_deltar_PR_in_RAT_fick_Annex` AS
SELECT
    `Metadata_AC_deltar_PR_in_RAT_fick`,
    `AC_deltar_PR_in_RAT_fick_ID`,
    `AC_deltar_PR_in_RAT_fick_PositedAt`,
    `AC_deltar_PR_in_RAT_fick_Positor`,
    `AC_deltar_PR_in_RAT_fick_Reliability`,
    `AC_deltar_PR_in_RAT_fick_Assertion`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
WHERE
    `AC_deltar_PR_in_RAT_fick_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_deltar_PR_in_RAT_fick` AS
SELECT
    a.`Metadata_AC_deltar_PR_in_RAT_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ID`,
    p.`AC_ID_deltar`,
    p.`PR_ID_in`,
    p.`RAT_ID_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    a.`AC_deltar_PR_in_RAT_fick_Positor`,
    a.`AC_deltar_PR_in_RAT_fick_Reliability`,
    a.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_deltar_PR_in_RAT_fick_ID`,
        `AC_deltar_PR_in_RAT_fick_Positor`,
        max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
        max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
        max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
        max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
    WHERE
        `AC_deltar_PR_in_RAT_fick_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_deltar_PR_in_RAT_fick_Positor` = COALESCE(CAST(@positor AS smallint), `AC_deltar_PR_in_RAT_fick_Positor`)
    GROUP BY
        `AC_deltar_PR_in_RAT_fick_ID`,
        `AC_deltar_PR_in_RAT_fick_Positor`
) a
ON
    a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
WHERE
    p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_deltar_PR_in_RAT_fick` AS
SELECT
    a.`Metadata_AC_deltar_PR_in_RAT_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ID`,
    p.`AC_ID_deltar`,
    p.`PR_ID_in`,
    p.`RAT_ID_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    a.`AC_deltar_PR_in_RAT_fick_Positor`,
    a.`AC_deltar_PR_in_RAT_fick_Reliability`,
    a.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_deltar_PR_in_RAT_fick_ID`,
        `AC_deltar_PR_in_RAT_fick_Positor`,
        max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
        max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
        max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
        max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
    WHERE
        `AC_deltar_PR_in_RAT_fick_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_deltar_PR_in_RAT_fick_Positor` = COALESCE(CAST(@positor AS smallint), `AC_deltar_PR_in_RAT_fick_Positor`)
    GROUP BY
        `AC_deltar_PR_in_RAT_fick_ID`,
        `AC_deltar_PR_in_RAT_fick_Positor`
) a
ON
    a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
WHERE
    p.`AC_deltar_PR_in_RAT_fick_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_spelas_Posit` AS
SELECT
    `ST_at_PR_spelas_ID`,
    `ST_ID_at`,
    `PR_ID_spelas`,
    `ST_at_PR_spelas_ChangedAt`
FROM
    `ties`.`ST_at_PR_spelas_Posit`
WHERE
    `ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fST_at_PR_spelas_Posit` AS
SELECT
    `ST_at_PR_spelas_ID`,
    `ST_ID_at`,
    `PR_ID_spelas`,
    `ST_at_PR_spelas_ChangedAt`
FROM
    `ties`.`ST_at_PR_spelas_Posit`
WHERE
    `ST_at_PR_spelas_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_spelas_Annex` AS
SELECT
    `Metadata_ST_at_PR_spelas`,
    `ST_at_PR_spelas_ID`,
    `ST_at_PR_spelas_PositedAt`,
    `ST_at_PR_spelas_Positor`,
    `ST_at_PR_spelas_Reliability`,
    `ST_at_PR_spelas_Assertion`
FROM
    `ties`.`ST_at_PR_spelas_Annex`
WHERE
    `ST_at_PR_spelas_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_spelas` AS
SELECT
    a.`Metadata_ST_at_PR_spelas`,
    p.`ST_at_PR_spelas_ID`,
    p.`ST_ID_at`,
    p.`PR_ID_spelas`,
    p.`ST_at_PR_spelas_ChangedAt`,
    a.`ST_at_PR_spelas_PositedAt`,
    a.`ST_at_PR_spelas_Positor`,
    a.`ST_at_PR_spelas_Reliability`,
    a.`ST_at_PR_spelas_Assertion`
FROM
    `ties`.`ST_at_PR_spelas_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_at_PR_spelas_ID`,
        `ST_at_PR_spelas_Positor`,
        max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
        max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
        max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
        max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
    FROM
        `ties`.`ST_at_PR_spelas_Annex`
    WHERE
        `ST_at_PR_spelas_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_at_PR_spelas_Positor` = COALESCE(CAST(@positor AS smallint), `ST_at_PR_spelas_Positor`)
    GROUP BY
        `ST_at_PR_spelas_ID`,
        `ST_at_PR_spelas_Positor`
) a
ON
    a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
WHERE
    p.`ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fST_at_PR_spelas` AS
SELECT
    a.`Metadata_ST_at_PR_spelas`,
    p.`ST_at_PR_spelas_ID`,
    p.`ST_ID_at`,
    p.`PR_ID_spelas`,
    p.`ST_at_PR_spelas_ChangedAt`,
    a.`ST_at_PR_spelas_PositedAt`,
    a.`ST_at_PR_spelas_Positor`,
    a.`ST_at_PR_spelas_Reliability`,
    a.`ST_at_PR_spelas_Assertion`
FROM
    `ties`.`ST_at_PR_spelas_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_at_PR_spelas_ID`,
        `ST_at_PR_spelas_Positor`,
        max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
        max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
        max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
        max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
    FROM
        `ties`.`ST_at_PR_spelas_Annex`
    WHERE
        `ST_at_PR_spelas_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_at_PR_spelas_Positor` = COALESCE(CAST(@positor AS smallint), `ST_at_PR_spelas_Positor`)
    GROUP BY
        `ST_at_PR_spelas_ID`,
        `ST_at_PR_spelas_Positor`
) a
ON
    a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
WHERE
    p.`ST_at_PR_spelas_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_förälder_AC_barn_PAT_har_Annex` AS
SELECT
    `Metadata_AC_förälder_AC_barn_PAT_har`,
    `AC_förälder_AC_barn_PAT_har_ID`,
    `AC_förälder_AC_barn_PAT_har_PositedAt`,
    `AC_förälder_AC_barn_PAT_har_Positor`,
    `AC_förälder_AC_barn_PAT_har_Reliability`,
    `AC_förälder_AC_barn_PAT_har_Assertion`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
WHERE
    `AC_förälder_AC_barn_PAT_har_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_förälder_AC_barn_PAT_har` AS
SELECT
    a.`Metadata_AC_förälder_AC_barn_PAT_har`,
    p.`AC_förälder_AC_barn_PAT_har_ID`,
    p.`AC_ID_förälder`,
    p.`AC_ID_barn`,
    p.`PAT_ID_har`,
    a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    a.`AC_förälder_AC_barn_PAT_har_Positor`,
    a.`AC_förälder_AC_barn_PAT_har_Reliability`,
    a.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_förälder_AC_barn_PAT_har_ID`,
        `AC_förälder_AC_barn_PAT_har_Positor`,
        max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
        max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
        max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`,
        max_by(`AC_förälder_AC_barn_PAT_har_Assertion`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Assertion`
    FROM
        `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
    WHERE
        `AC_förälder_AC_barn_PAT_har_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_förälder_AC_barn_PAT_har_Positor` = COALESCE(CAST(@positor AS smallint), `AC_förälder_AC_barn_PAT_har_Positor`)
    GROUP BY
        `AC_förälder_AC_barn_PAT_har_ID`,
        `AC_förälder_AC_barn_PAT_har_Positor`
) a
ON
    a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
;
CREATE OR REPLACE VIEW `ties`.`rPR_innehåll_ST_plats_EV_of_Posit` AS
SELECT
    `PR_innehåll_ST_plats_EV_of_ID`,
    `PR_ID_innehåll`,
    `ST_ID_plats`,
    `EV_ID_of`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
WHERE
    `PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fPR_innehåll_ST_plats_EV_of_Posit` AS
SELECT
    `PR_innehåll_ST_plats_EV_of_ID`,
    `PR_ID_innehåll`,
    `ST_ID_plats`,
    `EV_ID_of`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
WHERE
    `PR_innehåll_ST_plats_EV_of_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rPR_innehåll_ST_plats_EV_of_Annex` AS
SELECT
    `Metadata_PR_innehåll_ST_plats_EV_of`,
    `PR_innehåll_ST_plats_EV_of_ID`,
    `PR_innehåll_ST_plats_EV_of_PositedAt`,
    `PR_innehåll_ST_plats_EV_of_Positor`,
    `PR_innehåll_ST_plats_EV_of_Reliability`,
    `PR_innehåll_ST_plats_EV_of_Assertion`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
WHERE
    `PR_innehåll_ST_plats_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rPR_innehåll_ST_plats_EV_of` AS
SELECT
    a.`Metadata_PR_innehåll_ST_plats_EV_of`,
    p.`PR_innehåll_ST_plats_EV_of_ID`,
    p.`PR_ID_innehåll`,
    p.`ST_ID_plats`,
    p.`EV_ID_of`,
    p.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    a.`PR_innehåll_ST_plats_EV_of_Positor`,
    a.`PR_innehåll_ST_plats_EV_of_Reliability`,
    a.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_innehåll_ST_plats_EV_of_ID`,
        `PR_innehåll_ST_plats_EV_of_Positor`,
        max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
        max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
        max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
        max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
    WHERE
        `PR_innehåll_ST_plats_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_innehåll_ST_plats_EV_of_Positor` = COALESCE(CAST(@positor AS smallint), `PR_innehåll_ST_plats_EV_of_Positor`)
    GROUP BY
        `PR_innehåll_ST_plats_EV_of_ID`,
        `PR_innehåll_ST_plats_EV_of_Positor`
) a
ON
    a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
WHERE
    p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fPR_innehåll_ST_plats_EV_of` AS
SELECT
    a.`Metadata_PR_innehåll_ST_plats_EV_of`,
    p.`PR_innehåll_ST_plats_EV_of_ID`,
    p.`PR_ID_innehåll`,
    p.`ST_ID_plats`,
    p.`EV_ID_of`,
    p.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    a.`PR_innehåll_ST_plats_EV_of_Positor`,
    a.`PR_innehåll_ST_plats_EV_of_Reliability`,
    a.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_innehåll_ST_plats_EV_of_ID`,
        `PR_innehåll_ST_plats_EV_of_Positor`,
        max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
        max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
        max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
        max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
    WHERE
        `PR_innehåll_ST_plats_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_innehåll_ST_plats_EV_of_Positor` = COALESCE(CAST(@positor AS smallint), `PR_innehåll_ST_plats_EV_of_Positor`)
    GROUP BY
        `PR_innehåll_ST_plats_EV_of_ID`,
        `PR_innehåll_ST_plats_EV_of_Positor`
) a
ON
    a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
WHERE
    p.`PR_innehåll_ST_plats_EV_of_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
-- ANCHOR TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Concurrent-reliance-temporal anchor perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and
-- difference (d), all views. StarRocks has no function that returns a table, so a perspective that takes an argument reads
-- it from a user variable, which a view reads from the session that queries it, when it is queried:
--
--   SET @positor = 0, @changingTimepoint = '2024-06-01', @positingTimepoint = '2024-07-01', @assertion = '+';
--   SELECT * FROM tAC_Actor;                              what the positor knew at the positing time about the changing time
--   SET @changingTimepoint = '2024-06-01';
--   SELECT * FROM pAC_Actor;                              what every positor knows now about the changing time
--
--   SET @intervalStart = '2024-01-01', @intervalEnd = '2024-12-31';
--   SET @selection = 'NAM PLV';                           the mnemonics of the attributes whose changes to show (NULL: all)
--   SELECT * FROM dAC_Actor;
--
-- A variable that is not set is NULL. Then the time-traveling perspective shows nothing for an unset @positor, and every
-- kind of assertion for an unset @assertion ('+', '-' or '?' otherwise); and as in the other temporalizations, a
-- perspective that reads an unset time has no value of a historized attribute (of any attribute, for @positingTimepoint),
-- and a difference perspective no row. The latest, point-in-time and now perspectives show, for each positor in the table
-- of positors, the positive assertions (up to no changing time, @changingTimepoint, or now) as they are known now.
--
-- For each attribute and positor a perspective shows, of the latest annex row of each posit (up to the positing time),
-- the assertion asked for at the latest changing time (up to the changing time) that has an assertion which is not a
-- retraction, which supersedes those before it whatever its sign, and of those the one posited last, and of those the
-- most reliable. It is found with windows and a GROUP BY, the last of them on the anchor's identity and the positor, and its
-- knot is joined inside it. StarRocks then knows that there is one row for each anchor and positor, and leaves the join out
-- of a query that does not use the attribute (table pruning, off by default: see the beginning of the script).
--
CREATE OR REPLACE VIEW `anchors`.`tST_Scen` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`,
        any_value(y.`Metadata_ST_NAM`) AS `Metadata_ST_NAM`,
        any_value(y.`ST_NAM_ID`) AS `ST_NAM_ID`,
        any_value(y.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        any_value(y.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        any_value(y.`ST_NAM_Reliability`) AS `ST_NAM_Reliability`,
        any_value(y.`ST_NAM_Assertion`) AS `ST_NAM_Assertion`,
        any_value(y.`ST_NAM_Scen_Namn`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_NAM_Positor`, x.`ST_NAM_ST_ID`
                ORDER BY
                    x.`ST_NAM_ChangedAt` DESC,
                    x.`ST_NAM_PositedAt` DESC,
                    x.`ST_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_NAM_ID`,
                p.`ST_NAM_ST_ID`,
                p.`ST_NAM_ChangedAt`,
                p.`ST_NAM_Scen_Namn`,
                a.`Metadata_ST_NAM`,
                a.`ST_NAM_Positor`,
                a.`ST_NAM_PositedAt`,
                a.`ST_NAM_Reliability`,
                a.`ST_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_NAM_Assertion` <> '?', p.`ST_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_NAM_Positor`, p.`ST_NAM_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Posit` p
            JOIN (
                SELECT
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`,
                    max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                    max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                    max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                    max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Annex`
                WHERE
                    `ST_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`
            ) a
            ON
                a.`ST_NAM_ID` = p.`ST_NAM_ID`
            WHERE
                p.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`ST_NAM_Assertion` = COALESCE(@assertion, x.`ST_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`ST_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`,
        any_value(y.`Metadata_ST_LOC`) AS `Metadata_ST_LOC`,
        any_value(y.`ST_LOC_ID`) AS `ST_LOC_ID`,
        any_value(y.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        any_value(y.`ST_LOC_Reliability`) AS `ST_LOC_Reliability`,
        any_value(y.`ST_LOC_Assertion`) AS `ST_LOC_Assertion`,
        any_value(y.`ST_LOC_Checksum`) AS `ST_LOC_Checksum`,
        any_value(y.`ST_LOC_Scen_Plats`) AS `ST_LOC_Scen_Plats`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_LOC_Positor`, x.`ST_LOC_ST_ID`
                ORDER BY
                    x.`ST_LOC_PositedAt` DESC,
                    x.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                WHERE
                    `ST_LOC_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) x
        WHERE
            x.`ST_LOC_Assertion` = COALESCE(@assertion, x.`ST_LOC_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`,
        any_value(y.`Metadata_ST_AVG`) AS `Metadata_ST_AVG`,
        any_value(y.`ST_AVG_ID`) AS `ST_AVG_ID`,
        any_value(y.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        any_value(y.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        any_value(y.`ST_AVG_Reliability`) AS `ST_AVG_Reliability`,
        any_value(y.`ST_AVG_Assertion`) AS `ST_AVG_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_AVG_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_AVG_Metadata_UTL`,
        any_value(y.`ST_AVG_UTL_ID`) AS `ST_AVG_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_AVG_Positor`, x.`ST_AVG_ST_ID`
                ORDER BY
                    x.`ST_AVG_ChangedAt` DESC,
                    x.`ST_AVG_PositedAt` DESC,
                    x.`ST_AVG_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_AVG_ID`,
                p.`ST_AVG_ST_ID`,
                p.`ST_AVG_ChangedAt`,
                p.`ST_AVG_UTL_ID`,
                a.`Metadata_ST_AVG`,
                a.`ST_AVG_Positor`,
                a.`ST_AVG_PositedAt`,
                a.`ST_AVG_Reliability`,
                a.`ST_AVG_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_AVG_Assertion` <> '?', p.`ST_AVG_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_AVG_Positor`, p.`ST_AVG_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Posit` p
            JOIN (
                SELECT
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`,
                    max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                    max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                    max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                    max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Annex`
                WHERE
                    `ST_AVG_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`
            ) a
            ON
                a.`ST_AVG_ID` = p.`ST_AVG_ID`
            WHERE
                p.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`ST_AVG_Assertion` = COALESCE(@assertion, x.`ST_AVG_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`ST_AVG_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_AVG_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`,
        any_value(y.`Metadata_ST_MIN`) AS `Metadata_ST_MIN`,
        any_value(y.`ST_MIN_ID`) AS `ST_MIN_ID`,
        any_value(y.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        any_value(y.`ST_MIN_Reliability`) AS `ST_MIN_Reliability`,
        any_value(y.`ST_MIN_Assertion`) AS `ST_MIN_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_MIN_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_MIN_Metadata_UTL`,
        any_value(y.`ST_MIN_UTL_ID`) AS `ST_MIN_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_MIN_Positor`, x.`ST_MIN_ST_ID`
                ORDER BY
                    x.`ST_MIN_PositedAt` DESC,
                    x.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                WHERE
                    `ST_MIN_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) x
        WHERE
            x.`ST_MIN_Assertion` = COALESCE(@assertion, x.`ST_MIN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_MIN_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = positors.`Positor`
WHERE
    positors.`Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `anchors`.`lST_Scen` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`,
        any_value(y.`Metadata_ST_NAM`) AS `Metadata_ST_NAM`,
        any_value(y.`ST_NAM_ID`) AS `ST_NAM_ID`,
        any_value(y.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        any_value(y.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        any_value(y.`ST_NAM_Reliability`) AS `ST_NAM_Reliability`,
        any_value(y.`ST_NAM_Assertion`) AS `ST_NAM_Assertion`,
        any_value(y.`ST_NAM_Scen_Namn`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_NAM_Positor`, x.`ST_NAM_ST_ID`
                ORDER BY
                    x.`ST_NAM_ChangedAt` DESC,
                    x.`ST_NAM_PositedAt` DESC,
                    x.`ST_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_NAM_ID`,
                p.`ST_NAM_ST_ID`,
                p.`ST_NAM_ChangedAt`,
                p.`ST_NAM_Scen_Namn`,
                a.`Metadata_ST_NAM`,
                a.`ST_NAM_Positor`,
                a.`ST_NAM_PositedAt`,
                a.`ST_NAM_Reliability`,
                a.`ST_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_NAM_Assertion` <> '?', p.`ST_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_NAM_Positor`, p.`ST_NAM_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Posit` p
            JOIN (
                SELECT
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`,
                    max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                    max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                    max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                    max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Annex`
                GROUP BY
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`
            ) a
            ON
                a.`ST_NAM_ID` = p.`ST_NAM_ID`
        ) x
        WHERE
            x.`ST_NAM_Assertion` = COALESCE('+', x.`ST_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`,
        any_value(y.`Metadata_ST_LOC`) AS `Metadata_ST_LOC`,
        any_value(y.`ST_LOC_ID`) AS `ST_LOC_ID`,
        any_value(y.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        any_value(y.`ST_LOC_Reliability`) AS `ST_LOC_Reliability`,
        any_value(y.`ST_LOC_Assertion`) AS `ST_LOC_Assertion`,
        any_value(y.`ST_LOC_Checksum`) AS `ST_LOC_Checksum`,
        any_value(y.`ST_LOC_Scen_Plats`) AS `ST_LOC_Scen_Plats`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_LOC_Positor`, x.`ST_LOC_ST_ID`
                ORDER BY
                    x.`ST_LOC_PositedAt` DESC,
                    x.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) x
        WHERE
            x.`ST_LOC_Assertion` = COALESCE('+', x.`ST_LOC_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`,
        any_value(y.`Metadata_ST_AVG`) AS `Metadata_ST_AVG`,
        any_value(y.`ST_AVG_ID`) AS `ST_AVG_ID`,
        any_value(y.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        any_value(y.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        any_value(y.`ST_AVG_Reliability`) AS `ST_AVG_Reliability`,
        any_value(y.`ST_AVG_Assertion`) AS `ST_AVG_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_AVG_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_AVG_Metadata_UTL`,
        any_value(y.`ST_AVG_UTL_ID`) AS `ST_AVG_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_AVG_Positor`, x.`ST_AVG_ST_ID`
                ORDER BY
                    x.`ST_AVG_ChangedAt` DESC,
                    x.`ST_AVG_PositedAt` DESC,
                    x.`ST_AVG_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_AVG_ID`,
                p.`ST_AVG_ST_ID`,
                p.`ST_AVG_ChangedAt`,
                p.`ST_AVG_UTL_ID`,
                a.`Metadata_ST_AVG`,
                a.`ST_AVG_Positor`,
                a.`ST_AVG_PositedAt`,
                a.`ST_AVG_Reliability`,
                a.`ST_AVG_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_AVG_Assertion` <> '?', p.`ST_AVG_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_AVG_Positor`, p.`ST_AVG_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Posit` p
            JOIN (
                SELECT
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`,
                    max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                    max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                    max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                    max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Annex`
                GROUP BY
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`
            ) a
            ON
                a.`ST_AVG_ID` = p.`ST_AVG_ID`
        ) x
        WHERE
            x.`ST_AVG_Assertion` = COALESCE('+', x.`ST_AVG_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_AVG_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_AVG_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`,
        any_value(y.`Metadata_ST_MIN`) AS `Metadata_ST_MIN`,
        any_value(y.`ST_MIN_ID`) AS `ST_MIN_ID`,
        any_value(y.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        any_value(y.`ST_MIN_Reliability`) AS `ST_MIN_Reliability`,
        any_value(y.`ST_MIN_Assertion`) AS `ST_MIN_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_MIN_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_MIN_Metadata_UTL`,
        any_value(y.`ST_MIN_UTL_ID`) AS `ST_MIN_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_MIN_Positor`, x.`ST_MIN_ST_ID`
                ORDER BY
                    x.`ST_MIN_PositedAt` DESC,
                    x.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) x
        WHERE
            x.`ST_MIN_Assertion` = COALESCE('+', x.`ST_MIN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_MIN_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`pST_Scen` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`,
        any_value(y.`Metadata_ST_NAM`) AS `Metadata_ST_NAM`,
        any_value(y.`ST_NAM_ID`) AS `ST_NAM_ID`,
        any_value(y.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        any_value(y.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        any_value(y.`ST_NAM_Reliability`) AS `ST_NAM_Reliability`,
        any_value(y.`ST_NAM_Assertion`) AS `ST_NAM_Assertion`,
        any_value(y.`ST_NAM_Scen_Namn`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_NAM_Positor`, x.`ST_NAM_ST_ID`
                ORDER BY
                    x.`ST_NAM_ChangedAt` DESC,
                    x.`ST_NAM_PositedAt` DESC,
                    x.`ST_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_NAM_ID`,
                p.`ST_NAM_ST_ID`,
                p.`ST_NAM_ChangedAt`,
                p.`ST_NAM_Scen_Namn`,
                a.`Metadata_ST_NAM`,
                a.`ST_NAM_Positor`,
                a.`ST_NAM_PositedAt`,
                a.`ST_NAM_Reliability`,
                a.`ST_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_NAM_Assertion` <> '?', p.`ST_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_NAM_Positor`, p.`ST_NAM_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Posit` p
            JOIN (
                SELECT
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`,
                    max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                    max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                    max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                    max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Annex`
                GROUP BY
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`
            ) a
            ON
                a.`ST_NAM_ID` = p.`ST_NAM_ID`
            WHERE
                p.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`ST_NAM_Assertion` = COALESCE('+', x.`ST_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`,
        any_value(y.`Metadata_ST_LOC`) AS `Metadata_ST_LOC`,
        any_value(y.`ST_LOC_ID`) AS `ST_LOC_ID`,
        any_value(y.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        any_value(y.`ST_LOC_Reliability`) AS `ST_LOC_Reliability`,
        any_value(y.`ST_LOC_Assertion`) AS `ST_LOC_Assertion`,
        any_value(y.`ST_LOC_Checksum`) AS `ST_LOC_Checksum`,
        any_value(y.`ST_LOC_Scen_Plats`) AS `ST_LOC_Scen_Plats`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_LOC_Positor`, x.`ST_LOC_ST_ID`
                ORDER BY
                    x.`ST_LOC_PositedAt` DESC,
                    x.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) x
        WHERE
            x.`ST_LOC_Assertion` = COALESCE('+', x.`ST_LOC_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`,
        any_value(y.`Metadata_ST_AVG`) AS `Metadata_ST_AVG`,
        any_value(y.`ST_AVG_ID`) AS `ST_AVG_ID`,
        any_value(y.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        any_value(y.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        any_value(y.`ST_AVG_Reliability`) AS `ST_AVG_Reliability`,
        any_value(y.`ST_AVG_Assertion`) AS `ST_AVG_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_AVG_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_AVG_Metadata_UTL`,
        any_value(y.`ST_AVG_UTL_ID`) AS `ST_AVG_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_AVG_Positor`, x.`ST_AVG_ST_ID`
                ORDER BY
                    x.`ST_AVG_ChangedAt` DESC,
                    x.`ST_AVG_PositedAt` DESC,
                    x.`ST_AVG_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_AVG_ID`,
                p.`ST_AVG_ST_ID`,
                p.`ST_AVG_ChangedAt`,
                p.`ST_AVG_UTL_ID`,
                a.`Metadata_ST_AVG`,
                a.`ST_AVG_Positor`,
                a.`ST_AVG_PositedAt`,
                a.`ST_AVG_Reliability`,
                a.`ST_AVG_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_AVG_Assertion` <> '?', p.`ST_AVG_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_AVG_Positor`, p.`ST_AVG_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Posit` p
            JOIN (
                SELECT
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`,
                    max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                    max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                    max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                    max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Annex`
                GROUP BY
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`
            ) a
            ON
                a.`ST_AVG_ID` = p.`ST_AVG_ID`
            WHERE
                p.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`ST_AVG_Assertion` = COALESCE('+', x.`ST_AVG_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_AVG_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_AVG_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`,
        any_value(y.`Metadata_ST_MIN`) AS `Metadata_ST_MIN`,
        any_value(y.`ST_MIN_ID`) AS `ST_MIN_ID`,
        any_value(y.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        any_value(y.`ST_MIN_Reliability`) AS `ST_MIN_Reliability`,
        any_value(y.`ST_MIN_Assertion`) AS `ST_MIN_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_MIN_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_MIN_Metadata_UTL`,
        any_value(y.`ST_MIN_UTL_ID`) AS `ST_MIN_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_MIN_Positor`, x.`ST_MIN_ST_ID`
                ORDER BY
                    x.`ST_MIN_PositedAt` DESC,
                    x.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) x
        WHERE
            x.`ST_MIN_Assertion` = COALESCE('+', x.`ST_MIN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_MIN_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`nST_Scen` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `MIN`.`ST_MIN_UTL_Utnyttjande`,
    `MIN`.`ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`,
        any_value(y.`Metadata_ST_NAM`) AS `Metadata_ST_NAM`,
        any_value(y.`ST_NAM_ID`) AS `ST_NAM_ID`,
        any_value(y.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        any_value(y.`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
        any_value(y.`ST_NAM_Reliability`) AS `ST_NAM_Reliability`,
        any_value(y.`ST_NAM_Assertion`) AS `ST_NAM_Assertion`,
        any_value(y.`ST_NAM_Scen_Namn`) AS `ST_NAM_Scen_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_NAM_Positor`, x.`ST_NAM_ST_ID`
                ORDER BY
                    x.`ST_NAM_ChangedAt` DESC,
                    x.`ST_NAM_PositedAt` DESC,
                    x.`ST_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_NAM_ID`,
                p.`ST_NAM_ST_ID`,
                p.`ST_NAM_ChangedAt`,
                p.`ST_NAM_Scen_Namn`,
                a.`Metadata_ST_NAM`,
                a.`ST_NAM_Positor`,
                a.`ST_NAM_PositedAt`,
                a.`ST_NAM_Reliability`,
                a.`ST_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_NAM_Assertion` <> '?', p.`ST_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_NAM_Positor`, p.`ST_NAM_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_NAM_Scen_Namn_Posit` p
            JOIN (
                SELECT
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`,
                    max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                    max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                    max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                    max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Annex`
                GROUP BY
                    `ST_NAM_ID`,
                    `ST_NAM_Positor`
            ) a
            ON
                a.`ST_NAM_ID` = p.`ST_NAM_ID`
            WHERE
                p.`ST_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`ST_NAM_Assertion` = COALESCE('+', x.`ST_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_NAM_ST_ID`,
        y.`ST_NAM_Positor`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`,
        any_value(y.`Metadata_ST_LOC`) AS `Metadata_ST_LOC`,
        any_value(y.`ST_LOC_ID`) AS `ST_LOC_ID`,
        any_value(y.`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
        any_value(y.`ST_LOC_Reliability`) AS `ST_LOC_Reliability`,
        any_value(y.`ST_LOC_Assertion`) AS `ST_LOC_Assertion`,
        any_value(y.`ST_LOC_Checksum`) AS `ST_LOC_Checksum`,
        any_value(y.`ST_LOC_Scen_Plats`) AS `ST_LOC_Scen_Plats`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_LOC_Positor`, x.`ST_LOC_ST_ID`
                ORDER BY
                    x.`ST_LOC_PositedAt` DESC,
                    x.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) x
        WHERE
            x.`ST_LOC_Assertion` = COALESCE('+', x.`ST_LOC_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_LOC_ST_ID`,
        y.`ST_LOC_Positor`
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`,
        any_value(y.`Metadata_ST_AVG`) AS `Metadata_ST_AVG`,
        any_value(y.`ST_AVG_ID`) AS `ST_AVG_ID`,
        any_value(y.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        any_value(y.`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
        any_value(y.`ST_AVG_Reliability`) AS `ST_AVG_Reliability`,
        any_value(y.`ST_AVG_Assertion`) AS `ST_AVG_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_AVG_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_AVG_Metadata_UTL`,
        any_value(y.`ST_AVG_UTL_ID`) AS `ST_AVG_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_AVG_Positor`, x.`ST_AVG_ST_ID`
                ORDER BY
                    x.`ST_AVG_ChangedAt` DESC,
                    x.`ST_AVG_PositedAt` DESC,
                    x.`ST_AVG_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_AVG_ID`,
                p.`ST_AVG_ST_ID`,
                p.`ST_AVG_ChangedAt`,
                p.`ST_AVG_UTL_ID`,
                a.`Metadata_ST_AVG`,
                a.`ST_AVG_Positor`,
                a.`ST_AVG_PositedAt`,
                a.`ST_AVG_Reliability`,
                a.`ST_AVG_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`ST_AVG_Assertion` <> '?', p.`ST_AVG_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`ST_AVG_Positor`, p.`ST_AVG_ST_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`ST_AVG_Scen_Medel_Posit` p
            JOIN (
                SELECT
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`,
                    max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                    max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                    max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                    max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Annex`
                GROUP BY
                    `ST_AVG_ID`,
                    `ST_AVG_Positor`
            ) a
            ON
                a.`ST_AVG_ID` = p.`ST_AVG_ID`
            WHERE
                p.`ST_AVG_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`ST_AVG_Assertion` = COALESCE('+', x.`ST_AVG_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`ST_AVG_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_AVG_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_AVG_ST_ID`,
        y.`ST_AVG_Positor`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`,
        any_value(y.`Metadata_ST_MIN`) AS `Metadata_ST_MIN`,
        any_value(y.`ST_MIN_ID`) AS `ST_MIN_ID`,
        any_value(y.`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
        any_value(y.`ST_MIN_Reliability`) AS `ST_MIN_Reliability`,
        any_value(y.`ST_MIN_Assertion`) AS `ST_MIN_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `ST_MIN_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `ST_MIN_Metadata_UTL`,
        any_value(y.`ST_MIN_UTL_ID`) AS `ST_MIN_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`ST_MIN_Positor`, x.`ST_MIN_ST_ID`
                ORDER BY
                    x.`ST_MIN_PositedAt` DESC,
                    x.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) x
        WHERE
            x.`ST_MIN_Assertion` = COALESCE('+', x.`ST_MIN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`ST_MIN_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`ST_MIN_ST_ID`,
        y.`ST_MIN_Positor`
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = positors.`Positor`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, for each positor:
-- the posit shown at each changing time is joined with the changing time until which it holds, when the next changing
-- time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `anchors`.`dST_Scen` AS
SELECT
    positors.`Positor`,
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ID`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_PositedAt`,
    `NAM`.`ST_NAM_Positor`,
    `NAM`.`ST_NAM_Reliability`,
    `NAM`.`ST_NAM_Assertion`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_ID`,
    `LOC`.`ST_LOC_PositedAt`,
    `LOC`.`ST_LOC_Positor`,
    `LOC`.`ST_LOC_Reliability`,
    `LOC`.`ST_LOC_Assertion`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ID`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_PositedAt`,
    `AVG`.`ST_AVG_Positor`,
    `AVG`.`ST_AVG_Reliability`,
    `AVG`.`ST_AVG_Assertion`,
    `kAVG`.`UTL_Utnyttjande` AS `ST_AVG_UTL_Utnyttjande`,
    `kAVG`.`Metadata_UTL` AS `ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `MIN`.`ST_MIN_ID`,
    `MIN`.`ST_MIN_PositedAt`,
    `MIN`.`ST_MIN_Positor`,
    `MIN`.`ST_MIN_Reliability`,
    `MIN`.`ST_MIN_Assertion`,
    `kMIN`.`UTL_Utnyttjande` AS `ST_MIN_UTL_Utnyttjande`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        h.`ST_NAM_Positor` AS `positor`,
        h.`ST_NAM_ST_ID` AS `ST_ID`,
        CAST(h.`ST_NAM_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'NAM' AS `mnemonic`
    FROM
        `attributes`.`ST_NAM_Scen_Namn` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%NAM%')
    AND
        h.`ST_NAM_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`ST_AVG_Positor` AS `positor`,
        h.`ST_AVG_ST_ID` AS `ST_ID`,
        CAST(h.`ST_AVG_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'AVG' AS `mnemonic`
    FROM
        `attributes`.`ST_AVG_Scen_Medel` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%AVG%')
    AND
        h.`ST_AVG_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) timepoints
ON
    timepoints.`positor` = positors.`Positor`
JOIN
    `anchors`.`ST_Scen` `ST`
ON
    `ST`.`ST_ID` = timepoints.`ST_ID`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`ST_NAM_ChangedAt`) OVER (
            PARTITION BY y.`ST_NAM_Positor`, y.`ST_NAM_ST_ID`
            ORDER BY y.`ST_NAM_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`ST_NAM_Positor`, r.`ST_NAM_ST_ID`, r.`ST_NAM_ChangedAt`
                    ORDER BY
                        IF(r.`ST_NAM_Assertion` = '+', 0, 1),
                        r.`ST_NAM_PositedAt` DESC,
                        r.`ST_NAM_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`ST_NAM_ID`,
                    p.`ST_NAM_ST_ID`,
                    p.`ST_NAM_ChangedAt`,
                    p.`ST_NAM_Scen_Namn`,
                    a.`Metadata_ST_NAM`,
                    a.`ST_NAM_Positor`,
                    a.`ST_NAM_PositedAt`,
                    a.`ST_NAM_Reliability`,
                    a.`ST_NAM_Assertion`
                FROM
                    `attributes`.`ST_NAM_Scen_Namn_Posit` p
                JOIN (
                    SELECT
                        `ST_NAM_ID`,
                        `ST_NAM_Positor`,
                        max(`ST_NAM_PositedAt`) AS `ST_NAM_PositedAt`,
                        max_by(`Metadata_ST_NAM`, `ST_NAM_PositedAt`) AS `Metadata_ST_NAM`,
                        max_by(`ST_NAM_Reliability`, `ST_NAM_PositedAt`) AS `ST_NAM_Reliability`,
                        max_by(`ST_NAM_Assertion`, `ST_NAM_PositedAt`) AS `ST_NAM_Assertion`
                    FROM
                        `attributes`.`ST_NAM_Scen_Namn_Annex`
                    GROUP BY
                        `ST_NAM_ID`,
                        `ST_NAM_Positor`
                ) a
                ON
                    a.`ST_NAM_ID` = p.`ST_NAM_ID`
            ) r
            WHERE
                r.`ST_NAM_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_Positor` = timepoints.`positor`
AND
    `NAM`.`ST_NAM_Assertion` = '+'
AND
    `NAM`.`ST_NAM_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `NAM`.`until` IS NULL
OR
    `NAM`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN (
    -- the positive posit shown for each anchor and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`ST_LOC_Positor`, r.`ST_LOC_ST_ID`
                ORDER BY
                    r.`ST_LOC_PositedAt` DESC,
                    r.`ST_LOC_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_LOC_ID`,
                p.`ST_LOC_ST_ID`,
                p.`ST_LOC_Checksum`,
                p.`ST_LOC_Scen_Plats`,
                a.`Metadata_ST_LOC`,
                a.`ST_LOC_Positor`,
                a.`ST_LOC_PositedAt`,
                a.`ST_LOC_Reliability`,
                a.`ST_LOC_Assertion`
            FROM
                `attributes`.`ST_LOC_Scen_Plats_Posit` p
            JOIN (
                SELECT
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`,
                    max(`ST_LOC_PositedAt`) AS `ST_LOC_PositedAt`,
                    max_by(`Metadata_ST_LOC`, `ST_LOC_PositedAt`) AS `Metadata_ST_LOC`,
                    max_by(`ST_LOC_Reliability`, `ST_LOC_PositedAt`) AS `ST_LOC_Reliability`,
                    max_by(`ST_LOC_Assertion`, `ST_LOC_PositedAt`) AS `ST_LOC_Assertion`
                FROM
                    `attributes`.`ST_LOC_Scen_Plats_Annex`
                GROUP BY
                    `ST_LOC_ID`,
                    `ST_LOC_Positor`
            ) a
            ON
                a.`ST_LOC_ID` = p.`ST_LOC_ID`
        ) r
        WHERE
            r.`ST_LOC_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
AND
    `LOC`.`ST_LOC_Positor` = timepoints.`positor`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`ST_AVG_ChangedAt`) OVER (
            PARTITION BY y.`ST_AVG_Positor`, y.`ST_AVG_ST_ID`
            ORDER BY y.`ST_AVG_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`ST_AVG_Positor`, r.`ST_AVG_ST_ID`, r.`ST_AVG_ChangedAt`
                    ORDER BY
                        IF(r.`ST_AVG_Assertion` = '+', 0, 1),
                        r.`ST_AVG_PositedAt` DESC,
                        r.`ST_AVG_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`ST_AVG_ID`,
                    p.`ST_AVG_ST_ID`,
                    p.`ST_AVG_ChangedAt`,
                    p.`ST_AVG_UTL_ID`,
                    a.`Metadata_ST_AVG`,
                    a.`ST_AVG_Positor`,
                    a.`ST_AVG_PositedAt`,
                    a.`ST_AVG_Reliability`,
                    a.`ST_AVG_Assertion`
                FROM
                    `attributes`.`ST_AVG_Scen_Medel_Posit` p
                JOIN (
                    SELECT
                        `ST_AVG_ID`,
                        `ST_AVG_Positor`,
                        max(`ST_AVG_PositedAt`) AS `ST_AVG_PositedAt`,
                        max_by(`Metadata_ST_AVG`, `ST_AVG_PositedAt`) AS `Metadata_ST_AVG`,
                        max_by(`ST_AVG_Reliability`, `ST_AVG_PositedAt`) AS `ST_AVG_Reliability`,
                        max_by(`ST_AVG_Assertion`, `ST_AVG_PositedAt`) AS `ST_AVG_Assertion`
                    FROM
                        `attributes`.`ST_AVG_Scen_Medel_Annex`
                    GROUP BY
                        `ST_AVG_ID`,
                        `ST_AVG_Positor`
                ) a
                ON
                    a.`ST_AVG_ID` = p.`ST_AVG_ID`
            ) r
            WHERE
                r.`ST_AVG_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_Positor` = timepoints.`positor`
AND
    `AVG`.`ST_AVG_Assertion` = '+'
AND
    `AVG`.`ST_AVG_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `AVG`.`until` IS NULL
OR
    `AVG`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kAVG`
ON
    `kAVG`.`UTL_ID` = `AVG`.`ST_AVG_UTL_ID`
LEFT JOIN (
    -- the positive posit shown for each anchor and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`ST_MIN_Positor`, r.`ST_MIN_ST_ID`
                ORDER BY
                    r.`ST_MIN_PositedAt` DESC,
                    r.`ST_MIN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`ST_MIN_ID`,
                p.`ST_MIN_ST_ID`,
                p.`ST_MIN_UTL_ID`,
                a.`Metadata_ST_MIN`,
                a.`ST_MIN_Positor`,
                a.`ST_MIN_PositedAt`,
                a.`ST_MIN_Reliability`,
                a.`ST_MIN_Assertion`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum_Posit` p
            JOIN (
                SELECT
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`,
                    max(`ST_MIN_PositedAt`) AS `ST_MIN_PositedAt`,
                    max_by(`Metadata_ST_MIN`, `ST_MIN_PositedAt`) AS `Metadata_ST_MIN`,
                    max_by(`ST_MIN_Reliability`, `ST_MIN_PositedAt`) AS `ST_MIN_Reliability`,
                    max_by(`ST_MIN_Assertion`, `ST_MIN_PositedAt`) AS `ST_MIN_Assertion`
                FROM
                    `attributes`.`ST_MIN_Scen_Minimum_Annex`
                GROUP BY
                    `ST_MIN_ID`,
                    `ST_MIN_Positor`
            ) a
            ON
                a.`ST_MIN_ID` = p.`ST_MIN_ID`
        ) r
        WHERE
            r.`ST_MIN_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
AND
    `MIN`.`ST_MIN_Positor` = timepoints.`positor`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`tAC_Skådespelare` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`,
        any_value(y.`Metadata_AC_NAM`) AS `Metadata_AC_NAM`,
        any_value(y.`AC_NAM_ID`) AS `AC_NAM_ID`,
        any_value(y.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        any_value(y.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        any_value(y.`AC_NAM_Reliability`) AS `AC_NAM_Reliability`,
        any_value(y.`AC_NAM_Assertion`) AS `AC_NAM_Assertion`,
        any_value(y.`AC_NAM_Skådespelare_Namn`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_NAM_Positor`, x.`AC_NAM_AC_ID`
                ORDER BY
                    x.`AC_NAM_ChangedAt` DESC,
                    x.`AC_NAM_PositedAt` DESC,
                    x.`AC_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_NAM_ID`,
                p.`AC_NAM_AC_ID`,
                p.`AC_NAM_ChangedAt`,
                p.`AC_NAM_Skådespelare_Namn`,
                a.`Metadata_AC_NAM`,
                a.`AC_NAM_Positor`,
                a.`AC_NAM_PositedAt`,
                a.`AC_NAM_Reliability`,
                a.`AC_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_NAM_Assertion` <> '?', p.`AC_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_NAM_Positor`, p.`AC_NAM_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
            JOIN (
                SELECT
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`,
                    max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                    max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                    max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                    max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                WHERE
                    `AC_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`
            ) a
            ON
                a.`AC_NAM_ID` = p.`AC_NAM_ID`
            WHERE
                p.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`AC_NAM_Assertion` = COALESCE(@assertion, x.`AC_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`AC_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`,
        any_value(y.`Metadata_AC_GEN`) AS `Metadata_AC_GEN`,
        any_value(y.`AC_GEN_ID`) AS `AC_GEN_ID`,
        any_value(y.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        any_value(y.`AC_GEN_Reliability`) AS `AC_GEN_Reliability`,
        any_value(y.`AC_GEN_Assertion`) AS `AC_GEN_Assertion`,
        any_value(k.`GEN_Checksum`) AS `AC_GEN_GEN_Checksum`,
        any_value(k.`GEN_Kön`) AS `AC_GEN_GEN_Kön`,
        any_value(k.`Metadata_GEN`) AS `AC_GEN_Metadata_GEN`,
        any_value(y.`AC_GEN_GEN_ID`) AS `AC_GEN_GEN_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_GEN_Positor`, x.`AC_GEN_AC_ID`
                ORDER BY
                    x.`AC_GEN_PositedAt` DESC,
                    x.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                WHERE
                    `AC_GEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) x
        WHERE
            x.`AC_GEN_Assertion` = COALESCE(@assertion, x.`AC_GEN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = y.`AC_GEN_GEN_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`,
        any_value(y.`Metadata_AC_PLV`) AS `Metadata_AC_PLV`,
        any_value(y.`AC_PLV_ID`) AS `AC_PLV_ID`,
        any_value(y.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        any_value(y.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        any_value(y.`AC_PLV_Reliability`) AS `AC_PLV_Reliability`,
        any_value(y.`AC_PLV_Assertion`) AS `AC_PLV_Assertion`,
        any_value(k.`PLV_Checksum`) AS `AC_PLV_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `AC_PLV_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `AC_PLV_Metadata_PLV`,
        any_value(y.`AC_PLV_PLV_ID`) AS `AC_PLV_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_PLV_Positor`, x.`AC_PLV_AC_ID`
                ORDER BY
                    x.`AC_PLV_ChangedAt` DESC,
                    x.`AC_PLV_PositedAt` DESC,
                    x.`AC_PLV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_PLV_ID`,
                p.`AC_PLV_AC_ID`,
                p.`AC_PLV_ChangedAt`,
                p.`AC_PLV_PLV_ID`,
                a.`Metadata_AC_PLV`,
                a.`AC_PLV_Positor`,
                a.`AC_PLV_PositedAt`,
                a.`AC_PLV_Reliability`,
                a.`AC_PLV_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_PLV_Assertion` <> '?', p.`AC_PLV_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_PLV_Positor`, p.`AC_PLV_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
            JOIN (
                SELECT
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`,
                    max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                    max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                    max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                    max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                WHERE
                    `AC_PLV_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`
            ) a
            ON
                a.`AC_PLV_ID` = p.`AC_PLV_ID`
            WHERE
                p.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`AC_PLV_Assertion` = COALESCE(@assertion, x.`AC_PLV_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`AC_PLV_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`AC_PLV_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = positors.`Positor`
WHERE
    positors.`Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `anchors`.`lAC_Skådespelare` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`,
        any_value(y.`Metadata_AC_NAM`) AS `Metadata_AC_NAM`,
        any_value(y.`AC_NAM_ID`) AS `AC_NAM_ID`,
        any_value(y.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        any_value(y.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        any_value(y.`AC_NAM_Reliability`) AS `AC_NAM_Reliability`,
        any_value(y.`AC_NAM_Assertion`) AS `AC_NAM_Assertion`,
        any_value(y.`AC_NAM_Skådespelare_Namn`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_NAM_Positor`, x.`AC_NAM_AC_ID`
                ORDER BY
                    x.`AC_NAM_ChangedAt` DESC,
                    x.`AC_NAM_PositedAt` DESC,
                    x.`AC_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_NAM_ID`,
                p.`AC_NAM_AC_ID`,
                p.`AC_NAM_ChangedAt`,
                p.`AC_NAM_Skådespelare_Namn`,
                a.`Metadata_AC_NAM`,
                a.`AC_NAM_Positor`,
                a.`AC_NAM_PositedAt`,
                a.`AC_NAM_Reliability`,
                a.`AC_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_NAM_Assertion` <> '?', p.`AC_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_NAM_Positor`, p.`AC_NAM_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
            JOIN (
                SELECT
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`,
                    max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                    max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                    max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                    max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                GROUP BY
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`
            ) a
            ON
                a.`AC_NAM_ID` = p.`AC_NAM_ID`
        ) x
        WHERE
            x.`AC_NAM_Assertion` = COALESCE('+', x.`AC_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`,
        any_value(y.`Metadata_AC_GEN`) AS `Metadata_AC_GEN`,
        any_value(y.`AC_GEN_ID`) AS `AC_GEN_ID`,
        any_value(y.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        any_value(y.`AC_GEN_Reliability`) AS `AC_GEN_Reliability`,
        any_value(y.`AC_GEN_Assertion`) AS `AC_GEN_Assertion`,
        any_value(k.`GEN_Checksum`) AS `AC_GEN_GEN_Checksum`,
        any_value(k.`GEN_Kön`) AS `AC_GEN_GEN_Kön`,
        any_value(k.`Metadata_GEN`) AS `AC_GEN_Metadata_GEN`,
        any_value(y.`AC_GEN_GEN_ID`) AS `AC_GEN_GEN_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_GEN_Positor`, x.`AC_GEN_AC_ID`
                ORDER BY
                    x.`AC_GEN_PositedAt` DESC,
                    x.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) x
        WHERE
            x.`AC_GEN_Assertion` = COALESCE('+', x.`AC_GEN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = y.`AC_GEN_GEN_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`,
        any_value(y.`Metadata_AC_PLV`) AS `Metadata_AC_PLV`,
        any_value(y.`AC_PLV_ID`) AS `AC_PLV_ID`,
        any_value(y.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        any_value(y.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        any_value(y.`AC_PLV_Reliability`) AS `AC_PLV_Reliability`,
        any_value(y.`AC_PLV_Assertion`) AS `AC_PLV_Assertion`,
        any_value(k.`PLV_Checksum`) AS `AC_PLV_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `AC_PLV_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `AC_PLV_Metadata_PLV`,
        any_value(y.`AC_PLV_PLV_ID`) AS `AC_PLV_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_PLV_Positor`, x.`AC_PLV_AC_ID`
                ORDER BY
                    x.`AC_PLV_ChangedAt` DESC,
                    x.`AC_PLV_PositedAt` DESC,
                    x.`AC_PLV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_PLV_ID`,
                p.`AC_PLV_AC_ID`,
                p.`AC_PLV_ChangedAt`,
                p.`AC_PLV_PLV_ID`,
                a.`Metadata_AC_PLV`,
                a.`AC_PLV_Positor`,
                a.`AC_PLV_PositedAt`,
                a.`AC_PLV_Reliability`,
                a.`AC_PLV_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_PLV_Assertion` <> '?', p.`AC_PLV_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_PLV_Positor`, p.`AC_PLV_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
            JOIN (
                SELECT
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`,
                    max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                    max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                    max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                    max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                GROUP BY
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`
            ) a
            ON
                a.`AC_PLV_ID` = p.`AC_PLV_ID`
        ) x
        WHERE
            x.`AC_PLV_Assertion` = COALESCE('+', x.`AC_PLV_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_PLV_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`AC_PLV_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`pAC_Skådespelare` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`,
        any_value(y.`Metadata_AC_NAM`) AS `Metadata_AC_NAM`,
        any_value(y.`AC_NAM_ID`) AS `AC_NAM_ID`,
        any_value(y.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        any_value(y.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        any_value(y.`AC_NAM_Reliability`) AS `AC_NAM_Reliability`,
        any_value(y.`AC_NAM_Assertion`) AS `AC_NAM_Assertion`,
        any_value(y.`AC_NAM_Skådespelare_Namn`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_NAM_Positor`, x.`AC_NAM_AC_ID`
                ORDER BY
                    x.`AC_NAM_ChangedAt` DESC,
                    x.`AC_NAM_PositedAt` DESC,
                    x.`AC_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_NAM_ID`,
                p.`AC_NAM_AC_ID`,
                p.`AC_NAM_ChangedAt`,
                p.`AC_NAM_Skådespelare_Namn`,
                a.`Metadata_AC_NAM`,
                a.`AC_NAM_Positor`,
                a.`AC_NAM_PositedAt`,
                a.`AC_NAM_Reliability`,
                a.`AC_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_NAM_Assertion` <> '?', p.`AC_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_NAM_Positor`, p.`AC_NAM_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
            JOIN (
                SELECT
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`,
                    max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                    max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                    max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                    max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                GROUP BY
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`
            ) a
            ON
                a.`AC_NAM_ID` = p.`AC_NAM_ID`
            WHERE
                p.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`AC_NAM_Assertion` = COALESCE('+', x.`AC_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`,
        any_value(y.`Metadata_AC_GEN`) AS `Metadata_AC_GEN`,
        any_value(y.`AC_GEN_ID`) AS `AC_GEN_ID`,
        any_value(y.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        any_value(y.`AC_GEN_Reliability`) AS `AC_GEN_Reliability`,
        any_value(y.`AC_GEN_Assertion`) AS `AC_GEN_Assertion`,
        any_value(k.`GEN_Checksum`) AS `AC_GEN_GEN_Checksum`,
        any_value(k.`GEN_Kön`) AS `AC_GEN_GEN_Kön`,
        any_value(k.`Metadata_GEN`) AS `AC_GEN_Metadata_GEN`,
        any_value(y.`AC_GEN_GEN_ID`) AS `AC_GEN_GEN_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_GEN_Positor`, x.`AC_GEN_AC_ID`
                ORDER BY
                    x.`AC_GEN_PositedAt` DESC,
                    x.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) x
        WHERE
            x.`AC_GEN_Assertion` = COALESCE('+', x.`AC_GEN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = y.`AC_GEN_GEN_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`,
        any_value(y.`Metadata_AC_PLV`) AS `Metadata_AC_PLV`,
        any_value(y.`AC_PLV_ID`) AS `AC_PLV_ID`,
        any_value(y.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        any_value(y.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        any_value(y.`AC_PLV_Reliability`) AS `AC_PLV_Reliability`,
        any_value(y.`AC_PLV_Assertion`) AS `AC_PLV_Assertion`,
        any_value(k.`PLV_Checksum`) AS `AC_PLV_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `AC_PLV_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `AC_PLV_Metadata_PLV`,
        any_value(y.`AC_PLV_PLV_ID`) AS `AC_PLV_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_PLV_Positor`, x.`AC_PLV_AC_ID`
                ORDER BY
                    x.`AC_PLV_ChangedAt` DESC,
                    x.`AC_PLV_PositedAt` DESC,
                    x.`AC_PLV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_PLV_ID`,
                p.`AC_PLV_AC_ID`,
                p.`AC_PLV_ChangedAt`,
                p.`AC_PLV_PLV_ID`,
                a.`Metadata_AC_PLV`,
                a.`AC_PLV_Positor`,
                a.`AC_PLV_PositedAt`,
                a.`AC_PLV_Reliability`,
                a.`AC_PLV_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_PLV_Assertion` <> '?', p.`AC_PLV_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_PLV_Positor`, p.`AC_PLV_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
            JOIN (
                SELECT
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`,
                    max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                    max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                    max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                    max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                GROUP BY
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`
            ) a
            ON
                a.`AC_PLV_ID` = p.`AC_PLV_ID`
            WHERE
                p.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`AC_PLV_Assertion` = COALESCE('+', x.`AC_PLV_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_PLV_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`AC_PLV_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`nAC_Skådespelare` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `GEN`.`AC_GEN_GEN_Checksum`,
    `GEN`.`AC_GEN_GEN_Kön`,
    `GEN`.`AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`,
        any_value(y.`Metadata_AC_NAM`) AS `Metadata_AC_NAM`,
        any_value(y.`AC_NAM_ID`) AS `AC_NAM_ID`,
        any_value(y.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        any_value(y.`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
        any_value(y.`AC_NAM_Reliability`) AS `AC_NAM_Reliability`,
        any_value(y.`AC_NAM_Assertion`) AS `AC_NAM_Assertion`,
        any_value(y.`AC_NAM_Skådespelare_Namn`) AS `AC_NAM_Skådespelare_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_NAM_Positor`, x.`AC_NAM_AC_ID`
                ORDER BY
                    x.`AC_NAM_ChangedAt` DESC,
                    x.`AC_NAM_PositedAt` DESC,
                    x.`AC_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_NAM_ID`,
                p.`AC_NAM_AC_ID`,
                p.`AC_NAM_ChangedAt`,
                p.`AC_NAM_Skådespelare_Namn`,
                a.`Metadata_AC_NAM`,
                a.`AC_NAM_Positor`,
                a.`AC_NAM_PositedAt`,
                a.`AC_NAM_Reliability`,
                a.`AC_NAM_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_NAM_Assertion` <> '?', p.`AC_NAM_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_NAM_Positor`, p.`AC_NAM_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
            JOIN (
                SELECT
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`,
                    max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                    max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                    max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                    max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                GROUP BY
                    `AC_NAM_ID`,
                    `AC_NAM_Positor`
            ) a
            ON
                a.`AC_NAM_ID` = p.`AC_NAM_ID`
            WHERE
                p.`AC_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`AC_NAM_Assertion` = COALESCE('+', x.`AC_NAM_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_NAM_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_NAM_AC_ID`,
        y.`AC_NAM_Positor`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`,
        any_value(y.`Metadata_AC_GEN`) AS `Metadata_AC_GEN`,
        any_value(y.`AC_GEN_ID`) AS `AC_GEN_ID`,
        any_value(y.`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
        any_value(y.`AC_GEN_Reliability`) AS `AC_GEN_Reliability`,
        any_value(y.`AC_GEN_Assertion`) AS `AC_GEN_Assertion`,
        any_value(k.`GEN_Checksum`) AS `AC_GEN_GEN_Checksum`,
        any_value(k.`GEN_Kön`) AS `AC_GEN_GEN_Kön`,
        any_value(k.`Metadata_GEN`) AS `AC_GEN_Metadata_GEN`,
        any_value(y.`AC_GEN_GEN_ID`) AS `AC_GEN_GEN_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_GEN_Positor`, x.`AC_GEN_AC_ID`
                ORDER BY
                    x.`AC_GEN_PositedAt` DESC,
                    x.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) x
        WHERE
            x.`AC_GEN_Assertion` = COALESCE('+', x.`AC_GEN_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`GEN_Kön` k
    ON
        k.`GEN_ID` = y.`AC_GEN_GEN_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_GEN_AC_ID`,
        y.`AC_GEN_Positor`
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`,
        any_value(y.`Metadata_AC_PLV`) AS `Metadata_AC_PLV`,
        any_value(y.`AC_PLV_ID`) AS `AC_PLV_ID`,
        any_value(y.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        any_value(y.`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
        any_value(y.`AC_PLV_Reliability`) AS `AC_PLV_Reliability`,
        any_value(y.`AC_PLV_Assertion`) AS `AC_PLV_Assertion`,
        any_value(k.`PLV_Checksum`) AS `AC_PLV_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `AC_PLV_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `AC_PLV_Metadata_PLV`,
        any_value(y.`AC_PLV_PLV_ID`) AS `AC_PLV_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`AC_PLV_Positor`, x.`AC_PLV_AC_ID`
                ORDER BY
                    x.`AC_PLV_ChangedAt` DESC,
                    x.`AC_PLV_PositedAt` DESC,
                    x.`AC_PLV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_PLV_ID`,
                p.`AC_PLV_AC_ID`,
                p.`AC_PLV_ChangedAt`,
                p.`AC_PLV_PLV_ID`,
                a.`Metadata_AC_PLV`,
                a.`AC_PLV_Positor`,
                a.`AC_PLV_PositedAt`,
                a.`AC_PLV_Reliability`,
                a.`AC_PLV_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`AC_PLV_Assertion` <> '?', p.`AC_PLV_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`AC_PLV_Positor`, p.`AC_PLV_AC_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
            JOIN (
                SELECT
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`,
                    max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                    max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                    max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                    max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                GROUP BY
                    `AC_PLV_ID`,
                    `AC_PLV_Positor`
            ) a
            ON
                a.`AC_PLV_ID` = p.`AC_PLV_ID`
            WHERE
                p.`AC_PLV_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`AC_PLV_Assertion` = COALESCE('+', x.`AC_PLV_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`AC_PLV_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`AC_PLV_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`AC_PLV_AC_ID`,
        y.`AC_PLV_Positor`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = positors.`Positor`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, for each positor:
-- the posit shown at each changing time is joined with the changing time until which it holds, when the next changing
-- time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `anchors`.`dAC_Skådespelare` AS
SELECT
    positors.`Positor`,
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ID`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_PositedAt`,
    `NAM`.`AC_NAM_Positor`,
    `NAM`.`AC_NAM_Reliability`,
    `NAM`.`AC_NAM_Assertion`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `GEN`.`AC_GEN_ID`,
    `GEN`.`AC_GEN_PositedAt`,
    `GEN`.`AC_GEN_Positor`,
    `GEN`.`AC_GEN_Reliability`,
    `GEN`.`AC_GEN_Assertion`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Kön` AS `AC_GEN_GEN_Kön`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ID`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PositedAt`,
    `PLV`.`AC_PLV_Positor`,
    `PLV`.`AC_PLV_Reliability`,
    `PLV`.`AC_PLV_Assertion`,
    `kPLV`.`PLV_Checksum` AS `AC_PLV_PLV_Checksum`,
    `kPLV`.`PLV_Yrkesnivå` AS `AC_PLV_PLV_Yrkesnivå`,
    `kPLV`.`Metadata_PLV` AS `AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        h.`AC_NAM_Positor` AS `positor`,
        h.`AC_NAM_AC_ID` AS `AC_ID`,
        CAST(h.`AC_NAM_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'NAM' AS `mnemonic`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%NAM%')
    AND
        h.`AC_NAM_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`AC_PLV_Positor` AS `positor`,
        h.`AC_PLV_AC_ID` AS `AC_ID`,
        CAST(h.`AC_PLV_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'PLV' AS `mnemonic`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%PLV%')
    AND
        h.`AC_PLV_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) timepoints
ON
    timepoints.`positor` = positors.`Positor`
JOIN
    `anchors`.`AC_Skådespelare` `AC`
ON
    `AC`.`AC_ID` = timepoints.`AC_ID`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`AC_NAM_ChangedAt`) OVER (
            PARTITION BY y.`AC_NAM_Positor`, y.`AC_NAM_AC_ID`
            ORDER BY y.`AC_NAM_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`AC_NAM_Positor`, r.`AC_NAM_AC_ID`, r.`AC_NAM_ChangedAt`
                    ORDER BY
                        IF(r.`AC_NAM_Assertion` = '+', 0, 1),
                        r.`AC_NAM_PositedAt` DESC,
                        r.`AC_NAM_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`AC_NAM_ID`,
                    p.`AC_NAM_AC_ID`,
                    p.`AC_NAM_ChangedAt`,
                    p.`AC_NAM_Skådespelare_Namn`,
                    a.`Metadata_AC_NAM`,
                    a.`AC_NAM_Positor`,
                    a.`AC_NAM_PositedAt`,
                    a.`AC_NAM_Reliability`,
                    a.`AC_NAM_Assertion`
                FROM
                    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
                JOIN (
                    SELECT
                        `AC_NAM_ID`,
                        `AC_NAM_Positor`,
                        max(`AC_NAM_PositedAt`) AS `AC_NAM_PositedAt`,
                        max_by(`Metadata_AC_NAM`, `AC_NAM_PositedAt`) AS `Metadata_AC_NAM`,
                        max_by(`AC_NAM_Reliability`, `AC_NAM_PositedAt`) AS `AC_NAM_Reliability`,
                        max_by(`AC_NAM_Assertion`, `AC_NAM_PositedAt`) AS `AC_NAM_Assertion`
                    FROM
                        `attributes`.`AC_NAM_Skådespelare_Namn_Annex`
                    GROUP BY
                        `AC_NAM_ID`,
                        `AC_NAM_Positor`
                ) a
                ON
                    a.`AC_NAM_ID` = p.`AC_NAM_ID`
            ) r
            WHERE
                r.`AC_NAM_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_Positor` = timepoints.`positor`
AND
    `NAM`.`AC_NAM_Assertion` = '+'
AND
    `NAM`.`AC_NAM_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `NAM`.`until` IS NULL
OR
    `NAM`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN (
    -- the positive posit shown for each anchor and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`AC_GEN_Positor`, r.`AC_GEN_AC_ID`
                ORDER BY
                    r.`AC_GEN_PositedAt` DESC,
                    r.`AC_GEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`AC_GEN_ID`,
                p.`AC_GEN_AC_ID`,
                p.`AC_GEN_GEN_ID`,
                a.`Metadata_AC_GEN`,
                a.`AC_GEN_Positor`,
                a.`AC_GEN_PositedAt`,
                a.`AC_GEN_Reliability`,
                a.`AC_GEN_Assertion`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
            JOIN (
                SELECT
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`,
                    max(`AC_GEN_PositedAt`) AS `AC_GEN_PositedAt`,
                    max_by(`Metadata_AC_GEN`, `AC_GEN_PositedAt`) AS `Metadata_AC_GEN`,
                    max_by(`AC_GEN_Reliability`, `AC_GEN_PositedAt`) AS `AC_GEN_Reliability`,
                    max_by(`AC_GEN_Assertion`, `AC_GEN_PositedAt`) AS `AC_GEN_Assertion`
                FROM
                    `attributes`.`AC_GEN_Skådespelare_Kön_Annex`
                GROUP BY
                    `AC_GEN_ID`,
                    `AC_GEN_Positor`
            ) a
            ON
                a.`AC_GEN_ID` = p.`AC_GEN_ID`
        ) r
        WHERE
            r.`AC_GEN_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
AND
    `GEN`.`AC_GEN_Positor` = timepoints.`positor`
LEFT JOIN
    `knots`.`GEN_Kön` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`AC_PLV_ChangedAt`) OVER (
            PARTITION BY y.`AC_PLV_Positor`, y.`AC_PLV_AC_ID`
            ORDER BY y.`AC_PLV_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`AC_PLV_Positor`, r.`AC_PLV_AC_ID`, r.`AC_PLV_ChangedAt`
                    ORDER BY
                        IF(r.`AC_PLV_Assertion` = '+', 0, 1),
                        r.`AC_PLV_PositedAt` DESC,
                        r.`AC_PLV_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`AC_PLV_ID`,
                    p.`AC_PLV_AC_ID`,
                    p.`AC_PLV_ChangedAt`,
                    p.`AC_PLV_PLV_ID`,
                    a.`Metadata_AC_PLV`,
                    a.`AC_PLV_Positor`,
                    a.`AC_PLV_PositedAt`,
                    a.`AC_PLV_Reliability`,
                    a.`AC_PLV_Assertion`
                FROM
                    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
                JOIN (
                    SELECT
                        `AC_PLV_ID`,
                        `AC_PLV_Positor`,
                        max(`AC_PLV_PositedAt`) AS `AC_PLV_PositedAt`,
                        max_by(`Metadata_AC_PLV`, `AC_PLV_PositedAt`) AS `Metadata_AC_PLV`,
                        max_by(`AC_PLV_Reliability`, `AC_PLV_PositedAt`) AS `AC_PLV_Reliability`,
                        max_by(`AC_PLV_Assertion`, `AC_PLV_PositedAt`) AS `AC_PLV_Assertion`
                    FROM
                        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex`
                    GROUP BY
                        `AC_PLV_ID`,
                        `AC_PLV_Positor`
                ) a
                ON
                    a.`AC_PLV_ID` = p.`AC_PLV_ID`
            ) r
            WHERE
                r.`AC_PLV_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_Positor` = timepoints.`positor`
AND
    `PLV`.`AC_PLV_Assertion` = '+'
AND
    `PLV`.`AC_PLV_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `PLV`.`until` IS NULL
OR
    `PLV`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` `kPLV`
ON
    `kPLV`.`PLV_ID` = `PLV`.`AC_PLV_PLV_ID`
;
CREATE OR REPLACE VIEW `anchors`.`tPR_Föreställning` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`,
        any_value(y.`Metadata_PR_NAM`) AS `Metadata_PR_NAM`,
        any_value(y.`PR_NAM_ID`) AS `PR_NAM_ID`,
        any_value(y.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        any_value(y.`PR_NAM_Reliability`) AS `PR_NAM_Reliability`,
        any_value(y.`PR_NAM_Assertion`) AS `PR_NAM_Assertion`,
        any_value(y.`PR_NAM_Föreställning_Namn`) AS `PR_NAM_Föreställning_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_NAM_Positor`, x.`PR_NAM_PR_ID`
                ORDER BY
                    x.`PR_NAM_PositedAt` DESC,
                    x.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                WHERE
                    `PR_NAM_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) x
        WHERE
            x.`PR_NAM_Assertion` = COALESCE(@assertion, x.`PR_NAM_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`,
        any_value(y.`Metadata_PR_LEN`) AS `Metadata_PR_LEN`,
        any_value(y.`PR_LEN_ID`) AS `PR_LEN_ID`,
        any_value(y.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        any_value(y.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        any_value(y.`PR_LEN_Reliability`) AS `PR_LEN_Reliability`,
        any_value(y.`PR_LEN_Assertion`) AS `PR_LEN_Assertion`,
        any_value(y.`PR_LEN_Föreställning_Längd`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_LEN_Positor`, x.`PR_LEN_PR_ID`
                ORDER BY
                    x.`PR_LEN_ChangedAt` DESC,
                    x.`PR_LEN_PositedAt` DESC,
                    x.`PR_LEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_LEN_ID`,
                p.`PR_LEN_PR_ID`,
                p.`PR_LEN_ChangedAt`,
                p.`PR_LEN_Föreställning_Längd`,
                a.`Metadata_PR_LEN`,
                a.`PR_LEN_Positor`,
                a.`PR_LEN_PositedAt`,
                a.`PR_LEN_Reliability`,
                a.`PR_LEN_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`PR_LEN_Assertion` <> '?', p.`PR_LEN_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`PR_LEN_Positor`, p.`PR_LEN_PR_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
            JOIN (
                SELECT
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`,
                    max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                    max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                    max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                    max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                WHERE
                    `PR_LEN_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`
            ) a
            ON
                a.`PR_LEN_ID` = p.`PR_LEN_ID`
            WHERE
                p.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`PR_LEN_Assertion` = COALESCE(@assertion, x.`PR_LEN_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`PR_LEN_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = positors.`Positor`
WHERE
    positors.`Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `anchors`.`lPR_Föreställning` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`,
        any_value(y.`Metadata_PR_NAM`) AS `Metadata_PR_NAM`,
        any_value(y.`PR_NAM_ID`) AS `PR_NAM_ID`,
        any_value(y.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        any_value(y.`PR_NAM_Reliability`) AS `PR_NAM_Reliability`,
        any_value(y.`PR_NAM_Assertion`) AS `PR_NAM_Assertion`,
        any_value(y.`PR_NAM_Föreställning_Namn`) AS `PR_NAM_Föreställning_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_NAM_Positor`, x.`PR_NAM_PR_ID`
                ORDER BY
                    x.`PR_NAM_PositedAt` DESC,
                    x.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) x
        WHERE
            x.`PR_NAM_Assertion` = COALESCE('+', x.`PR_NAM_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`,
        any_value(y.`Metadata_PR_LEN`) AS `Metadata_PR_LEN`,
        any_value(y.`PR_LEN_ID`) AS `PR_LEN_ID`,
        any_value(y.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        any_value(y.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        any_value(y.`PR_LEN_Reliability`) AS `PR_LEN_Reliability`,
        any_value(y.`PR_LEN_Assertion`) AS `PR_LEN_Assertion`,
        any_value(y.`PR_LEN_Föreställning_Längd`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_LEN_Positor`, x.`PR_LEN_PR_ID`
                ORDER BY
                    x.`PR_LEN_ChangedAt` DESC,
                    x.`PR_LEN_PositedAt` DESC,
                    x.`PR_LEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_LEN_ID`,
                p.`PR_LEN_PR_ID`,
                p.`PR_LEN_ChangedAt`,
                p.`PR_LEN_Föreställning_Längd`,
                a.`Metadata_PR_LEN`,
                a.`PR_LEN_Positor`,
                a.`PR_LEN_PositedAt`,
                a.`PR_LEN_Reliability`,
                a.`PR_LEN_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`PR_LEN_Assertion` <> '?', p.`PR_LEN_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`PR_LEN_Positor`, p.`PR_LEN_PR_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
            JOIN (
                SELECT
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`,
                    max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                    max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                    max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                    max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                GROUP BY
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`
            ) a
            ON
                a.`PR_LEN_ID` = p.`PR_LEN_ID`
        ) x
        WHERE
            x.`PR_LEN_Assertion` = COALESCE('+', x.`PR_LEN_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`PR_LEN_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`pPR_Föreställning` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`,
        any_value(y.`Metadata_PR_NAM`) AS `Metadata_PR_NAM`,
        any_value(y.`PR_NAM_ID`) AS `PR_NAM_ID`,
        any_value(y.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        any_value(y.`PR_NAM_Reliability`) AS `PR_NAM_Reliability`,
        any_value(y.`PR_NAM_Assertion`) AS `PR_NAM_Assertion`,
        any_value(y.`PR_NAM_Föreställning_Namn`) AS `PR_NAM_Föreställning_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_NAM_Positor`, x.`PR_NAM_PR_ID`
                ORDER BY
                    x.`PR_NAM_PositedAt` DESC,
                    x.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) x
        WHERE
            x.`PR_NAM_Assertion` = COALESCE('+', x.`PR_NAM_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`,
        any_value(y.`Metadata_PR_LEN`) AS `Metadata_PR_LEN`,
        any_value(y.`PR_LEN_ID`) AS `PR_LEN_ID`,
        any_value(y.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        any_value(y.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        any_value(y.`PR_LEN_Reliability`) AS `PR_LEN_Reliability`,
        any_value(y.`PR_LEN_Assertion`) AS `PR_LEN_Assertion`,
        any_value(y.`PR_LEN_Föreställning_Längd`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_LEN_Positor`, x.`PR_LEN_PR_ID`
                ORDER BY
                    x.`PR_LEN_ChangedAt` DESC,
                    x.`PR_LEN_PositedAt` DESC,
                    x.`PR_LEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_LEN_ID`,
                p.`PR_LEN_PR_ID`,
                p.`PR_LEN_ChangedAt`,
                p.`PR_LEN_Föreställning_Längd`,
                a.`Metadata_PR_LEN`,
                a.`PR_LEN_Positor`,
                a.`PR_LEN_PositedAt`,
                a.`PR_LEN_Reliability`,
                a.`PR_LEN_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`PR_LEN_Assertion` <> '?', p.`PR_LEN_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`PR_LEN_Positor`, p.`PR_LEN_PR_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
            JOIN (
                SELECT
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`,
                    max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                    max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                    max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                    max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                GROUP BY
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`
            ) a
            ON
                a.`PR_LEN_ID` = p.`PR_LEN_ID`
            WHERE
                p.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`PR_LEN_Assertion` = COALESCE('+', x.`PR_LEN_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`PR_LEN_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `anchors`.`nPR_Föreställning` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`,
        any_value(y.`Metadata_PR_NAM`) AS `Metadata_PR_NAM`,
        any_value(y.`PR_NAM_ID`) AS `PR_NAM_ID`,
        any_value(y.`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
        any_value(y.`PR_NAM_Reliability`) AS `PR_NAM_Reliability`,
        any_value(y.`PR_NAM_Assertion`) AS `PR_NAM_Assertion`,
        any_value(y.`PR_NAM_Föreställning_Namn`) AS `PR_NAM_Föreställning_Namn`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_NAM_Positor`, x.`PR_NAM_PR_ID`
                ORDER BY
                    x.`PR_NAM_PositedAt` DESC,
                    x.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) x
        WHERE
            x.`PR_NAM_Assertion` = COALESCE('+', x.`PR_NAM_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_NAM_PR_ID`,
        y.`PR_NAM_Positor`
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each anchor and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`,
        any_value(y.`Metadata_PR_LEN`) AS `Metadata_PR_LEN`,
        any_value(y.`PR_LEN_ID`) AS `PR_LEN_ID`,
        any_value(y.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        any_value(y.`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
        any_value(y.`PR_LEN_Reliability`) AS `PR_LEN_Reliability`,
        any_value(y.`PR_LEN_Assertion`) AS `PR_LEN_Assertion`,
        any_value(y.`PR_LEN_Föreställning_Längd`) AS `PR_LEN_Föreställning_Längd`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`PR_LEN_Positor`, x.`PR_LEN_PR_ID`
                ORDER BY
                    x.`PR_LEN_ChangedAt` DESC,
                    x.`PR_LEN_PositedAt` DESC,
                    x.`PR_LEN_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_LEN_ID`,
                p.`PR_LEN_PR_ID`,
                p.`PR_LEN_ChangedAt`,
                p.`PR_LEN_Föreställning_Längd`,
                a.`Metadata_PR_LEN`,
                a.`PR_LEN_Positor`,
                a.`PR_LEN_PositedAt`,
                a.`PR_LEN_Reliability`,
                a.`PR_LEN_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`PR_LEN_Assertion` <> '?', p.`PR_LEN_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`PR_LEN_Positor`, p.`PR_LEN_PR_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
            JOIN (
                SELECT
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`,
                    max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                    max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                    max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                    max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                GROUP BY
                    `PR_LEN_ID`,
                    `PR_LEN_Positor`
            ) a
            ON
                a.`PR_LEN_ID` = p.`PR_LEN_ID`
            WHERE
                p.`PR_LEN_ChangedAt` <= CAST(utc_timestamp() AS date)
        ) x
        WHERE
            x.`PR_LEN_Assertion` = COALESCE('+', x.`PR_LEN_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`PR_LEN_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`PR_LEN_PR_ID`,
        y.`PR_LEN_Positor`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = positors.`Positor`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, for each positor:
-- the posit shown at each changing time is joined with the changing time until which it holds, when the next changing
-- time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `anchors`.`dPR_Föreställning` AS
SELECT
    positors.`Positor`,
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_ID`,
    `NAM`.`PR_NAM_PositedAt`,
    `NAM`.`PR_NAM_Positor`,
    `NAM`.`PR_NAM_Reliability`,
    `NAM`.`PR_NAM_Assertion`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ID`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_PositedAt`,
    `LEN`.`PR_LEN_Positor`,
    `LEN`.`PR_LEN_Reliability`,
    `LEN`.`PR_LEN_Assertion`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        h.`PR_LEN_Positor` AS `positor`,
        h.`PR_LEN_PR_ID` AS `PR_ID`,
        CAST(h.`PR_LEN_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'LEN' AS `mnemonic`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%LEN%')
    AND
        h.`PR_LEN_ChangedAt` BETWEEN CAST(@intervalStart AS date) AND CAST(@intervalEnd AS date)
) timepoints
ON
    timepoints.`positor` = positors.`Positor`
JOIN
    `anchors`.`PR_Föreställning` `PR`
ON
    `PR`.`PR_ID` = timepoints.`PR_ID`
LEFT JOIN (
    -- the positive posit shown for each anchor and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`PR_NAM_Positor`, r.`PR_NAM_PR_ID`
                ORDER BY
                    r.`PR_NAM_PositedAt` DESC,
                    r.`PR_NAM_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`PR_NAM_ID`,
                p.`PR_NAM_PR_ID`,
                p.`PR_NAM_Föreställning_Namn`,
                a.`Metadata_PR_NAM`,
                a.`PR_NAM_Positor`,
                a.`PR_NAM_PositedAt`,
                a.`PR_NAM_Reliability`,
                a.`PR_NAM_Assertion`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
            JOIN (
                SELECT
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`,
                    max(`PR_NAM_PositedAt`) AS `PR_NAM_PositedAt`,
                    max_by(`Metadata_PR_NAM`, `PR_NAM_PositedAt`) AS `Metadata_PR_NAM`,
                    max_by(`PR_NAM_Reliability`, `PR_NAM_PositedAt`) AS `PR_NAM_Reliability`,
                    max_by(`PR_NAM_Assertion`, `PR_NAM_PositedAt`) AS `PR_NAM_Assertion`
                FROM
                    `attributes`.`PR_NAM_Föreställning_Namn_Annex`
                GROUP BY
                    `PR_NAM_ID`,
                    `PR_NAM_Positor`
            ) a
            ON
                a.`PR_NAM_ID` = p.`PR_NAM_ID`
        ) r
        WHERE
            r.`PR_NAM_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
AND
    `NAM`.`PR_NAM_Positor` = timepoints.`positor`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`PR_LEN_ChangedAt`) OVER (
            PARTITION BY y.`PR_LEN_Positor`, y.`PR_LEN_PR_ID`
            ORDER BY y.`PR_LEN_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`PR_LEN_Positor`, r.`PR_LEN_PR_ID`, r.`PR_LEN_ChangedAt`
                    ORDER BY
                        IF(r.`PR_LEN_Assertion` = '+', 0, 1),
                        r.`PR_LEN_PositedAt` DESC,
                        r.`PR_LEN_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`PR_LEN_ID`,
                    p.`PR_LEN_PR_ID`,
                    p.`PR_LEN_ChangedAt`,
                    p.`PR_LEN_Föreställning_Längd`,
                    a.`Metadata_PR_LEN`,
                    a.`PR_LEN_Positor`,
                    a.`PR_LEN_PositedAt`,
                    a.`PR_LEN_Reliability`,
                    a.`PR_LEN_Assertion`
                FROM
                    `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
                JOIN (
                    SELECT
                        `PR_LEN_ID`,
                        `PR_LEN_Positor`,
                        max(`PR_LEN_PositedAt`) AS `PR_LEN_PositedAt`,
                        max_by(`Metadata_PR_LEN`, `PR_LEN_PositedAt`) AS `Metadata_PR_LEN`,
                        max_by(`PR_LEN_Reliability`, `PR_LEN_PositedAt`) AS `PR_LEN_Reliability`,
                        max_by(`PR_LEN_Assertion`, `PR_LEN_PositedAt`) AS `PR_LEN_Assertion`
                    FROM
                        `attributes`.`PR_LEN_Föreställning_Längd_Annex`
                    GROUP BY
                        `PR_LEN_ID`,
                        `PR_LEN_Positor`
                ) a
                ON
                    a.`PR_LEN_ID` = p.`PR_LEN_ID`
            ) r
            WHERE
                r.`PR_LEN_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
AND
    `LEN`.`PR_LEN_Positor` = timepoints.`positor`
AND
    `LEN`.`PR_LEN_Assertion` = '+'
AND
    `LEN`.`PR_LEN_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS date)
AND (
    `LEN`.`until` IS NULL
OR
    `LEN`.`until` > CAST(timepoints.`inspectedTimepoint` AS date)
)
;
-- NEXUS TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Concurrent-reliance-temporal nexus perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and
-- difference (d), all views. They are made as the anchor perspectives are, and read the same variables: @positor,
-- @changingTimepoint, @positingTimepoint and @assertion, and @intervalStart, @intervalEnd and @selection. The posit of an
-- attribute is found with windows and a GROUP BY, so that a query that does not use the attribute does not read it.
--
CREATE OR REPLACE VIEW `nexuses`.`tEV_Händelse` AS
SELECT
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Reliability`) AS `EV_DAT_Reliability`,
        any_value(y.`EV_DAT_Assertion`) AS `EV_DAT_Assertion`,
        any_value(y.`EV_DAT_Händelse_Datum`) AS `EV_DAT_Händelse_Datum`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Positor`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
                WHERE
                    `EV_DAT_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Assertion` = COALESCE(@assertion, x.`EV_DAT_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Reliability`) AS `EV_AUD_Reliability`,
        any_value(y.`EV_AUD_Assertion`) AS `EV_AUD_Assertion`,
        any_value(y.`EV_AUD_Händelse_Publik`) AS `EV_AUD_Händelse_Publik`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Positor`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
                WHERE
                    `EV_AUD_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Assertion` = COALESCE(@assertion, x.`EV_AUD_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Reliability`) AS `EV_REV_Reliability`,
        any_value(y.`EV_REV_Assertion`) AS `EV_REV_Assertion`,
        any_value(y.`EV_REV_Händelse_Intäkt`) AS `EV_REV_Händelse_Intäkt`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Positor`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
                WHERE
                    `EV_REV_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Assertion` = COALESCE(@assertion, x.`EV_REV_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Reliability`) AS `EV_STA_Reliability`,
        any_value(y.`EV_STA_Assertion`) AS `EV_STA_Assertion`,
        any_value(y.`EV_STA_Händelse_Status`) AS `EV_STA_Händelse_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Positor`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Händelse_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Positor`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Reliability`,
                a.`EV_STA_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Assertion` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Positor`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Posit` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Positor`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                    max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Annex`
                WHERE
                    `EV_STA_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Positor`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
            WHERE
                p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`EV_STA_Assertion` = COALESCE(@assertion, x.`EV_STA_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`EV_STA_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Reliability`) AS `EV_UTL_Reliability`,
        any_value(y.`EV_UTL_Assertion`) AS `EV_UTL_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `EV_UTL_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Positor`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                WHERE
                    `EV_UTL_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Assertion` = COALESCE(@assertion, x.`EV_UTL_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Reliability`) AS `EV_LVL_Reliability`,
        any_value(y.`EV_LVL_Assertion`) AS `EV_LVL_Assertion`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `EV_LVL_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Positor`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Positor`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Reliability`,
                a.`EV_LVL_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Assertion` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Positor`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Posit` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                    max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Annex`
                WHERE
                    `EV_LVL_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
            WHERE
                p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`EV_LVL_Assertion` = COALESCE(@assertion, x.`EV_LVL_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE(@assertion, '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = positors.`Positor`
WHERE
    positors.`Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `nexuses`.`lEV_Händelse` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Reliability`) AS `EV_DAT_Reliability`,
        any_value(y.`EV_DAT_Assertion`) AS `EV_DAT_Assertion`,
        any_value(y.`EV_DAT_Händelse_Datum`) AS `EV_DAT_Händelse_Datum`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Positor`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Assertion` = COALESCE('+', x.`EV_DAT_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Reliability`) AS `EV_AUD_Reliability`,
        any_value(y.`EV_AUD_Assertion`) AS `EV_AUD_Assertion`,
        any_value(y.`EV_AUD_Händelse_Publik`) AS `EV_AUD_Händelse_Publik`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Positor`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Assertion` = COALESCE('+', x.`EV_AUD_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Reliability`) AS `EV_REV_Reliability`,
        any_value(y.`EV_REV_Assertion`) AS `EV_REV_Assertion`,
        any_value(y.`EV_REV_Händelse_Intäkt`) AS `EV_REV_Händelse_Intäkt`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Positor`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Assertion` = COALESCE('+', x.`EV_REV_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Reliability`) AS `EV_STA_Reliability`,
        any_value(y.`EV_STA_Assertion`) AS `EV_STA_Assertion`,
        any_value(y.`EV_STA_Händelse_Status`) AS `EV_STA_Händelse_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Positor`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Händelse_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Positor`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Reliability`,
                a.`EV_STA_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Assertion` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Positor`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Posit` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Positor`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                    max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Annex`
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Positor`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
        ) x
        WHERE
            x.`EV_STA_Assertion` = COALESCE('+', x.`EV_STA_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_STA_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Reliability`) AS `EV_UTL_Reliability`,
        any_value(y.`EV_UTL_Assertion`) AS `EV_UTL_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `EV_UTL_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Positor`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Assertion` = COALESCE('+', x.`EV_UTL_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Reliability`) AS `EV_LVL_Reliability`,
        any_value(y.`EV_LVL_Assertion`) AS `EV_LVL_Assertion`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `EV_LVL_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Positor`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Positor`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Reliability`,
                a.`EV_LVL_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Assertion` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Positor`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Posit` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                    max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Annex`
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
        ) x
        WHERE
            x.`EV_LVL_Assertion` = COALESCE('+', x.`EV_LVL_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `nexuses`.`pEV_Händelse` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Reliability`) AS `EV_DAT_Reliability`,
        any_value(y.`EV_DAT_Assertion`) AS `EV_DAT_Assertion`,
        any_value(y.`EV_DAT_Händelse_Datum`) AS `EV_DAT_Händelse_Datum`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Positor`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Assertion` = COALESCE('+', x.`EV_DAT_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Reliability`) AS `EV_AUD_Reliability`,
        any_value(y.`EV_AUD_Assertion`) AS `EV_AUD_Assertion`,
        any_value(y.`EV_AUD_Händelse_Publik`) AS `EV_AUD_Händelse_Publik`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Positor`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Assertion` = COALESCE('+', x.`EV_AUD_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Reliability`) AS `EV_REV_Reliability`,
        any_value(y.`EV_REV_Assertion`) AS `EV_REV_Assertion`,
        any_value(y.`EV_REV_Händelse_Intäkt`) AS `EV_REV_Händelse_Intäkt`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Positor`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Assertion` = COALESCE('+', x.`EV_REV_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Reliability`) AS `EV_STA_Reliability`,
        any_value(y.`EV_STA_Assertion`) AS `EV_STA_Assertion`,
        any_value(y.`EV_STA_Händelse_Status`) AS `EV_STA_Händelse_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Positor`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Händelse_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Positor`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Reliability`,
                a.`EV_STA_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Assertion` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Positor`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Posit` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Positor`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                    max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Annex`
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Positor`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
            WHERE
                p.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) x
        WHERE
            x.`EV_STA_Assertion` = COALESCE('+', x.`EV_STA_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_STA_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Reliability`) AS `EV_UTL_Reliability`,
        any_value(y.`EV_UTL_Assertion`) AS `EV_UTL_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `EV_UTL_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Positor`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Assertion` = COALESCE('+', x.`EV_UTL_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Reliability`) AS `EV_LVL_Reliability`,
        any_value(y.`EV_LVL_Assertion`) AS `EV_LVL_Assertion`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `EV_LVL_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Positor`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Positor`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Reliability`,
                a.`EV_LVL_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Assertion` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Positor`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Posit` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                    max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Annex`
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
            WHERE
                p.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
        ) x
        WHERE
            x.`EV_LVL_Assertion` = COALESCE('+', x.`EV_LVL_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = positors.`Positor`
;
CREATE OR REPLACE VIEW `nexuses`.`nEV_Händelse` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `UTL`.`EV_UTL_UTL_Utnyttjande`,
    `UTL`.`EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
CROSS JOIN
    `dw`.`_Positor` positors
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`,
        any_value(y.`Metadata_EV_DAT`) AS `Metadata_EV_DAT`,
        any_value(y.`EV_DAT_ID`) AS `EV_DAT_ID`,
        any_value(y.`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
        any_value(y.`EV_DAT_Reliability`) AS `EV_DAT_Reliability`,
        any_value(y.`EV_DAT_Assertion`) AS `EV_DAT_Assertion`,
        any_value(y.`EV_DAT_Händelse_Datum`) AS `EV_DAT_Händelse_Datum`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_DAT_Positor`, x.`EV_DAT_EV_ID`
                ORDER BY
                    x.`EV_DAT_PositedAt` DESC,
                    x.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) x
        WHERE
            x.`EV_DAT_Assertion` = COALESCE('+', x.`EV_DAT_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_DAT_EV_ID`,
        y.`EV_DAT_Positor`
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`,
        any_value(y.`Metadata_EV_AUD`) AS `Metadata_EV_AUD`,
        any_value(y.`EV_AUD_ID`) AS `EV_AUD_ID`,
        any_value(y.`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
        any_value(y.`EV_AUD_Reliability`) AS `EV_AUD_Reliability`,
        any_value(y.`EV_AUD_Assertion`) AS `EV_AUD_Assertion`,
        any_value(y.`EV_AUD_Händelse_Publik`) AS `EV_AUD_Händelse_Publik`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_AUD_Positor`, x.`EV_AUD_EV_ID`
                ORDER BY
                    x.`EV_AUD_PositedAt` DESC,
                    x.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) x
        WHERE
            x.`EV_AUD_Assertion` = COALESCE('+', x.`EV_AUD_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_AUD_EV_ID`,
        y.`EV_AUD_Positor`
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`,
        any_value(y.`Metadata_EV_REV`) AS `Metadata_EV_REV`,
        any_value(y.`EV_REV_ID`) AS `EV_REV_ID`,
        any_value(y.`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
        any_value(y.`EV_REV_Reliability`) AS `EV_REV_Reliability`,
        any_value(y.`EV_REV_Assertion`) AS `EV_REV_Assertion`,
        any_value(y.`EV_REV_Händelse_Intäkt`) AS `EV_REV_Händelse_Intäkt`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_REV_Positor`, x.`EV_REV_EV_ID`
                ORDER BY
                    x.`EV_REV_PositedAt` DESC,
                    x.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) x
        WHERE
            x.`EV_REV_Assertion` = COALESCE('+', x.`EV_REV_Assertion`)
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_REV_EV_ID`,
        y.`EV_REV_Positor`
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`,
        any_value(y.`Metadata_EV_STA`) AS `Metadata_EV_STA`,
        any_value(y.`EV_STA_ID`) AS `EV_STA_ID`,
        any_value(y.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        any_value(y.`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
        any_value(y.`EV_STA_Reliability`) AS `EV_STA_Reliability`,
        any_value(y.`EV_STA_Assertion`) AS `EV_STA_Assertion`,
        any_value(y.`EV_STA_Händelse_Status`) AS `EV_STA_Händelse_Status`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_STA_Positor`, x.`EV_STA_EV_ID`
                ORDER BY
                    x.`EV_STA_ChangedAt` DESC,
                    x.`EV_STA_PositedAt` DESC,
                    x.`EV_STA_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_STA_ID`,
                p.`EV_STA_EV_ID`,
                p.`EV_STA_ChangedAt`,
                p.`EV_STA_Händelse_Status`,
                a.`Metadata_EV_STA`,
                a.`EV_STA_Positor`,
                a.`EV_STA_PositedAt`,
                a.`EV_STA_Reliability`,
                a.`EV_STA_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_STA_Assertion` <> '?', p.`EV_STA_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_STA_Positor`, p.`EV_STA_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_STA_Händelse_Status_Posit` p
            JOIN (
                SELECT
                    `EV_STA_ID`,
                    `EV_STA_Positor`,
                    max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                    max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                    max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                    max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Annex`
                GROUP BY
                    `EV_STA_ID`,
                    `EV_STA_Positor`
            ) a
            ON
                a.`EV_STA_ID` = p.`EV_STA_ID`
            WHERE
                p.`EV_STA_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) x
        WHERE
            x.`EV_STA_Assertion` = COALESCE('+', x.`EV_STA_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_STA_ChangedAt` = x.`inEffect`
        )
    ) y
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_STA_EV_ID`,
        y.`EV_STA_Positor`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`,
        any_value(y.`Metadata_EV_UTL`) AS `Metadata_EV_UTL`,
        any_value(y.`EV_UTL_ID`) AS `EV_UTL_ID`,
        any_value(y.`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
        any_value(y.`EV_UTL_Reliability`) AS `EV_UTL_Reliability`,
        any_value(y.`EV_UTL_Assertion`) AS `EV_UTL_Assertion`,
        any_value(k.`UTL_Utnyttjande`) AS `EV_UTL_UTL_Utnyttjande`,
        any_value(k.`Metadata_UTL`) AS `EV_UTL_Metadata_UTL`,
        any_value(y.`EV_UTL_UTL_ID`) AS `EV_UTL_UTL_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_UTL_Positor`, x.`EV_UTL_EV_ID`
                ORDER BY
                    x.`EV_UTL_PositedAt` DESC,
                    x.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) x
        WHERE
            x.`EV_UTL_Assertion` = COALESCE('+', x.`EV_UTL_Assertion`)
    ) y
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = y.`EV_UTL_UTL_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_UTL_EV_ID`,
        y.`EV_UTL_Positor`
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = positors.`Positor`
LEFT JOIN (
    -- the posit shown for each nexus and positor, one row for each, so that a query that does not use it does not read it
    SELECT
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`,
        any_value(y.`Metadata_EV_LVL`) AS `Metadata_EV_LVL`,
        any_value(y.`EV_LVL_ID`) AS `EV_LVL_ID`,
        any_value(y.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        any_value(y.`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
        any_value(y.`EV_LVL_Reliability`) AS `EV_LVL_Reliability`,
        any_value(y.`EV_LVL_Assertion`) AS `EV_LVL_Assertion`,
        any_value(k.`PLV_Checksum`) AS `EV_LVL_PLV_Checksum`,
        any_value(k.`PLV_Yrkesnivå`) AS `EV_LVL_PLV_Yrkesnivå`,
        any_value(k.`Metadata_PLV`) AS `EV_LVL_Metadata_PLV`,
        any_value(y.`EV_LVL_PLV_ID`) AS `EV_LVL_PLV_ID`
    FROM (
        -- the one to show, picked by a window
        SELECT
            x.*,
            row_number() OVER (
                PARTITION BY x.`EV_LVL_Positor`, x.`EV_LVL_EV_ID`
                ORDER BY
                    x.`EV_LVL_ChangedAt` DESC,
                    x.`EV_LVL_PositedAt` DESC,
                    x.`EV_LVL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_LVL_ID`,
                p.`EV_LVL_EV_ID`,
                p.`EV_LVL_ChangedAt`,
                p.`EV_LVL_PLV_ID`,
                a.`Metadata_EV_LVL`,
                a.`EV_LVL_Positor`,
                a.`EV_LVL_PositedAt`,
                a.`EV_LVL_Reliability`,
                a.`EV_LVL_Assertion`,
                -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
                -- whatever its sign
                max(IF(a.`EV_LVL_Assertion` <> '?', p.`EV_LVL_ChangedAt`, NULL)) OVER (
                    PARTITION BY a.`EV_LVL_Positor`, p.`EV_LVL_EV_ID`
                ) AS `inEffect`
            FROM
                `attributes`.`EV_LVL_Händelse_Level_Posit` p
            JOIN (
                SELECT
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`,
                    max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                    max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                    max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                    max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Annex`
                GROUP BY
                    `EV_LVL_ID`,
                    `EV_LVL_Positor`
            ) a
            ON
                a.`EV_LVL_ID` = p.`EV_LVL_ID`
            WHERE
                p.`EV_LVL_ChangedAt` <= CAST(utc_timestamp() AS date)
        ) x
        WHERE
            x.`EV_LVL_Assertion` = COALESCE('+', x.`EV_LVL_Assertion`)
        AND ( -- asked for positive or negative assertions, only those at that changing time
            COALESCE('+', '?') = '?'
        OR
            x.`EV_LVL_ChangedAt` = x.`inEffect`
        )
    ) y
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = y.`EV_LVL_PLV_ID`
    WHERE
        y.`shown` = 1
    GROUP BY
        y.`EV_LVL_EV_ID`,
        y.`EV_LVL_Positor`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = positors.`Positor`
;
-- the difference perspective: each change in the interval, with what is known now to be in effect then, for each positor:
-- the posit shown at each changing time is joined with the changing time until which it holds, when the next changing
-- time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `nexuses`.`dEV_Händelse` AS
SELECT
    positors.`Positor`,
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_hölls`,
    `EV`.`PR_ID_spelades`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_Händelsetyp` AS `of_ETY_Händelsetyp`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_ID`,
    `DAT`.`EV_DAT_PositedAt`,
    `DAT`.`EV_DAT_Positor`,
    `DAT`.`EV_DAT_Reliability`,
    `DAT`.`EV_DAT_Assertion`,
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_ID`,
    `AUD`.`EV_AUD_PositedAt`,
    `AUD`.`EV_AUD_Positor`,
    `AUD`.`EV_AUD_Reliability`,
    `AUD`.`EV_AUD_Assertion`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_ID`,
    `REV`.`EV_REV_PositedAt`,
    `REV`.`EV_REV_Positor`,
    `REV`.`EV_REV_Reliability`,
    `REV`.`EV_REV_Assertion`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ID`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_PositedAt`,
    `STA`.`EV_STA_Positor`,
    `STA`.`EV_STA_Reliability`,
    `STA`.`EV_STA_Assertion`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `UTL`.`EV_UTL_ID`,
    `UTL`.`EV_UTL_PositedAt`,
    `UTL`.`EV_UTL_Positor`,
    `UTL`.`EV_UTL_Reliability`,
    `UTL`.`EV_UTL_Assertion`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ID`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PositedAt`,
    `LVL`.`EV_LVL_Positor`,
    `LVL`.`EV_LVL_Reliability`,
    `LVL`.`EV_LVL_Assertion`,
    `kLVL`.`PLV_Checksum` AS `EV_LVL_PLV_Checksum`,
    `kLVL`.`PLV_Yrkesnivå` AS `EV_LVL_PLV_Yrkesnivå`,
    `kLVL`.`Metadata_PLV` AS `EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        h.`EV_STA_Positor` AS `positor`,
        h.`EV_STA_EV_ID` AS `EV_ID`,
        CAST(h.`EV_STA_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'STA' AS `mnemonic`
    FROM
        `attributes`.`EV_STA_Händelse_Status` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%STA%')
    AND
        h.`EV_STA_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`EV_LVL_Positor` AS `positor`,
        h.`EV_LVL_EV_ID` AS `EV_ID`,
        CAST(h.`EV_LVL_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'LVL' AS `mnemonic`
    FROM
        `attributes`.`EV_LVL_Händelse_Level` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%LVL%')
    AND
        h.`EV_LVL_ChangedAt` BETWEEN CAST(@intervalStart AS date) AND CAST(@intervalEnd AS date)
) timepoints
ON
    timepoints.`positor` = positors.`Positor`
JOIN
    `nexuses`.`EV_Händelse` `EV`
ON
    `EV`.`EV_ID` = timepoints.`EV_ID`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_DAT_Positor`, r.`EV_DAT_EV_ID`
                ORDER BY
                    r.`EV_DAT_PositedAt` DESC,
                    r.`EV_DAT_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_DAT_ID`,
                p.`EV_DAT_EV_ID`,
                p.`EV_DAT_Händelse_Datum`,
                a.`Metadata_EV_DAT`,
                a.`EV_DAT_Positor`,
                a.`EV_DAT_PositedAt`,
                a.`EV_DAT_Reliability`,
                a.`EV_DAT_Assertion`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum_Posit` p
            JOIN (
                SELECT
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`,
                    max(`EV_DAT_PositedAt`) AS `EV_DAT_PositedAt`,
                    max_by(`Metadata_EV_DAT`, `EV_DAT_PositedAt`) AS `Metadata_EV_DAT`,
                    max_by(`EV_DAT_Reliability`, `EV_DAT_PositedAt`) AS `EV_DAT_Reliability`,
                    max_by(`EV_DAT_Assertion`, `EV_DAT_PositedAt`) AS `EV_DAT_Assertion`
                FROM
                    `attributes`.`EV_DAT_Händelse_Datum_Annex`
                GROUP BY
                    `EV_DAT_ID`,
                    `EV_DAT_Positor`
            ) a
            ON
                a.`EV_DAT_ID` = p.`EV_DAT_ID`
        ) r
        WHERE
            r.`EV_DAT_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
AND
    `DAT`.`EV_DAT_Positor` = timepoints.`positor`
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_AUD_Positor`, r.`EV_AUD_EV_ID`
                ORDER BY
                    r.`EV_AUD_PositedAt` DESC,
                    r.`EV_AUD_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_AUD_ID`,
                p.`EV_AUD_EV_ID`,
                p.`EV_AUD_Händelse_Publik`,
                a.`Metadata_EV_AUD`,
                a.`EV_AUD_Positor`,
                a.`EV_AUD_PositedAt`,
                a.`EV_AUD_Reliability`,
                a.`EV_AUD_Assertion`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik_Posit` p
            JOIN (
                SELECT
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`,
                    max(`EV_AUD_PositedAt`) AS `EV_AUD_PositedAt`,
                    max_by(`Metadata_EV_AUD`, `EV_AUD_PositedAt`) AS `Metadata_EV_AUD`,
                    max_by(`EV_AUD_Reliability`, `EV_AUD_PositedAt`) AS `EV_AUD_Reliability`,
                    max_by(`EV_AUD_Assertion`, `EV_AUD_PositedAt`) AS `EV_AUD_Assertion`
                FROM
                    `attributes`.`EV_AUD_Händelse_Publik_Annex`
                GROUP BY
                    `EV_AUD_ID`,
                    `EV_AUD_Positor`
            ) a
            ON
                a.`EV_AUD_ID` = p.`EV_AUD_ID`
        ) r
        WHERE
            r.`EV_AUD_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
AND
    `AUD`.`EV_AUD_Positor` = timepoints.`positor`
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_REV_Positor`, r.`EV_REV_EV_ID`
                ORDER BY
                    r.`EV_REV_PositedAt` DESC,
                    r.`EV_REV_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_REV_ID`,
                p.`EV_REV_EV_ID`,
                p.`EV_REV_Händelse_Intäkt`,
                a.`Metadata_EV_REV`,
                a.`EV_REV_Positor`,
                a.`EV_REV_PositedAt`,
                a.`EV_REV_Reliability`,
                a.`EV_REV_Assertion`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
            JOIN (
                SELECT
                    `EV_REV_ID`,
                    `EV_REV_Positor`,
                    max(`EV_REV_PositedAt`) AS `EV_REV_PositedAt`,
                    max_by(`Metadata_EV_REV`, `EV_REV_PositedAt`) AS `Metadata_EV_REV`,
                    max_by(`EV_REV_Reliability`, `EV_REV_PositedAt`) AS `EV_REV_Reliability`,
                    max_by(`EV_REV_Assertion`, `EV_REV_PositedAt`) AS `EV_REV_Assertion`
                FROM
                    `attributes`.`EV_REV_Händelse_Intäkt_Annex`
                GROUP BY
                    `EV_REV_ID`,
                    `EV_REV_Positor`
            ) a
            ON
                a.`EV_REV_ID` = p.`EV_REV_ID`
        ) r
        WHERE
            r.`EV_REV_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
AND
    `REV`.`EV_REV_Positor` = timepoints.`positor`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`EV_STA_ChangedAt`) OVER (
            PARTITION BY y.`EV_STA_Positor`, y.`EV_STA_EV_ID`
            ORDER BY y.`EV_STA_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`EV_STA_Positor`, r.`EV_STA_EV_ID`, r.`EV_STA_ChangedAt`
                    ORDER BY
                        IF(r.`EV_STA_Assertion` = '+', 0, 1),
                        r.`EV_STA_PositedAt` DESC,
                        r.`EV_STA_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`EV_STA_ID`,
                    p.`EV_STA_EV_ID`,
                    p.`EV_STA_ChangedAt`,
                    p.`EV_STA_Händelse_Status`,
                    a.`Metadata_EV_STA`,
                    a.`EV_STA_Positor`,
                    a.`EV_STA_PositedAt`,
                    a.`EV_STA_Reliability`,
                    a.`EV_STA_Assertion`
                FROM
                    `attributes`.`EV_STA_Händelse_Status_Posit` p
                JOIN (
                    SELECT
                        `EV_STA_ID`,
                        `EV_STA_Positor`,
                        max(`EV_STA_PositedAt`) AS `EV_STA_PositedAt`,
                        max_by(`Metadata_EV_STA`, `EV_STA_PositedAt`) AS `Metadata_EV_STA`,
                        max_by(`EV_STA_Reliability`, `EV_STA_PositedAt`) AS `EV_STA_Reliability`,
                        max_by(`EV_STA_Assertion`, `EV_STA_PositedAt`) AS `EV_STA_Assertion`
                    FROM
                        `attributes`.`EV_STA_Händelse_Status_Annex`
                    GROUP BY
                        `EV_STA_ID`,
                        `EV_STA_Positor`
                ) a
                ON
                    a.`EV_STA_ID` = p.`EV_STA_ID`
            ) r
            WHERE
                r.`EV_STA_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_Positor` = timepoints.`positor`
AND
    `STA`.`EV_STA_Assertion` = '+'
AND
    `STA`.`EV_STA_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `STA`.`until` IS NULL
OR
    `STA`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN (
    -- the positive posit shown for each nexus and positor
    SELECT
        x.*
    FROM (
        SELECT
            r.*,
            row_number() OVER (
                PARTITION BY r.`EV_UTL_Positor`, r.`EV_UTL_EV_ID`
                ORDER BY
                    r.`EV_UTL_PositedAt` DESC,
                    r.`EV_UTL_Reliability` DESC
            ) AS `shown`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.`EV_UTL_ID`,
                p.`EV_UTL_EV_ID`,
                p.`EV_UTL_UTL_ID`,
                a.`Metadata_EV_UTL`,
                a.`EV_UTL_Positor`,
                a.`EV_UTL_PositedAt`,
                a.`EV_UTL_Reliability`,
                a.`EV_UTL_Assertion`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
            JOIN (
                SELECT
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`,
                    max(`EV_UTL_PositedAt`) AS `EV_UTL_PositedAt`,
                    max_by(`Metadata_EV_UTL`, `EV_UTL_PositedAt`) AS `Metadata_EV_UTL`,
                    max_by(`EV_UTL_Reliability`, `EV_UTL_PositedAt`) AS `EV_UTL_Reliability`,
                    max_by(`EV_UTL_Assertion`, `EV_UTL_PositedAt`) AS `EV_UTL_Assertion`
                FROM
                    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex`
                GROUP BY
                    `EV_UTL_ID`,
                    `EV_UTL_Positor`
            ) a
            ON
                a.`EV_UTL_ID` = p.`EV_UTL_ID`
        ) r
        WHERE
            r.`EV_UTL_Assertion` = '+'
    ) x
    WHERE
        x.`shown` = 1
) `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
AND
    `UTL`.`EV_UTL_Positor` = timepoints.`positor`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    SELECT
        y.*,
        lead(y.`EV_LVL_ChangedAt`) OVER (
            PARTITION BY y.`EV_LVL_Positor`, y.`EV_LVL_EV_ID`
            ORDER BY y.`EV_LVL_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY r.`EV_LVL_Positor`, r.`EV_LVL_EV_ID`, r.`EV_LVL_ChangedAt`
                    ORDER BY
                        IF(r.`EV_LVL_Assertion` = '+', 0, 1),
                        r.`EV_LVL_PositedAt` DESC,
                        r.`EV_LVL_Reliability` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.`EV_LVL_ID`,
                    p.`EV_LVL_EV_ID`,
                    p.`EV_LVL_ChangedAt`,
                    p.`EV_LVL_PLV_ID`,
                    a.`Metadata_EV_LVL`,
                    a.`EV_LVL_Positor`,
                    a.`EV_LVL_PositedAt`,
                    a.`EV_LVL_Reliability`,
                    a.`EV_LVL_Assertion`
                FROM
                    `attributes`.`EV_LVL_Händelse_Level_Posit` p
                JOIN (
                    SELECT
                        `EV_LVL_ID`,
                        `EV_LVL_Positor`,
                        max(`EV_LVL_PositedAt`) AS `EV_LVL_PositedAt`,
                        max_by(`Metadata_EV_LVL`, `EV_LVL_PositedAt`) AS `Metadata_EV_LVL`,
                        max_by(`EV_LVL_Reliability`, `EV_LVL_PositedAt`) AS `EV_LVL_Reliability`,
                        max_by(`EV_LVL_Assertion`, `EV_LVL_PositedAt`) AS `EV_LVL_Assertion`
                    FROM
                        `attributes`.`EV_LVL_Händelse_Level_Annex`
                    GROUP BY
                        `EV_LVL_ID`,
                        `EV_LVL_Positor`
                ) a
                ON
                    a.`EV_LVL_ID` = p.`EV_LVL_ID`
            ) r
            WHERE
                r.`EV_LVL_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_Positor` = timepoints.`positor`
AND
    `LVL`.`EV_LVL_Assertion` = '+'
AND
    `LVL`.`EV_LVL_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS date)
AND (
    `LVL`.`until` IS NULL
OR
    `LVL`.`until` > CAST(timepoints.`inspectedTimepoint` AS date)
)
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` `kLVL`
ON
    `kLVL`.`PLV_ID` = `LVL`.`EV_LVL_PLV_ID`
;
-- TIE TEMPORAL PERSPECTIVES ------------------------------------------------------------------------------------------
--
-- Concurrent-reliance-temporal tie perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and
-- difference (d), all views. They read the same variables as the anchor perspectives: @positor, @changingTimepoint,
-- @positingTimepoint and @assertion, and @intervalStart and @intervalEnd. For each positor and the identifiers of the tie
-- (each of its anchors, for a tie without identifiers, which is one to one) a perspective shows, of the latest annex row
-- of each posit (up to the positing time), the assertion asked for at the latest changing time (up to the changing time)
-- that has an assertion which is not a retraction, and of those the one posited last, the most reliable, and the posit
-- with the highest identity. The time-traveling perspective shows the view of @positor; the others show the view of every
-- positor in the table of positors, and the positive assertions. The difference perspective of a historized tie shows,
-- for each changing time in the interval, the posits in effect then as they are known now. A tie perspective is not
-- joined into another view, so the posit is picked with a window here.
--
CREATE OR REPLACE VIEW `ties`.`tAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Positor`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Positor`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Reliability`,
                a.`AC_partner_AC_with_ONG_currently_Assertion`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
                    max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Annex`
                WHERE
                    `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            WHERE
                p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Assertion` = COALESCE(@assertion, s.`AC_partner_AC_with_ONG_currently_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
AND
    t.`AC_partner_AC_with_ONG_currently_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_partner_AC_with_ONG_currently` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Positor`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Positor`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Reliability`,
                a.`AC_partner_AC_with_ONG_currently_Assertion`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
                    max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Annex`
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Assertion` = COALESCE('+', s.`AC_partner_AC_with_ONG_currently_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_partner_AC_with_ONG_currently_Positor`
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_partner_AC_with_ONG_currently` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Positor`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Positor`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Reliability`,
                a.`AC_partner_AC_with_ONG_currently_Assertion`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
                    max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Annex`
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            WHERE
                p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Assertion` = COALESCE('+', s.`AC_partner_AC_with_ONG_currently_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_partner_AC_with_ONG_currently_Positor`
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_partner_AC_with_ONG_currently` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Positor`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Positor`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Reliability`,
                a.`AC_partner_AC_with_ONG_currently_Assertion`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
                    max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Annex`
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            WHERE
                p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Assertion` = COALESCE('+', s.`AC_partner_AC_with_ONG_currently_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_partner_AC_with_ONG_currently_Positor`
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dAC_partner_AC_with_ONG_currently` AS
SELECT
    d.`Positor`,
    d.`inspectedTimepoint`,
    d.`Metadata_AC_partner_AC_with_ONG_currently`,
    d.`AC_ID_partner`,
    d.`AC_ID_with`,
    d.`currently_ONG_Pågående`,
    d.`currently_Metadata_ONG`,
    d.`ONG_ID_currently`,
    d.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    d.`AC_partner_AC_with_ONG_currently_PositedAt`,
    d.`AC_partner_AC_with_ONG_currently_Positor`,
    d.`AC_partner_AC_with_ONG_currently_Reliability`,
    d.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
SELECT
    positors.`Positor`,
    tp.`inspectedTimepoint`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`,
    -- a tie without identifiers is one to one: of the posits shown at the time, the latest for each of its anchors
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`AC_ID_partner`
        ORDER BY
            t.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
            t.`AC_partner_AC_with_ONG_currently_ID` DESC
    ) AS `shownAC_ID_partner`,
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`AC_ID_with`
        ORDER BY
            t.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
            t.`AC_partner_AC_with_ONG_currently_ID` DESC
    ) AS `shownAC_ID_with`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        `AC_partner_AC_with_ONG_currently_Positor` AS `positor`,
        CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently`
    WHERE
        `AC_partner_AC_with_ONG_currently_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Positor`
JOIN (
    SELECT
        y.*,
        lead(y.`AC_partner_AC_with_ONG_currently_ChangedAt`) OVER (
            PARTITION BY
                y.`AC_partner_AC_with_ONG_currently_Positor`,
                y.`AC_ID_partner`,
                y.`AC_ID_with`,
                y.`ONG_ID_currently`
            ORDER BY y.`AC_partner_AC_with_ONG_currently_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY
                        r.`AC_partner_AC_with_ONG_currently_Positor`,
                        r.`AC_ID_partner`,
                        r.`AC_ID_with`,
                        r.`ONG_ID_currently`,
                        r.`AC_partner_AC_with_ONG_currently_ChangedAt`
                    ORDER BY
                        IF(r.`AC_partner_AC_with_ONG_currently_Assertion` = '+', 0, 1),
                        r.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                        r.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                        r.`AC_partner_AC_with_ONG_currently_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_AC_partner_AC_with_ONG_currently`,
                    a.`AC_partner_AC_with_ONG_currently_Positor`,
                    a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                    a.`AC_partner_AC_with_ONG_currently_Reliability`,
                    a.`AC_partner_AC_with_ONG_currently_Assertion`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
                JOIN (
                    SELECT
                        `AC_partner_AC_with_ONG_currently_ID`,
                        `AC_partner_AC_with_ONG_currently_Positor`,
                        max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                        max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                        max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
                        max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
                    FROM
                        `ties`.`AC_partner_AC_with_ONG_currently_Annex`
                    GROUP BY
                        `AC_partner_AC_with_ONG_currently_ID`,
                        `AC_partner_AC_with_ONG_currently_Positor`
                ) a
                ON
                    a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            ) r
            WHERE
                r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`AC_partner_AC_with_ONG_currently_Positor` = tp.`positor`
AND
    t.`AC_partner_AC_with_ONG_currently_Assertion` = '+'
AND
    t.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
) d
WHERE
    d.`shownAC_ID_partner` = 1
AND
    d.`shownAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`tAC_subset_PN_of` AS
SELECT
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Positor`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_subset_PN_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Positor`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Reliability`,
                a.`AC_subset_PN_of_Assertion`
            FROM
                `ties`.`AC_subset_PN_of_Posit` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`,
                    max_by(`AC_subset_PN_of_Assertion`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Assertion`
                FROM
                    `ties`.`AC_subset_PN_of_Annex`
                WHERE
                    `AC_subset_PN_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Assertion` = COALESCE(@assertion, s.`AC_subset_PN_of_Assertion`)
) t
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
AND
    t.`AC_subset_PN_of_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_subset_PN_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Positor`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_subset_PN_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Positor`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Reliability`,
                a.`AC_subset_PN_of_Assertion`
            FROM
                `ties`.`AC_subset_PN_of_Posit` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`,
                    max_by(`AC_subset_PN_of_Assertion`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Assertion`
                FROM
                    `ties`.`AC_subset_PN_of_Annex`
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Assertion` = COALESCE('+', s.`AC_subset_PN_of_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_subset_PN_of_Positor`
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_subset_PN_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Positor`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_subset_PN_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Positor`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Reliability`,
                a.`AC_subset_PN_of_Assertion`
            FROM
                `ties`.`AC_subset_PN_of_Posit` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`,
                    max_by(`AC_subset_PN_of_Assertion`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Assertion`
                FROM
                    `ties`.`AC_subset_PN_of_Annex`
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Assertion` = COALESCE('+', s.`AC_subset_PN_of_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_subset_PN_of_Positor`
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_subset_PN_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Positor`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_subset_PN_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Positor`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Reliability`,
                a.`AC_subset_PN_of_Assertion`
            FROM
                `ties`.`AC_subset_PN_of_Posit` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`,
                    max_by(`AC_subset_PN_of_Assertion`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Assertion`
                FROM
                    `ties`.`AC_subset_PN_of_Annex`
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Assertion` = COALESCE('+', s.`AC_subset_PN_of_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_subset_PN_of_Positor`
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`tEV_in_AC_rollsattes` AS
SELECT
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Positor`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_in_AC_rollsattes_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_rollsattes_Positor`,
                s.`EV_ID_in`,
                s.`AC_ID_rollsattes`
            ORDER BY
                s.`EV_in_AC_rollsattes_PositedAt` DESC,
                s.`EV_in_AC_rollsattes_Reliability` DESC,
                s.`EV_in_AC_rollsattes_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_rollsattes`,
                a.`EV_in_AC_rollsattes_Positor`,
                a.`EV_in_AC_rollsattes_PositedAt`,
                a.`EV_in_AC_rollsattes_Reliability`,
                a.`EV_in_AC_rollsattes_Assertion`
            FROM
                `ties`.`EV_in_AC_rollsattes_Posit` p
            JOIN (
                SELECT
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`,
                    max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                    max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                    max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`,
                    max_by(`EV_in_AC_rollsattes_Assertion`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Assertion`
                FROM
                    `ties`.`EV_in_AC_rollsattes_Annex`
                WHERE
                    `EV_in_AC_rollsattes_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`
            ) a
            ON
                a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_rollsattes_Assertion` = COALESCE(@assertion, s.`EV_in_AC_rollsattes_Assertion`)
) t
WHERE
    t.`shown` = 1
AND
    t.`EV_in_AC_rollsattes_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lEV_in_AC_rollsattes` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Positor`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_in_AC_rollsattes_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_rollsattes_Positor`,
                s.`EV_ID_in`,
                s.`AC_ID_rollsattes`
            ORDER BY
                s.`EV_in_AC_rollsattes_PositedAt` DESC,
                s.`EV_in_AC_rollsattes_Reliability` DESC,
                s.`EV_in_AC_rollsattes_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_rollsattes`,
                a.`EV_in_AC_rollsattes_Positor`,
                a.`EV_in_AC_rollsattes_PositedAt`,
                a.`EV_in_AC_rollsattes_Reliability`,
                a.`EV_in_AC_rollsattes_Assertion`
            FROM
                `ties`.`EV_in_AC_rollsattes_Posit` p
            JOIN (
                SELECT
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`,
                    max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                    max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                    max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`,
                    max_by(`EV_in_AC_rollsattes_Assertion`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Assertion`
                FROM
                    `ties`.`EV_in_AC_rollsattes_Annex`
                GROUP BY
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`
            ) a
            ON
                a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_rollsattes_Assertion` = COALESCE('+', s.`EV_in_AC_rollsattes_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`EV_in_AC_rollsattes_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pEV_in_AC_rollsattes` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Positor`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_in_AC_rollsattes_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_rollsattes_Positor`,
                s.`EV_ID_in`,
                s.`AC_ID_rollsattes`
            ORDER BY
                s.`EV_in_AC_rollsattes_PositedAt` DESC,
                s.`EV_in_AC_rollsattes_Reliability` DESC,
                s.`EV_in_AC_rollsattes_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_rollsattes`,
                a.`EV_in_AC_rollsattes_Positor`,
                a.`EV_in_AC_rollsattes_PositedAt`,
                a.`EV_in_AC_rollsattes_Reliability`,
                a.`EV_in_AC_rollsattes_Assertion`
            FROM
                `ties`.`EV_in_AC_rollsattes_Posit` p
            JOIN (
                SELECT
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`,
                    max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                    max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                    max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`,
                    max_by(`EV_in_AC_rollsattes_Assertion`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Assertion`
                FROM
                    `ties`.`EV_in_AC_rollsattes_Annex`
                GROUP BY
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`
            ) a
            ON
                a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_rollsattes_Assertion` = COALESCE('+', s.`EV_in_AC_rollsattes_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`EV_in_AC_rollsattes_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nEV_in_AC_rollsattes` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Positor`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_in_AC_rollsattes_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_rollsattes_Positor`,
                s.`EV_ID_in`,
                s.`AC_ID_rollsattes`
            ORDER BY
                s.`EV_in_AC_rollsattes_PositedAt` DESC,
                s.`EV_in_AC_rollsattes_Reliability` DESC,
                s.`EV_in_AC_rollsattes_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_rollsattes`,
                a.`EV_in_AC_rollsattes_Positor`,
                a.`EV_in_AC_rollsattes_PositedAt`,
                a.`EV_in_AC_rollsattes_Reliability`,
                a.`EV_in_AC_rollsattes_Assertion`
            FROM
                `ties`.`EV_in_AC_rollsattes_Posit` p
            JOIN (
                SELECT
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`,
                    max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                    max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                    max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`,
                    max_by(`EV_in_AC_rollsattes_Assertion`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Assertion`
                FROM
                    `ties`.`EV_in_AC_rollsattes_Annex`
                GROUP BY
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`
            ) a
            ON
                a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_rollsattes_Assertion` = COALESCE('+', s.`EV_in_AC_rollsattes_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`EV_in_AC_rollsattes_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`tAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_deltar_PR_in_RAT_fick_Positor`,
                s.`AC_ID_deltar`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                s.`AC_deltar_PR_in_RAT_fick_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', r.`AC_deltar_PR_in_RAT_fick_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_deltar_PR_in_RAT_fick_Positor`,
                    r.`AC_ID_deltar`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                a.`AC_deltar_PR_in_RAT_fick_Positor`,
                a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                a.`AC_deltar_PR_in_RAT_fick_Assertion`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
            JOIN (
                SELECT
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`,
                    max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                    max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
                FROM
                    `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
                WHERE
                    `AC_deltar_PR_in_RAT_fick_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`
            ) a
            ON
                a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
            WHERE
                p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_deltar_PR_in_RAT_fick_Assertion` = COALESCE(@assertion, s.`AC_deltar_PR_in_RAT_fick_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`AC_deltar_PR_in_RAT_fick_ChangedAt` = s.`inEffect`
    )
) t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`shown` = 1
AND
    t.`AC_deltar_PR_in_RAT_fick_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_deltar_PR_in_RAT_fick` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_deltar_PR_in_RAT_fick_Positor`,
                s.`AC_ID_deltar`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                s.`AC_deltar_PR_in_RAT_fick_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', r.`AC_deltar_PR_in_RAT_fick_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_deltar_PR_in_RAT_fick_Positor`,
                    r.`AC_ID_deltar`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                a.`AC_deltar_PR_in_RAT_fick_Positor`,
                a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                a.`AC_deltar_PR_in_RAT_fick_Assertion`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
            JOIN (
                SELECT
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`,
                    max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                    max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
                FROM
                    `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
                GROUP BY
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`
            ) a
            ON
                a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
        ) r
    ) s
    WHERE
        s.`AC_deltar_PR_in_RAT_fick_Assertion` = COALESCE('+', s.`AC_deltar_PR_in_RAT_fick_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_deltar_PR_in_RAT_fick_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_deltar_PR_in_RAT_fick_Positor`
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_deltar_PR_in_RAT_fick` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_deltar_PR_in_RAT_fick_Positor`,
                s.`AC_ID_deltar`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                s.`AC_deltar_PR_in_RAT_fick_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', r.`AC_deltar_PR_in_RAT_fick_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_deltar_PR_in_RAT_fick_Positor`,
                    r.`AC_ID_deltar`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                a.`AC_deltar_PR_in_RAT_fick_Positor`,
                a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                a.`AC_deltar_PR_in_RAT_fick_Assertion`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
            JOIN (
                SELECT
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`,
                    max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                    max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
                FROM
                    `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
                GROUP BY
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`
            ) a
            ON
                a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
            WHERE
                p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_deltar_PR_in_RAT_fick_Assertion` = COALESCE('+', s.`AC_deltar_PR_in_RAT_fick_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_deltar_PR_in_RAT_fick_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_deltar_PR_in_RAT_fick_Positor`
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_deltar_PR_in_RAT_fick` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_deltar_PR_in_RAT_fick_Positor`,
                s.`AC_ID_deltar`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                s.`AC_deltar_PR_in_RAT_fick_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', r.`AC_deltar_PR_in_RAT_fick_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_deltar_PR_in_RAT_fick_Positor`,
                    r.`AC_ID_deltar`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                a.`AC_deltar_PR_in_RAT_fick_Positor`,
                a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                a.`AC_deltar_PR_in_RAT_fick_Assertion`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
            JOIN (
                SELECT
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`,
                    max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                    max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
                FROM
                    `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
                GROUP BY
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`
            ) a
            ON
                a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
            WHERE
                p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_deltar_PR_in_RAT_fick_Assertion` = COALESCE('+', s.`AC_deltar_PR_in_RAT_fick_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_deltar_PR_in_RAT_fick_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_deltar_PR_in_RAT_fick_Positor`
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`shown` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dAC_deltar_PR_in_RAT_fick` AS
SELECT
    d.`Positor`,
    d.`inspectedTimepoint`,
    d.`Metadata_AC_deltar_PR_in_RAT_fick`,
    d.`AC_ID_deltar`,
    d.`PR_ID_in`,
    d.`fick_RAT_Checksum`,
    d.`fick_RAT_Betyg`,
    d.`fick_Metadata_RAT`,
    d.`RAT_ID_fick`,
    d.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    d.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    d.`AC_deltar_PR_in_RAT_fick_Positor`,
    d.`AC_deltar_PR_in_RAT_fick_Reliability`,
    d.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
SELECT
    positors.`Positor`,
    tp.`inspectedTimepoint`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        `AC_deltar_PR_in_RAT_fick_Positor` AS `positor`,
        CAST(`AC_deltar_PR_in_RAT_fick_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick`
    WHERE
        `AC_deltar_PR_in_RAT_fick_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Positor`
JOIN (
    SELECT
        y.*,
        lead(y.`AC_deltar_PR_in_RAT_fick_ChangedAt`) OVER (
            PARTITION BY
                y.`AC_deltar_PR_in_RAT_fick_Positor`,
                y.`AC_ID_deltar`,
                y.`PR_ID_in`
            ORDER BY y.`AC_deltar_PR_in_RAT_fick_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY
                        r.`AC_deltar_PR_in_RAT_fick_Positor`,
                        r.`AC_ID_deltar`,
                        r.`PR_ID_in`,
                        r.`AC_deltar_PR_in_RAT_fick_ChangedAt`
                    ORDER BY
                        IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` = '+', 0, 1),
                        r.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                        r.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                        r.`AC_deltar_PR_in_RAT_fick_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                    a.`AC_deltar_PR_in_RAT_fick_Positor`,
                    a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                    a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                    a.`AC_deltar_PR_in_RAT_fick_Assertion`
                FROM
                    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
                JOIN (
                    SELECT
                        `AC_deltar_PR_in_RAT_fick_ID`,
                        `AC_deltar_PR_in_RAT_fick_Positor`,
                        max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                        max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                        max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
                        max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
                    FROM
                        `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
                    GROUP BY
                        `AC_deltar_PR_in_RAT_fick_ID`,
                        `AC_deltar_PR_in_RAT_fick_Positor`
                ) a
                ON
                    a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
            ) r
            WHERE
                r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`AC_deltar_PR_in_RAT_fick_Positor` = tp.`positor`
AND
    t.`AC_deltar_PR_in_RAT_fick_Assertion` = '+'
AND
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
) d
;
CREATE OR REPLACE VIEW `ties`.`tST_at_PR_spelas` AS
SELECT
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_spelas_Positor`,
                s.`ST_ID_at`,
                s.`PR_ID_spelas`
            ORDER BY
                s.`ST_at_PR_spelas_ChangedAt` DESC,
                s.`ST_at_PR_spelas_PositedAt` DESC,
                s.`ST_at_PR_spelas_Reliability` DESC,
                s.`ST_at_PR_spelas_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_spelas_Assertion` <> '?', r.`ST_at_PR_spelas_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_spelas_Positor`,
                    r.`ST_ID_at`,
                    r.`PR_ID_spelas`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_spelas`,
                a.`ST_at_PR_spelas_Positor`,
                a.`ST_at_PR_spelas_PositedAt`,
                a.`ST_at_PR_spelas_Reliability`,
                a.`ST_at_PR_spelas_Assertion`
            FROM
                `ties`.`ST_at_PR_spelas_Posit` p
            JOIN (
                SELECT
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`,
                    max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                    max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                    max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
                    max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
                FROM
                    `ties`.`ST_at_PR_spelas_Annex`
                WHERE
                    `ST_at_PR_spelas_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`
            ) a
            ON
                a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
            WHERE
                p.`ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`ST_at_PR_spelas_Assertion` = COALESCE(@assertion, s.`ST_at_PR_spelas_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`ST_at_PR_spelas_ChangedAt` = s.`inEffect`
    )
) t
WHERE
    t.`shown` = 1
AND
    t.`ST_at_PR_spelas_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lST_at_PR_spelas` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_spelas_Positor`,
                s.`ST_ID_at`,
                s.`PR_ID_spelas`
            ORDER BY
                s.`ST_at_PR_spelas_ChangedAt` DESC,
                s.`ST_at_PR_spelas_PositedAt` DESC,
                s.`ST_at_PR_spelas_Reliability` DESC,
                s.`ST_at_PR_spelas_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_spelas_Assertion` <> '?', r.`ST_at_PR_spelas_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_spelas_Positor`,
                    r.`ST_ID_at`,
                    r.`PR_ID_spelas`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_spelas`,
                a.`ST_at_PR_spelas_Positor`,
                a.`ST_at_PR_spelas_PositedAt`,
                a.`ST_at_PR_spelas_Reliability`,
                a.`ST_at_PR_spelas_Assertion`
            FROM
                `ties`.`ST_at_PR_spelas_Posit` p
            JOIN (
                SELECT
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`,
                    max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                    max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                    max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
                    max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
                FROM
                    `ties`.`ST_at_PR_spelas_Annex`
                GROUP BY
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`
            ) a
            ON
                a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
        ) r
    ) s
    WHERE
        s.`ST_at_PR_spelas_Assertion` = COALESCE('+', s.`ST_at_PR_spelas_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`ST_at_PR_spelas_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`ST_at_PR_spelas_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pST_at_PR_spelas` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_spelas_Positor`,
                s.`ST_ID_at`,
                s.`PR_ID_spelas`
            ORDER BY
                s.`ST_at_PR_spelas_ChangedAt` DESC,
                s.`ST_at_PR_spelas_PositedAt` DESC,
                s.`ST_at_PR_spelas_Reliability` DESC,
                s.`ST_at_PR_spelas_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_spelas_Assertion` <> '?', r.`ST_at_PR_spelas_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_spelas_Positor`,
                    r.`ST_ID_at`,
                    r.`PR_ID_spelas`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_spelas`,
                a.`ST_at_PR_spelas_Positor`,
                a.`ST_at_PR_spelas_PositedAt`,
                a.`ST_at_PR_spelas_Reliability`,
                a.`ST_at_PR_spelas_Assertion`
            FROM
                `ties`.`ST_at_PR_spelas_Posit` p
            JOIN (
                SELECT
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`,
                    max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                    max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                    max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
                    max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
                FROM
                    `ties`.`ST_at_PR_spelas_Annex`
                GROUP BY
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`
            ) a
            ON
                a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
            WHERE
                p.`ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`ST_at_PR_spelas_Assertion` = COALESCE('+', s.`ST_at_PR_spelas_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`ST_at_PR_spelas_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`ST_at_PR_spelas_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nST_at_PR_spelas` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_spelas_Positor`,
                s.`ST_ID_at`,
                s.`PR_ID_spelas`
            ORDER BY
                s.`ST_at_PR_spelas_ChangedAt` DESC,
                s.`ST_at_PR_spelas_PositedAt` DESC,
                s.`ST_at_PR_spelas_Reliability` DESC,
                s.`ST_at_PR_spelas_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_spelas_Assertion` <> '?', r.`ST_at_PR_spelas_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_spelas_Positor`,
                    r.`ST_ID_at`,
                    r.`PR_ID_spelas`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_spelas`,
                a.`ST_at_PR_spelas_Positor`,
                a.`ST_at_PR_spelas_PositedAt`,
                a.`ST_at_PR_spelas_Reliability`,
                a.`ST_at_PR_spelas_Assertion`
            FROM
                `ties`.`ST_at_PR_spelas_Posit` p
            JOIN (
                SELECT
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`,
                    max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                    max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                    max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
                    max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
                FROM
                    `ties`.`ST_at_PR_spelas_Annex`
                GROUP BY
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`
            ) a
            ON
                a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
            WHERE
                p.`ST_at_PR_spelas_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`ST_at_PR_spelas_Assertion` = COALESCE('+', s.`ST_at_PR_spelas_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`ST_at_PR_spelas_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`ST_at_PR_spelas_Positor`
WHERE
    t.`shown` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dST_at_PR_spelas` AS
SELECT
    d.`Positor`,
    d.`inspectedTimepoint`,
    d.`Metadata_ST_at_PR_spelas`,
    d.`ST_ID_at`,
    d.`PR_ID_spelas`,
    d.`ST_at_PR_spelas_ChangedAt`,
    d.`ST_at_PR_spelas_PositedAt`,
    d.`ST_at_PR_spelas_Positor`,
    d.`ST_at_PR_spelas_Reliability`,
    d.`ST_at_PR_spelas_Assertion`
FROM (
SELECT
    positors.`Positor`,
    tp.`inspectedTimepoint`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        `ST_at_PR_spelas_Positor` AS `positor`,
        CAST(`ST_at_PR_spelas_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`ST_at_PR_spelas`
    WHERE
        `ST_at_PR_spelas_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Positor`
JOIN (
    SELECT
        y.*,
        lead(y.`ST_at_PR_spelas_ChangedAt`) OVER (
            PARTITION BY
                y.`ST_at_PR_spelas_Positor`,
                y.`ST_ID_at`,
                y.`PR_ID_spelas`
            ORDER BY y.`ST_at_PR_spelas_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY
                        r.`ST_at_PR_spelas_Positor`,
                        r.`ST_ID_at`,
                        r.`PR_ID_spelas`,
                        r.`ST_at_PR_spelas_ChangedAt`
                    ORDER BY
                        IF(r.`ST_at_PR_spelas_Assertion` = '+', 0, 1),
                        r.`ST_at_PR_spelas_PositedAt` DESC,
                        r.`ST_at_PR_spelas_Reliability` DESC,
                        r.`ST_at_PR_spelas_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_ST_at_PR_spelas`,
                    a.`ST_at_PR_spelas_Positor`,
                    a.`ST_at_PR_spelas_PositedAt`,
                    a.`ST_at_PR_spelas_Reliability`,
                    a.`ST_at_PR_spelas_Assertion`
                FROM
                    `ties`.`ST_at_PR_spelas_Posit` p
                JOIN (
                    SELECT
                        `ST_at_PR_spelas_ID`,
                        `ST_at_PR_spelas_Positor`,
                        max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                        max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                        max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
                        max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
                    FROM
                        `ties`.`ST_at_PR_spelas_Annex`
                    GROUP BY
                        `ST_at_PR_spelas_ID`,
                        `ST_at_PR_spelas_Positor`
                ) a
                ON
                    a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
            ) r
            WHERE
                r.`ST_at_PR_spelas_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`ST_at_PR_spelas_Positor` = tp.`positor`
AND
    t.`ST_at_PR_spelas_Assertion` = '+'
AND
    t.`ST_at_PR_spelas_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
) d
;
CREATE OR REPLACE VIEW `ties`.`tAC_förälder_AC_barn_PAT_har` AS
SELECT
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Positor`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_förälder_AC_barn_PAT_har_Positor`,
                s.`AC_ID_förälder`,
                s.`AC_ID_barn`,
                s.`PAT_ID_har`
            ORDER BY
                s.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC,
                s.`AC_förälder_AC_barn_PAT_har_Reliability` DESC,
                s.`AC_förälder_AC_barn_PAT_har_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_förälder_AC_barn_PAT_har`,
                a.`AC_förälder_AC_barn_PAT_har_Positor`,
                a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
                a.`AC_förälder_AC_barn_PAT_har_Reliability`,
                a.`AC_förälder_AC_barn_PAT_har_Assertion`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
            JOIN (
                SELECT
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`,
                    max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                    max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Assertion`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Assertion`
                FROM
                    `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
                WHERE
                    `AC_förälder_AC_barn_PAT_har_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`
            ) a
            ON
                a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        ) r
    ) s
    WHERE
        s.`AC_förälder_AC_barn_PAT_har_Assertion` = COALESCE(@assertion, s.`AC_förälder_AC_barn_PAT_har_Assertion`)
) t
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`shown` = 1
AND
    t.`AC_förälder_AC_barn_PAT_har_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_förälder_AC_barn_PAT_har` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Positor`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_förälder_AC_barn_PAT_har_Positor`,
                s.`AC_ID_förälder`,
                s.`AC_ID_barn`,
                s.`PAT_ID_har`
            ORDER BY
                s.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC,
                s.`AC_förälder_AC_barn_PAT_har_Reliability` DESC,
                s.`AC_förälder_AC_barn_PAT_har_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_förälder_AC_barn_PAT_har`,
                a.`AC_förälder_AC_barn_PAT_har_Positor`,
                a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
                a.`AC_förälder_AC_barn_PAT_har_Reliability`,
                a.`AC_förälder_AC_barn_PAT_har_Assertion`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
            JOIN (
                SELECT
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`,
                    max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                    max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Assertion`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Assertion`
                FROM
                    `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
                GROUP BY
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`
            ) a
            ON
                a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        ) r
    ) s
    WHERE
        s.`AC_förälder_AC_barn_PAT_har_Assertion` = COALESCE('+', s.`AC_förälder_AC_barn_PAT_har_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_förälder_AC_barn_PAT_har_Positor`
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_förälder_AC_barn_PAT_har` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Positor`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_förälder_AC_barn_PAT_har_Positor`,
                s.`AC_ID_förälder`,
                s.`AC_ID_barn`,
                s.`PAT_ID_har`
            ORDER BY
                s.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC,
                s.`AC_förälder_AC_barn_PAT_har_Reliability` DESC,
                s.`AC_förälder_AC_barn_PAT_har_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_förälder_AC_barn_PAT_har`,
                a.`AC_förälder_AC_barn_PAT_har_Positor`,
                a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
                a.`AC_förälder_AC_barn_PAT_har_Reliability`,
                a.`AC_förälder_AC_barn_PAT_har_Assertion`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
            JOIN (
                SELECT
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`,
                    max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                    max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Assertion`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Assertion`
                FROM
                    `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
                GROUP BY
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`
            ) a
            ON
                a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        ) r
    ) s
    WHERE
        s.`AC_förälder_AC_barn_PAT_har_Assertion` = COALESCE('+', s.`AC_förälder_AC_barn_PAT_har_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_förälder_AC_barn_PAT_har_Positor`
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_förälder_AC_barn_PAT_har` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Positor`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_förälder_AC_barn_PAT_har_Positor`,
                s.`AC_ID_förälder`,
                s.`AC_ID_barn`,
                s.`PAT_ID_har`
            ORDER BY
                s.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC,
                s.`AC_förälder_AC_barn_PAT_har_Reliability` DESC,
                s.`AC_förälder_AC_barn_PAT_har_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_förälder_AC_barn_PAT_har`,
                a.`AC_förälder_AC_barn_PAT_har_Positor`,
                a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
                a.`AC_förälder_AC_barn_PAT_har_Reliability`,
                a.`AC_förälder_AC_barn_PAT_har_Assertion`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
            JOIN (
                SELECT
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`,
                    max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                    max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Assertion`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Assertion`
                FROM
                    `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
                GROUP BY
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`
            ) a
            ON
                a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        ) r
    ) s
    WHERE
        s.`AC_förälder_AC_barn_PAT_har_Assertion` = COALESCE('+', s.`AC_förälder_AC_barn_PAT_har_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_förälder_AC_barn_PAT_har_Positor`
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`tPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`PR_ID_innehåll`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`ST_ID_plats`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownST_ID_plats`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', r.`PR_innehåll_ST_plats_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_innehåll_ST_plats_EV_of_Positor`,
                    r.`PR_ID_innehåll`,
                    r.`ST_ID_plats`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                a.`PR_innehåll_ST_plats_EV_of_Positor`,
                a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                a.`PR_innehåll_ST_plats_EV_of_Assertion`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
            JOIN (
                SELECT
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`,
                    max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                    max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
                FROM
                    `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
                WHERE
                    `PR_innehåll_ST_plats_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
                GROUP BY
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`
            ) a
            ON
                a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
            WHERE
                p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`PR_innehåll_ST_plats_EV_of_Assertion` = COALESCE(@assertion, s.`PR_innehåll_ST_plats_EV_of_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`PR_innehåll_ST_plats_EV_of_ChangedAt` = s.`inEffect`
    )
) t
WHERE
    t.`shownPR_ID_innehåll` = 1
AND
    t.`shownST_ID_plats` = 1
AND
    t.`PR_innehåll_ST_plats_EV_of_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lPR_innehåll_ST_plats_EV_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`PR_ID_innehåll`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`ST_ID_plats`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownST_ID_plats`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', r.`PR_innehåll_ST_plats_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_innehåll_ST_plats_EV_of_Positor`,
                    r.`PR_ID_innehåll`,
                    r.`ST_ID_plats`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                a.`PR_innehåll_ST_plats_EV_of_Positor`,
                a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                a.`PR_innehåll_ST_plats_EV_of_Assertion`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
            JOIN (
                SELECT
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`,
                    max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                    max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
                FROM
                    `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
                GROUP BY
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`
            ) a
            ON
                a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
        ) r
    ) s
    WHERE
        s.`PR_innehåll_ST_plats_EV_of_Assertion` = COALESCE('+', s.`PR_innehåll_ST_plats_EV_of_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`PR_innehåll_ST_plats_EV_of_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`PR_innehåll_ST_plats_EV_of_Positor`
WHERE
    t.`shownPR_ID_innehåll` = 1
AND
    t.`shownST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`pPR_innehåll_ST_plats_EV_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`PR_ID_innehåll`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`ST_ID_plats`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownST_ID_plats`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', r.`PR_innehåll_ST_plats_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_innehåll_ST_plats_EV_of_Positor`,
                    r.`PR_ID_innehåll`,
                    r.`ST_ID_plats`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                a.`PR_innehåll_ST_plats_EV_of_Positor`,
                a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                a.`PR_innehåll_ST_plats_EV_of_Assertion`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
            JOIN (
                SELECT
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`,
                    max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                    max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
                FROM
                    `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
                GROUP BY
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`
            ) a
            ON
                a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
            WHERE
                p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`PR_innehåll_ST_plats_EV_of_Assertion` = COALESCE('+', s.`PR_innehåll_ST_plats_EV_of_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`PR_innehåll_ST_plats_EV_of_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`PR_innehåll_ST_plats_EV_of_Positor`
WHERE
    t.`shownPR_ID_innehåll` = 1
AND
    t.`shownST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`nPR_innehåll_ST_plats_EV_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`PR_ID_innehåll`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`ST_ID_plats`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownST_ID_plats`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', r.`PR_innehåll_ST_plats_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_innehåll_ST_plats_EV_of_Positor`,
                    r.`PR_ID_innehåll`,
                    r.`ST_ID_plats`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                a.`PR_innehåll_ST_plats_EV_of_Positor`,
                a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                a.`PR_innehåll_ST_plats_EV_of_Assertion`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
            JOIN (
                SELECT
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`,
                    max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                    max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
                FROM
                    `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
                GROUP BY
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`
            ) a
            ON
                a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
            WHERE
                p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`PR_innehåll_ST_plats_EV_of_Assertion` = COALESCE('+', s.`PR_innehåll_ST_plats_EV_of_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`PR_innehåll_ST_plats_EV_of_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`PR_innehåll_ST_plats_EV_of_Positor`
WHERE
    t.`shownPR_ID_innehåll` = 1
AND
    t.`shownST_ID_plats` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dPR_innehåll_ST_plats_EV_of` AS
SELECT
    d.`Positor`,
    d.`inspectedTimepoint`,
    d.`Metadata_PR_innehåll_ST_plats_EV_of`,
    d.`PR_ID_innehåll`,
    d.`ST_ID_plats`,
    d.`EV_ID_of`,
    d.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    d.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    d.`PR_innehåll_ST_plats_EV_of_Positor`,
    d.`PR_innehåll_ST_plats_EV_of_Reliability`,
    d.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
SELECT
    positors.`Positor`,
    tp.`inspectedTimepoint`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`,
    -- a tie without identifiers is one to one: of the posits shown at the time, the latest for each of its anchors
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`PR_ID_innehåll`
        ORDER BY
            t.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
            t.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
            t.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
            t.`PR_innehåll_ST_plats_EV_of_ID` DESC
    ) AS `shownPR_ID_innehåll`,
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`ST_ID_plats`
        ORDER BY
            t.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
            t.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
            t.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
            t.`PR_innehåll_ST_plats_EV_of_ID` DESC
    ) AS `shownST_ID_plats`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        `PR_innehåll_ST_plats_EV_of_Positor` AS `positor`,
        CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of`
    WHERE
        `PR_innehåll_ST_plats_EV_of_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Positor`
JOIN (
    SELECT
        y.*,
        lead(y.`PR_innehåll_ST_plats_EV_of_ChangedAt`) OVER (
            PARTITION BY
                y.`PR_innehåll_ST_plats_EV_of_Positor`,
                y.`PR_ID_innehåll`,
                y.`ST_ID_plats`,
                y.`EV_ID_of`
            ORDER BY y.`PR_innehåll_ST_plats_EV_of_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY
                        r.`PR_innehåll_ST_plats_EV_of_Positor`,
                        r.`PR_ID_innehåll`,
                        r.`ST_ID_plats`,
                        r.`EV_ID_of`,
                        r.`PR_innehåll_ST_plats_EV_of_ChangedAt`
                    ORDER BY
                        IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` = '+', 0, 1),
                        r.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                        r.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                        r.`PR_innehåll_ST_plats_EV_of_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                    a.`PR_innehåll_ST_plats_EV_of_Positor`,
                    a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                    a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                    a.`PR_innehåll_ST_plats_EV_of_Assertion`
                FROM
                    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
                JOIN (
                    SELECT
                        `PR_innehåll_ST_plats_EV_of_ID`,
                        `PR_innehåll_ST_plats_EV_of_Positor`,
                        max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                        max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                        max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
                        max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
                    FROM
                        `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
                    GROUP BY
                        `PR_innehåll_ST_plats_EV_of_ID`,
                        `PR_innehåll_ST_plats_EV_of_Positor`
                ) a
                ON
                    a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
            ) r
            WHERE
                r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`PR_innehåll_ST_plats_EV_of_Positor` = tp.`positor`
AND
    t.`PR_innehåll_ST_plats_EV_of_Assertion` = '+'
AND
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
) d
WHERE
    d.`shownPR_ID_innehåll` = 1
AND
    d.`shownST_ID_plats` = 1
;
-- NATURAL KEYS -------------------------------------------------------------------------------------------------------
--
-- A natural key is a route in the model: the values that identify an anchor or a nexus, reached from it through its
-- attributes, its roles and ties (see naturalKeys() in Helpers.js for the rules a route follows). For each route of
-- each anchor and nexus there is
--
--   key_<anchor or nexus>_<route>          the key of every identity, from the latest values, with one column for
--                                          each value; a value with a checksum is followed by the checksum, which is
--                                          what it is matched on
--   pkey_<anchor or nexus>_<route>         the key of every identity at @changingTimepoint, from the point-in-time
--                                          perspectives, for a route that passes something historized, since its key
--                                          can change (on other databases a function that takes the time)
--   ic_key_<anchor or nexus>_<route>       the keys that more than one identity has, and the identities that have
--                                          more than one key; part of IntegrityViolations
--
-- Nothing makes a key unique, so a lookup through a key view can find more than one identity when ic_key_ is not empty.
-- Every key is per positor, as the perspectives are.
--
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_ST_Scen_1st` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_LOC_Scen_Plats` AS `ST_LOC_Scen_Plats`,
    `ST`.`ST_LOC_Checksum` AS `ST_LOC_Checksum`
FROM
    `anchors`.`lST_Scen` `ST`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_ST_Scen_1st` AS
SELECT
    'key_ST_Scen_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_LOC_Checksum', CAST(`ST_LOC_Checksum` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `anchors`.`key_ST_Scen_1st`
WHERE
    `ST_LOC_Checksum` IS NOT NULL
GROUP BY
    `Positor`,
    `ST_LOC_Checksum`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Scen_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_ST_Scen_1st`
GROUP BY
    `Positor`,
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 2nd key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_ST_Scen_2nd` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_NAM_Scen_Namn` AS `ST_NAM_Scen_Namn`
FROM
    `anchors`.`lST_Scen` `ST`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 2nd key of ST_Scen at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`pkey_ST_Scen_2nd` AS
SELECT
    `ST`.`Positor` AS `Positor`,
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_NAM_Scen_Namn` AS `ST_NAM_Scen_Namn`
FROM
    `anchors`.`pST_Scen` `ST`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 2nd key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_ST_Scen_2nd` AS
SELECT
    'key_ST_Scen_2nd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_NAM_Scen_Namn', CAST(`ST_NAM_Scen_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `anchors`.`key_ST_Scen_2nd`
WHERE
    `ST_NAM_Scen_Namn` IS NOT NULL
GROUP BY
    `Positor`,
    `ST_NAM_Scen_Namn`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Scen_2nd',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_ST_Scen_2nd`
GROUP BY
    `Positor`,
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of AC_Skådespelare
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_AC_Skådespelare_1st` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `AC`.`AC_NAM_Skådespelare_Namn` AS `AC_NAM_Skådespelare_Namn`
FROM
    `anchors`.`lAC_Skådespelare` `AC`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 1st key of AC_Skådespelare at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`pkey_AC_Skådespelare_1st` AS
SELECT
    `AC`.`Positor` AS `Positor`,
    `AC`.`AC_ID` AS `AC_ID`,
    `AC`.`AC_NAM_Skådespelare_Namn` AS `AC_NAM_Skådespelare_Namn`
FROM
    `anchors`.`pAC_Skådespelare` `AC`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of AC_Skådespelare
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_AC_Skådespelare_1st` AS
SELECT
    'key_AC_Skådespelare_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'AC_NAM_Skådespelare_Namn', CAST(`AC_NAM_Skådespelare_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `AC_ID`) AS `Occurrences`
FROM
    `anchors`.`key_AC_Skådespelare_1st`
WHERE
    `AC_NAM_Skådespelare_Namn` IS NOT NULL
GROUP BY
    `Positor`,
    `AC_NAM_Skådespelare_Namn`
HAVING
    COUNT(DISTINCT `AC_ID`) > 1
UNION ALL
SELECT
    'key_AC_Skådespelare_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'AC_ID', CAST(`AC_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_AC_Skådespelare_1st`
GROUP BY
    `Positor`,
    `AC_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of PR_Föreställning
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_PR_Föreställning_1st` AS
SELECT
    `PR`.`Positor` AS `Positor`,
    `PR`.`PR_ID` AS `PR_ID`,
    `PR`.`PR_NAM_Föreställning_Namn` AS `PR_NAM_Föreställning_Namn`
FROM
    `anchors`.`lPR_Föreställning` `PR`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of PR_Föreställning
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_PR_Föreställning_1st` AS
SELECT
    'key_PR_Föreställning_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'PR_NAM_Föreställning_Namn', CAST(`PR_NAM_Föreställning_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `PR_ID`) AS `Occurrences`
FROM
    `anchors`.`key_PR_Föreställning_1st`
WHERE
    `PR_NAM_Föreställning_Namn` IS NOT NULL
GROUP BY
    `Positor`,
    `PR_NAM_Föreställning_Namn`
HAVING
    COUNT(DISTINCT `PR_ID`) > 1
UNION ALL
SELECT
    'key_PR_Föreställning_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'PR_ID', CAST(`PR_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_PR_Föreställning_1st`
GROUP BY
    `Positor`,
    `PR_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of EV_Händelse
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`key_EV_Händelse_1st` AS
SELECT
    `EV`.`Positor` AS `Positor`,
    `EV`.`EV_ID` AS `EV_ID`,
    `EV`.`EV_DAT_Händelse_Datum` AS `EV_DAT_Händelse_Datum`,
    `s2`.`ST_LOC_Scen_Plats` AS `hölls_ST_LOC_Scen_Plats`,
    `s2`.`ST_LOC_Checksum` AS `hölls_ST_LOC_Checksum`,
    `s4`.`PR_NAM_Föreställning_Namn` AS `spelades_PR_NAM_Föreställning_Namn`
FROM
    `nexuses`.`lEV_Händelse` `EV`
LEFT JOIN
    `anchors`.`lST_Scen` `s2`
ON
    `s2`.`ST_ID` = `EV`.`ST_ID_hölls`
AND
    `s2`.`Positor` = `EV`.`Positor`
LEFT JOIN
    `anchors`.`lPR_Föreställning` `s4`
ON
    `s4`.`PR_ID` = `EV`.`PR_ID_spelades`
AND
    `s4`.`Positor` = `EV`.`Positor`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of EV_Händelse
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`ic_key_EV_Händelse_1st` AS
SELECT
    'key_EV_Händelse_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'EV_DAT_Händelse_Datum', CAST(`EV_DAT_Händelse_Datum` AS VARCHAR),
        'hölls_ST_LOC_Checksum', CAST(`hölls_ST_LOC_Checksum` AS VARCHAR),
        'spelades_PR_NAM_Föreställning_Namn', CAST(`spelades_PR_NAM_Föreställning_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `EV_ID`) AS `Occurrences`
FROM
    `nexuses`.`key_EV_Händelse_1st`
WHERE
    `EV_DAT_Händelse_Datum` IS NOT NULL
AND
    `hölls_ST_LOC_Checksum` IS NOT NULL
AND
    `spelades_PR_NAM_Föreställning_Namn` IS NOT NULL
GROUP BY
    `Positor`,
    `EV_DAT_Händelse_Datum`,
    `hölls_ST_LOC_Checksum`,
    `spelades_PR_NAM_Föreställning_Namn`
HAVING
    COUNT(DISTINCT `EV_ID`) > 1
UNION ALL
SELECT
    'key_EV_Händelse_1st',
    'more than one natural key',
    CAST(json_object(
        'Positor', CAST(`Positor` AS VARCHAR),
        'EV_ID', CAST(`EV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `nexuses`.`key_EV_Händelse_1st`
GROUP BY
    `Positor`,
    `EV_ID`
HAVING
    COUNT(*) > 1;
-- INTEGRITY CHECKS ---------------------------------------------------------------------------------------------------
--
-- Every table is a Primary Key table, so a key is never stored twice: a row with a key that is there already replaces
-- it. StarRocks does not enforce the unique and foreign keys that the tables declare in their properties, which only tell
-- the optimizer what it may assume. A violation is therefore not an error, but wrong results. Every table that declares
-- something that can be broken has a view, ic_<table>, that returns the rows that break it:
--
--   duplicate unique key                          the value of a knot, or the identity of a posit, more than once; in a
--                                                 posit table also the same value (the same roles) at the same changing
--                                                 time, and the same anchor of a tie that is one to one
--   no row in <table> for <column>                a reference to a row that does not exist
--
-- In a concurrent-reliance-temporal model an attribute and a tie are a posit table and an annex table, each with a view
-- (ic_<posit table>, ic_<annex table>), and a third view, ic_<attribute or tie>, for what the two say together:
--
--   temporal duplicate                            two annex rows of the same assertion for the same entity, changing
--                                                 time, positing time and positor (in a model with decisiveness and
--                                                 entity integrity)
--   more than one assertion at a time             a positor that has asserted more than one posit for the same entity
--                                                 (the identifiers of a tie) and changing time at a positing time,
--                                                 positive or negative, where decisiveness says one
--   assertions that contradict at a time          the same without decisiveness: the reliabilities of what a positor
--                                                 asserts add up to more than one, a positive one as it is and a
--                                                 negative one as one plus it, which is the non-contradiction of
--                                                 transitional modeling
--   restatement                                   in an attribute or a tie that may not store them, a value that the
--                                                 positor asserts at the changing time after the one that has it already
--
-- A view that returns nothing has nothing wrong. IntegrityViolations is all of them together; it reads every table.
-- It also has the checks of the natural keys, ic_key_<anchor or nexus>_<route>, which are made with the keys: a key
-- that more than one identity has (duplicate natural key), and an identity with more than one key (more than one
-- natural key).
--
--   Construct     the table
--   Violation     what is wrong
--   ViolationKey  the key of the rows, as a JSON object of column and value (as text: a date or time cannot be a JSON value)
--   Occurrences   how many rows
--
-- The orphan checks join to the table that is referred to and look for the rows without a match. They use a
-- column of the referred table in the WHERE clause, so a foreign key cannot make the optimizer drop the join.
--
-- The checks of a declared unique key count with a window, not with a GROUP BY. The optimizer takes a declared unique key
-- to be true, so a GROUP BY of it is one row for each group, and COUNT(*) is 1: the check would find nothing, whatever is
-- stored. A window is not changed so, and of each group that is there more than once, the first row is shown.
--
-- PAT_Föräldratyp integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_PAT_Föräldratyp` AS
SELECT
    'PAT_Föräldratyp' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PAT_Föräldratyp', CAST(d.`PAT_Föräldratyp` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PAT_Föräldratyp`,
        COUNT(*) OVER (PARTITION BY `PAT_Föräldratyp`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PAT_Föräldratyp` ORDER BY `PAT_ID`) AS `occurrence`
    FROM
        `knots`.`PAT_Föräldratyp`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- GEN_Kön integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_GEN_Kön` AS
SELECT
    'GEN_Kön' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('GEN_Checksum', CAST(d.`GEN_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `GEN_Checksum`,
        COUNT(*) OVER (PARTITION BY `GEN_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `GEN_Checksum` ORDER BY `GEN_ID`) AS `occurrence`
    FROM
        `knots`.`GEN_Kön`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- PLV_Yrkesnivå integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_PLV_Yrkesnivå` AS
SELECT
    'PLV_Yrkesnivå' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PLV_Checksum', CAST(d.`PLV_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PLV_Checksum`,
        COUNT(*) OVER (PARTITION BY `PLV_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PLV_Checksum` ORDER BY `PLV_ID`) AS `occurrence`
    FROM
        `knots`.`PLV_Yrkesnivå`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- UTL_Utnyttjande integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_UTL_Utnyttjande` AS
SELECT
    'UTL_Utnyttjande' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('UTL_Utnyttjande', CAST(d.`UTL_Utnyttjande` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `UTL_Utnyttjande`,
        COUNT(*) OVER (PARTITION BY `UTL_Utnyttjande`) AS `occurrences`,
        row_number() OVER (PARTITION BY `UTL_Utnyttjande` ORDER BY `UTL_ID`) AS `occurrence`
    FROM
        `knots`.`UTL_Utnyttjande`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- ONG_Pågående integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_ONG_Pågående` AS
SELECT
    'ONG_Pågående' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ONG_Pågående', CAST(d.`ONG_Pågående` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ONG_Pågående`,
        COUNT(*) OVER (PARTITION BY `ONG_Pågående`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ONG_Pågående` ORDER BY `ONG_ID`) AS `occurrence`
    FROM
        `knots`.`ONG_Pågående`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- RAT_Betyg integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_RAT_Betyg` AS
SELECT
    'RAT_Betyg' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('RAT_Checksum', CAST(d.`RAT_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `RAT_Checksum`,
        COUNT(*) OVER (PARTITION BY `RAT_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `RAT_Checksum` ORDER BY `RAT_ID`) AS `occurrence`
    FROM
        `knots`.`RAT_Betyg`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- ETY_Händelsetyp integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_ETY_Händelsetyp` AS
SELECT
    'ETY_Händelsetyp' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ETY_Checksum', CAST(d.`ETY_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ETY_Checksum`,
        COUNT(*) OVER (PARTITION BY `ETY_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ETY_Checksum` ORDER BY `ETY_ID`) AS `occurrence`
    FROM
        `knots`.`ETY_Händelsetyp`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- EV_Händelse integrity -------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`ic_EV_Händelse` AS
SELECT
    'EV_Händelse' AS `Construct`,
    'no row in ST_Scen for ST_ID_hölls' AS `Violation`,
    CAST(json_object('ST_ID_hölls', CAST(c.`ST_ID_hölls` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Händelse` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_ID_hölls`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_hölls`
UNION ALL
SELECT
    'EV_Händelse' AS `Construct`,
    'no row in PR_Föreställning for PR_ID_spelades' AS `Violation`,
    CAST(json_object('PR_ID_spelades', CAST(c.`PR_ID_spelades` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Händelse` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_spelades`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_spelades`
UNION ALL
SELECT
    'EV_Händelse' AS `Construct`,
    'no row in ETY_Händelsetyp for ETY_ID_of' AS `Violation`,
    CAST(json_object('ETY_ID_of', CAST(c.`ETY_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Händelse` c
LEFT JOIN
    `knots`.`ETY_Händelsetyp` p
ON
    p.`ETY_ID` = c.`ETY_ID_of`
WHERE
    p.`ETY_ID` IS NULL
GROUP BY
    c.`ETY_ID_of`
;
-- EV_DAT_Händelse_Datum_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Händelse_Datum_Posit` AS
SELECT
    'EV_DAT_Händelse_Datum_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_DAT_ID', CAST(d.`EV_DAT_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_DAT_ID`,
        COUNT(*) OVER (PARTITION BY `EV_DAT_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_DAT_ID` ORDER BY `EV_DAT_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_DAT_Händelse_Datum_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_DAT_Händelse_Datum_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_DAT_EV_ID', CAST(`EV_DAT_EV_ID` AS VARCHAR),
        'EV_DAT_Händelse_Datum', CAST(`EV_DAT_Händelse_Datum` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Posit`
GROUP BY
    `EV_DAT_EV_ID`,
    `EV_DAT_Händelse_Datum`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_DAT_Händelse_Datum_Posit',
    'no row in EV_Händelse for EV_DAT_EV_ID',
    CAST(json_object('EV_DAT_EV_ID', CAST(c.`EV_DAT_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_DAT_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_DAT_EV_ID`
;
-- EV_DAT_Händelse_Datum_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Händelse_Datum_Annex` AS
SELECT
    'EV_DAT_Händelse_Datum_Annex' AS `Construct`,
    'no row in EV_DAT_Händelse_Datum_Posit for EV_DAT_ID' AS `Violation`,
    CAST(json_object('EV_DAT_ID', CAST(c.`EV_DAT_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Händelse_Datum_Annex` c
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum_Posit` p
ON
    p.`EV_DAT_ID` = c.`EV_DAT_ID`
WHERE
    p.`EV_DAT_ID` IS NULL
GROUP BY
    c.`EV_DAT_ID`
;
-- EV_DAT_Händelse_Datum integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Händelse_Datum` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_DAT_Händelse_Datum' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_DAT_Assertion', CAST(`EV_DAT_Assertion` AS VARCHAR),
        'EV_DAT_EV_ID', CAST(`EV_DAT_EV_ID` AS VARCHAR),
        'EV_DAT_PositedAt', CAST(`EV_DAT_PositedAt` AS VARCHAR),
        'EV_DAT_Positor', CAST(`EV_DAT_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Händelse_Datum`
GROUP BY
    `EV_DAT_Assertion`,
    `EV_DAT_EV_ID`,
    `EV_DAT_PositedAt`,
    `EV_DAT_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_DAT_Händelse_Datum' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_DAT_Positor', CAST(s.`EV_DAT_Positor` AS VARCHAR),
        'EV_DAT_EV_ID', CAST(s.`EV_DAT_EV_ID` AS VARCHAR),
        'EV_DAT_PositedAt', CAST(s.`EV_DAT_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_DAT_Positor`,
        c.`EV_DAT_EV_ID`,
        c.`EV_DAT_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_DAT_Positor`,
                c.`EV_DAT_EV_ID`
            ORDER BY
                c.`EV_DAT_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_DAT_Positor`,
                c.`EV_DAT_EV_ID`
            ORDER BY
                c.`EV_DAT_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_DAT_Positor`,
            a.`EV_DAT_EV_ID`,
            a.`EV_DAT_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_DAT_ID`, a.`EV_DAT_Positor` ORDER BY a.`EV_DAT_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_DAT_ID`, a.`EV_DAT_Positor` ORDER BY a.`EV_DAT_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_DAT_ID`,
                `EV_DAT_Positor`,
                `EV_DAT_EV_ID`,
                `EV_DAT_PositedAt`,
                IF(`EV_DAT_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_DAT_Assertion`
                    WHEN '+' THEN `EV_DAT_Reliability`
                    WHEN '-' THEN 1 + `EV_DAT_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_DAT_Händelse_Datum`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_DAT_Positor`,
    s.`EV_DAT_EV_ID`,
    s.`EV_DAT_PositedAt`,
    s.`asserted`
;
-- EV_AUD_Händelse_Publik_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Händelse_Publik_Posit` AS
SELECT
    'EV_AUD_Händelse_Publik_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_AUD_ID', CAST(d.`EV_AUD_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_AUD_ID`,
        COUNT(*) OVER (PARTITION BY `EV_AUD_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_AUD_ID` ORDER BY `EV_AUD_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_AUD_Händelse_Publik_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_AUD_Händelse_Publik_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_AUD_EV_ID', CAST(`EV_AUD_EV_ID` AS VARCHAR),
        'EV_AUD_Händelse_Publik', CAST(`EV_AUD_Händelse_Publik` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Posit`
GROUP BY
    `EV_AUD_EV_ID`,
    `EV_AUD_Händelse_Publik`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_AUD_Händelse_Publik_Posit',
    'no row in EV_Händelse for EV_AUD_EV_ID',
    CAST(json_object('EV_AUD_EV_ID', CAST(c.`EV_AUD_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_AUD_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_AUD_EV_ID`
;
-- EV_AUD_Händelse_Publik_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Händelse_Publik_Annex` AS
SELECT
    'EV_AUD_Händelse_Publik_Annex' AS `Construct`,
    'no row in EV_AUD_Händelse_Publik_Posit for EV_AUD_ID' AS `Violation`,
    CAST(json_object('EV_AUD_ID', CAST(c.`EV_AUD_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Händelse_Publik_Annex` c
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik_Posit` p
ON
    p.`EV_AUD_ID` = c.`EV_AUD_ID`
WHERE
    p.`EV_AUD_ID` IS NULL
GROUP BY
    c.`EV_AUD_ID`
;
-- EV_AUD_Händelse_Publik integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Händelse_Publik` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_AUD_Händelse_Publik' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_AUD_Assertion', CAST(`EV_AUD_Assertion` AS VARCHAR),
        'EV_AUD_EV_ID', CAST(`EV_AUD_EV_ID` AS VARCHAR),
        'EV_AUD_PositedAt', CAST(`EV_AUD_PositedAt` AS VARCHAR),
        'EV_AUD_Positor', CAST(`EV_AUD_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Händelse_Publik`
GROUP BY
    `EV_AUD_Assertion`,
    `EV_AUD_EV_ID`,
    `EV_AUD_PositedAt`,
    `EV_AUD_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_AUD_Händelse_Publik' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_AUD_Positor', CAST(s.`EV_AUD_Positor` AS VARCHAR),
        'EV_AUD_EV_ID', CAST(s.`EV_AUD_EV_ID` AS VARCHAR),
        'EV_AUD_PositedAt', CAST(s.`EV_AUD_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_AUD_Positor`,
        c.`EV_AUD_EV_ID`,
        c.`EV_AUD_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_AUD_Positor`,
                c.`EV_AUD_EV_ID`
            ORDER BY
                c.`EV_AUD_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_AUD_Positor`,
                c.`EV_AUD_EV_ID`
            ORDER BY
                c.`EV_AUD_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_AUD_Positor`,
            a.`EV_AUD_EV_ID`,
            a.`EV_AUD_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_AUD_ID`, a.`EV_AUD_Positor` ORDER BY a.`EV_AUD_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_AUD_ID`, a.`EV_AUD_Positor` ORDER BY a.`EV_AUD_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_AUD_ID`,
                `EV_AUD_Positor`,
                `EV_AUD_EV_ID`,
                `EV_AUD_PositedAt`,
                IF(`EV_AUD_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_AUD_Assertion`
                    WHEN '+' THEN `EV_AUD_Reliability`
                    WHEN '-' THEN 1 + `EV_AUD_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_AUD_Händelse_Publik`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_AUD_Positor`,
    s.`EV_AUD_EV_ID`,
    s.`EV_AUD_PositedAt`,
    s.`asserted`
;
-- EV_REV_Händelse_Intäkt_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Händelse_Intäkt_Posit` AS
SELECT
    'EV_REV_Händelse_Intäkt_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_REV_ID', CAST(d.`EV_REV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_REV_ID`,
        COUNT(*) OVER (PARTITION BY `EV_REV_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_REV_ID` ORDER BY `EV_REV_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_REV_Händelse_Intäkt_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_REV_Händelse_Intäkt_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_REV_EV_ID', CAST(`EV_REV_EV_ID` AS VARCHAR),
        'EV_REV_Händelse_Intäkt', CAST(`EV_REV_Händelse_Intäkt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Posit`
GROUP BY
    `EV_REV_EV_ID`,
    `EV_REV_Händelse_Intäkt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_REV_Händelse_Intäkt_Posit',
    'no row in EV_Händelse for EV_REV_EV_ID',
    CAST(json_object('EV_REV_EV_ID', CAST(c.`EV_REV_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_REV_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_REV_EV_ID`
;
-- EV_REV_Händelse_Intäkt_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Händelse_Intäkt_Annex` AS
SELECT
    'EV_REV_Händelse_Intäkt_Annex' AS `Construct`,
    'no row in EV_REV_Händelse_Intäkt_Posit for EV_REV_ID' AS `Violation`,
    CAST(json_object('EV_REV_ID', CAST(c.`EV_REV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt_Annex` c
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt_Posit` p
ON
    p.`EV_REV_ID` = c.`EV_REV_ID`
WHERE
    p.`EV_REV_ID` IS NULL
GROUP BY
    c.`EV_REV_ID`
;
-- EV_REV_Händelse_Intäkt integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Händelse_Intäkt` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_REV_Händelse_Intäkt' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_REV_Assertion', CAST(`EV_REV_Assertion` AS VARCHAR),
        'EV_REV_EV_ID', CAST(`EV_REV_EV_ID` AS VARCHAR),
        'EV_REV_PositedAt', CAST(`EV_REV_PositedAt` AS VARCHAR),
        'EV_REV_Positor', CAST(`EV_REV_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt`
GROUP BY
    `EV_REV_Assertion`,
    `EV_REV_EV_ID`,
    `EV_REV_PositedAt`,
    `EV_REV_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_REV_Händelse_Intäkt' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_REV_Positor', CAST(s.`EV_REV_Positor` AS VARCHAR),
        'EV_REV_EV_ID', CAST(s.`EV_REV_EV_ID` AS VARCHAR),
        'EV_REV_PositedAt', CAST(s.`EV_REV_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_REV_Positor`,
        c.`EV_REV_EV_ID`,
        c.`EV_REV_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_REV_Positor`,
                c.`EV_REV_EV_ID`
            ORDER BY
                c.`EV_REV_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_REV_Positor`,
                c.`EV_REV_EV_ID`
            ORDER BY
                c.`EV_REV_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_REV_Positor`,
            a.`EV_REV_EV_ID`,
            a.`EV_REV_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_REV_ID`, a.`EV_REV_Positor` ORDER BY a.`EV_REV_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_REV_ID`, a.`EV_REV_Positor` ORDER BY a.`EV_REV_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_REV_ID`,
                `EV_REV_Positor`,
                `EV_REV_EV_ID`,
                `EV_REV_PositedAt`,
                IF(`EV_REV_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_REV_Assertion`
                    WHEN '+' THEN `EV_REV_Reliability`
                    WHEN '-' THEN 1 + `EV_REV_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_REV_Händelse_Intäkt`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_REV_Positor`,
    s.`EV_REV_EV_ID`,
    s.`EV_REV_PositedAt`,
    s.`asserted`
;
-- EV_STA_Händelse_Status_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Händelse_Status_Posit` AS
SELECT
    'EV_STA_Händelse_Status_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_STA_ID', CAST(d.`EV_STA_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_STA_ID`,
        COUNT(*) OVER (PARTITION BY `EV_STA_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_STA_ID` ORDER BY `EV_STA_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_STA_Händelse_Status_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_STA_Händelse_Status_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_STA_EV_ID', CAST(`EV_STA_EV_ID` AS VARCHAR),
        'EV_STA_ChangedAt', CAST(`EV_STA_ChangedAt` AS VARCHAR),
        'EV_STA_Händelse_Status', CAST(`EV_STA_Händelse_Status` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit`
GROUP BY
    `EV_STA_EV_ID`,
    `EV_STA_ChangedAt`,
    `EV_STA_Händelse_Status`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_STA_Händelse_Status_Posit',
    'no row in EV_Händelse for EV_STA_EV_ID',
    CAST(json_object('EV_STA_EV_ID', CAST(c.`EV_STA_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_STA_Händelse_Status_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_STA_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_STA_EV_ID`
;
-- EV_STA_Händelse_Status_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Händelse_Status_Annex` AS
SELECT
    'EV_STA_Händelse_Status_Annex' AS `Construct`,
    'no row in EV_STA_Händelse_Status_Posit for EV_STA_ID' AS `Violation`,
    CAST(json_object('EV_STA_ID', CAST(c.`EV_STA_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_STA_Händelse_Status_Annex` c
LEFT JOIN
    `attributes`.`EV_STA_Händelse_Status_Posit` p
ON
    p.`EV_STA_ID` = c.`EV_STA_ID`
WHERE
    p.`EV_STA_ID` IS NULL
GROUP BY
    c.`EV_STA_ID`
;
-- EV_STA_Händelse_Status integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Händelse_Status` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_STA_Händelse_Status' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_STA_Assertion', CAST(`EV_STA_Assertion` AS VARCHAR),
        'EV_STA_EV_ID', CAST(`EV_STA_EV_ID` AS VARCHAR),
        'EV_STA_ChangedAt', CAST(`EV_STA_ChangedAt` AS VARCHAR),
        'EV_STA_PositedAt', CAST(`EV_STA_PositedAt` AS VARCHAR),
        'EV_STA_Positor', CAST(`EV_STA_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_STA_Händelse_Status`
GROUP BY
    `EV_STA_Assertion`,
    `EV_STA_EV_ID`,
    `EV_STA_ChangedAt`,
    `EV_STA_PositedAt`,
    `EV_STA_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_STA_Händelse_Status' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_STA_Positor', CAST(s.`EV_STA_Positor` AS VARCHAR),
        'EV_STA_EV_ID', CAST(s.`EV_STA_EV_ID` AS VARCHAR),
        'EV_STA_ChangedAt', CAST(s.`EV_STA_ChangedAt` AS VARCHAR),
        'EV_STA_PositedAt', CAST(s.`EV_STA_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_STA_Positor`,
        c.`EV_STA_EV_ID`,
        c.`EV_STA_ChangedAt`,
        c.`EV_STA_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_STA_Positor`,
                c.`EV_STA_EV_ID`,
                c.`EV_STA_ChangedAt`
            ORDER BY
                c.`EV_STA_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_STA_Positor`,
                c.`EV_STA_EV_ID`,
                c.`EV_STA_ChangedAt`
            ORDER BY
                c.`EV_STA_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_STA_Positor`,
            a.`EV_STA_EV_ID`,
            a.`EV_STA_ChangedAt`,
            a.`EV_STA_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_STA_ID`, a.`EV_STA_Positor` ORDER BY a.`EV_STA_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_STA_ID`, a.`EV_STA_Positor` ORDER BY a.`EV_STA_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_STA_ID`,
                `EV_STA_Positor`,
                `EV_STA_EV_ID`,
                `EV_STA_ChangedAt`,
                `EV_STA_PositedAt`,
                IF(`EV_STA_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_STA_Assertion`
                    WHEN '+' THEN `EV_STA_Reliability`
                    WHEN '-' THEN 1 + `EV_STA_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_STA_Händelse_Status`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_STA_Positor`,
    s.`EV_STA_EV_ID`,
    s.`EV_STA_ChangedAt`,
    s.`EV_STA_PositedAt`,
    s.`asserted`
;
-- EV_UTL_Händelse_Utnyttjande_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Händelse_Utnyttjande_Posit` AS
SELECT
    'EV_UTL_Händelse_Utnyttjande_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_UTL_ID', CAST(d.`EV_UTL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_UTL_ID`,
        COUNT(*) OVER (PARTITION BY `EV_UTL_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_UTL_ID` ORDER BY `EV_UTL_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_UTL_Händelse_Utnyttjande_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_UTL_EV_ID', CAST(`EV_UTL_EV_ID` AS VARCHAR),
        'EV_UTL_UTL_ID', CAST(`EV_UTL_UTL_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit`
GROUP BY
    `EV_UTL_EV_ID`,
    `EV_UTL_UTL_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_UTL_Händelse_Utnyttjande_Posit',
    'no row in EV_Händelse for EV_UTL_EV_ID',
    CAST(json_object('EV_UTL_EV_ID', CAST(c.`EV_UTL_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_UTL_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_UTL_EV_ID`
UNION ALL
SELECT
    'EV_UTL_Händelse_Utnyttjande_Posit',
    'no row in UTL_Utnyttjande for EV_UTL_UTL_ID',
    CAST(json_object('EV_UTL_UTL_ID', CAST(c.`EV_UTL_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`EV_UTL_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_UTL_ID`
;
-- EV_UTL_Händelse_Utnyttjande_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Händelse_Utnyttjande_Annex` AS
SELECT
    'EV_UTL_Händelse_Utnyttjande_Annex' AS `Construct`,
    'no row in EV_UTL_Händelse_Utnyttjande_Posit for EV_UTL_ID' AS `Violation`,
    CAST(json_object('EV_UTL_ID', CAST(c.`EV_UTL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Annex` c
LEFT JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande_Posit` p
ON
    p.`EV_UTL_ID` = c.`EV_UTL_ID`
WHERE
    p.`EV_UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_ID`
;
-- EV_UTL_Händelse_Utnyttjande integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Händelse_Utnyttjande` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_UTL_Händelse_Utnyttjande' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_UTL_Assertion', CAST(`EV_UTL_Assertion` AS VARCHAR),
        'EV_UTL_EV_ID', CAST(`EV_UTL_EV_ID` AS VARCHAR),
        'EV_UTL_PositedAt', CAST(`EV_UTL_PositedAt` AS VARCHAR),
        'EV_UTL_Positor', CAST(`EV_UTL_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande`
GROUP BY
    `EV_UTL_Assertion`,
    `EV_UTL_EV_ID`,
    `EV_UTL_PositedAt`,
    `EV_UTL_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_UTL_Händelse_Utnyttjande' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_UTL_Positor', CAST(s.`EV_UTL_Positor` AS VARCHAR),
        'EV_UTL_EV_ID', CAST(s.`EV_UTL_EV_ID` AS VARCHAR),
        'EV_UTL_PositedAt', CAST(s.`EV_UTL_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_UTL_Positor`,
        c.`EV_UTL_EV_ID`,
        c.`EV_UTL_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_UTL_Positor`,
                c.`EV_UTL_EV_ID`
            ORDER BY
                c.`EV_UTL_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_UTL_Positor`,
                c.`EV_UTL_EV_ID`
            ORDER BY
                c.`EV_UTL_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_UTL_Positor`,
            a.`EV_UTL_EV_ID`,
            a.`EV_UTL_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_UTL_ID`, a.`EV_UTL_Positor` ORDER BY a.`EV_UTL_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_UTL_ID`, a.`EV_UTL_Positor` ORDER BY a.`EV_UTL_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_UTL_ID`,
                `EV_UTL_Positor`,
                `EV_UTL_EV_ID`,
                `EV_UTL_PositedAt`,
                IF(`EV_UTL_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_UTL_Assertion`
                    WHEN '+' THEN `EV_UTL_Reliability`
                    WHEN '-' THEN 1 + `EV_UTL_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_UTL_Händelse_Utnyttjande`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_UTL_Positor`,
    s.`EV_UTL_EV_ID`,
    s.`EV_UTL_PositedAt`,
    s.`asserted`
;
-- EV_LVL_Händelse_Level_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Händelse_Level_Posit` AS
SELECT
    'EV_LVL_Händelse_Level_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_LVL_ID', CAST(d.`EV_LVL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_LVL_ID`,
        COUNT(*) OVER (PARTITION BY `EV_LVL_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_LVL_ID` ORDER BY `EV_LVL_EV_ID`) AS `occurrence`
    FROM
        `attributes`.`EV_LVL_Händelse_Level_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_LVL_Händelse_Level_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_LVL_EV_ID', CAST(`EV_LVL_EV_ID` AS VARCHAR),
        'EV_LVL_ChangedAt', CAST(`EV_LVL_ChangedAt` AS VARCHAR),
        'EV_LVL_PLV_ID', CAST(`EV_LVL_PLV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit`
GROUP BY
    `EV_LVL_EV_ID`,
    `EV_LVL_ChangedAt`,
    `EV_LVL_PLV_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_LVL_Händelse_Level_Posit',
    'no row in EV_Händelse for EV_LVL_EV_ID',
    CAST(json_object('EV_LVL_EV_ID', CAST(c.`EV_LVL_EV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_LVL_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_LVL_EV_ID`
UNION ALL
SELECT
    'EV_LVL_Händelse_Level_Posit',
    'no row in PLV_Yrkesnivå for EV_LVL_PLV_ID',
    CAST(json_object('EV_LVL_PLV_ID', CAST(c.`EV_LVL_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Händelse_Level_Posit` c
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` p
ON
    p.`PLV_ID` = c.`EV_LVL_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`EV_LVL_PLV_ID`
;
-- EV_LVL_Händelse_Level_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Händelse_Level_Annex` AS
SELECT
    'EV_LVL_Händelse_Level_Annex' AS `Construct`,
    'no row in EV_LVL_Händelse_Level_Posit for EV_LVL_ID' AS `Violation`,
    CAST(json_object('EV_LVL_ID', CAST(c.`EV_LVL_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_LVL_Händelse_Level_Annex` c
LEFT JOIN
    `attributes`.`EV_LVL_Händelse_Level_Posit` p
ON
    p.`EV_LVL_ID` = c.`EV_LVL_ID`
WHERE
    p.`EV_LVL_ID` IS NULL
GROUP BY
    c.`EV_LVL_ID`
;
-- EV_LVL_Händelse_Level integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Händelse_Level` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_LVL_Händelse_Level' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_LVL_Assertion', CAST(`EV_LVL_Assertion` AS VARCHAR),
        'EV_LVL_EV_ID', CAST(`EV_LVL_EV_ID` AS VARCHAR),
        'EV_LVL_ChangedAt', CAST(`EV_LVL_ChangedAt` AS VARCHAR),
        'EV_LVL_PositedAt', CAST(`EV_LVL_PositedAt` AS VARCHAR),
        'EV_LVL_Positor', CAST(`EV_LVL_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_LVL_Händelse_Level`
GROUP BY
    `EV_LVL_Assertion`,
    `EV_LVL_EV_ID`,
    `EV_LVL_ChangedAt`,
    `EV_LVL_PositedAt`,
    `EV_LVL_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'EV_LVL_Händelse_Level' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_LVL_Positor', CAST(s.`EV_LVL_Positor` AS VARCHAR),
        'EV_LVL_EV_ID', CAST(s.`EV_LVL_EV_ID` AS VARCHAR),
        'EV_LVL_ChangedAt', CAST(s.`EV_LVL_ChangedAt` AS VARCHAR),
        'EV_LVL_PositedAt', CAST(s.`EV_LVL_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_LVL_Positor`,
        c.`EV_LVL_EV_ID`,
        c.`EV_LVL_ChangedAt`,
        c.`EV_LVL_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_LVL_Positor`,
                c.`EV_LVL_EV_ID`,
                c.`EV_LVL_ChangedAt`
            ORDER BY
                c.`EV_LVL_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_LVL_Positor`,
                c.`EV_LVL_EV_ID`,
                c.`EV_LVL_ChangedAt`
            ORDER BY
                c.`EV_LVL_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_LVL_Positor`,
            a.`EV_LVL_EV_ID`,
            a.`EV_LVL_ChangedAt`,
            a.`EV_LVL_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_LVL_ID`, a.`EV_LVL_Positor` ORDER BY a.`EV_LVL_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_LVL_ID`, a.`EV_LVL_Positor` ORDER BY a.`EV_LVL_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_LVL_ID`,
                `EV_LVL_Positor`,
                `EV_LVL_EV_ID`,
                `EV_LVL_ChangedAt`,
                `EV_LVL_PositedAt`,
                IF(`EV_LVL_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_LVL_Assertion`
                    WHEN '+' THEN `EV_LVL_Reliability`
                    WHEN '-' THEN 1 + `EV_LVL_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`EV_LVL_Händelse_Level`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_LVL_Positor`,
    s.`EV_LVL_EV_ID`,
    s.`EV_LVL_ChangedAt`,
    s.`EV_LVL_PositedAt`,
    s.`asserted`
;
-- ST_NAM_Scen_Namn_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Scen_Namn_Posit` AS
SELECT
    'ST_NAM_Scen_Namn_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_NAM_ID', CAST(d.`ST_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_NAM_ID`,
        COUNT(*) OVER (PARTITION BY `ST_NAM_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_NAM_ID` ORDER BY `ST_NAM_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_NAM_Scen_Namn_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_NAM_Scen_Namn_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_NAM_ST_ID', CAST(`ST_NAM_ST_ID` AS VARCHAR),
        'ST_NAM_ChangedAt', CAST(`ST_NAM_ChangedAt` AS VARCHAR),
        'ST_NAM_Scen_Namn', CAST(`ST_NAM_Scen_Namn` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit`
GROUP BY
    `ST_NAM_ST_ID`,
    `ST_NAM_ChangedAt`,
    `ST_NAM_Scen_Namn`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_NAM_Scen_Namn_Posit',
    'no row in ST_Scen for ST_NAM_ST_ID',
    CAST(json_object('ST_NAM_ST_ID', CAST(c.`ST_NAM_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_NAM_Scen_Namn_Posit` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_NAM_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_NAM_ST_ID`
;
-- ST_NAM_Scen_Namn_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Scen_Namn_Annex` AS
SELECT
    'ST_NAM_Scen_Namn_Annex' AS `Construct`,
    'no row in ST_NAM_Scen_Namn_Posit for ST_NAM_ID' AS `Violation`,
    CAST(json_object('ST_NAM_ID', CAST(c.`ST_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_NAM_Scen_Namn_Annex` c
LEFT JOIN
    `attributes`.`ST_NAM_Scen_Namn_Posit` p
ON
    p.`ST_NAM_ID` = c.`ST_NAM_ID`
WHERE
    p.`ST_NAM_ID` IS NULL
GROUP BY
    c.`ST_NAM_ID`
;
-- ST_NAM_Scen_Namn integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Scen_Namn` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_NAM_Scen_Namn' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_NAM_Assertion', CAST(`ST_NAM_Assertion` AS VARCHAR),
        'ST_NAM_ST_ID', CAST(`ST_NAM_ST_ID` AS VARCHAR),
        'ST_NAM_ChangedAt', CAST(`ST_NAM_ChangedAt` AS VARCHAR),
        'ST_NAM_PositedAt', CAST(`ST_NAM_PositedAt` AS VARCHAR),
        'ST_NAM_Positor', CAST(`ST_NAM_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_NAM_Scen_Namn`
GROUP BY
    `ST_NAM_Assertion`,
    `ST_NAM_ST_ID`,
    `ST_NAM_ChangedAt`,
    `ST_NAM_PositedAt`,
    `ST_NAM_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'ST_NAM_Scen_Namn' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_NAM_Positor', CAST(s.`ST_NAM_Positor` AS VARCHAR),
        'ST_NAM_ST_ID', CAST(s.`ST_NAM_ST_ID` AS VARCHAR),
        'ST_NAM_ChangedAt', CAST(s.`ST_NAM_ChangedAt` AS VARCHAR),
        'ST_NAM_PositedAt', CAST(s.`ST_NAM_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_NAM_Positor`,
        c.`ST_NAM_ST_ID`,
        c.`ST_NAM_ChangedAt`,
        c.`ST_NAM_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_NAM_Positor`,
                c.`ST_NAM_ST_ID`,
                c.`ST_NAM_ChangedAt`
            ORDER BY
                c.`ST_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_NAM_Positor`,
                c.`ST_NAM_ST_ID`,
                c.`ST_NAM_ChangedAt`
            ORDER BY
                c.`ST_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_NAM_Positor`,
            a.`ST_NAM_ST_ID`,
            a.`ST_NAM_ChangedAt`,
            a.`ST_NAM_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_NAM_ID`, a.`ST_NAM_Positor` ORDER BY a.`ST_NAM_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_NAM_ID`, a.`ST_NAM_Positor` ORDER BY a.`ST_NAM_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_NAM_ID`,
                `ST_NAM_Positor`,
                `ST_NAM_ST_ID`,
                `ST_NAM_ChangedAt`,
                `ST_NAM_PositedAt`,
                IF(`ST_NAM_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_NAM_Assertion`
                    WHEN '+' THEN `ST_NAM_Reliability`
                    WHEN '-' THEN 1 + `ST_NAM_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`ST_NAM_Scen_Namn`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_NAM_Positor`,
    s.`ST_NAM_ST_ID`,
    s.`ST_NAM_ChangedAt`,
    s.`ST_NAM_PositedAt`,
    s.`asserted`
;
-- ST_LOC_Scen_Plats_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Scen_Plats_Posit` AS
SELECT
    'ST_LOC_Scen_Plats_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_LOC_ID', CAST(d.`ST_LOC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_LOC_ID`,
        COUNT(*) OVER (PARTITION BY `ST_LOC_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_LOC_ID` ORDER BY `ST_LOC_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_LOC_Scen_Plats_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_LOC_Scen_Plats_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_LOC_ST_ID', CAST(`ST_LOC_ST_ID` AS VARCHAR),
        'ST_LOC_Checksum', CAST(`ST_LOC_Checksum` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_LOC_Scen_Plats_Posit`
GROUP BY
    `ST_LOC_ST_ID`,
    `ST_LOC_Checksum`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_LOC_Scen_Plats_Posit',
    'no row in ST_Scen for ST_LOC_ST_ID',
    CAST(json_object('ST_LOC_ST_ID', CAST(c.`ST_LOC_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_LOC_Scen_Plats_Posit` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_LOC_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_LOC_ST_ID`
;
-- ST_LOC_Scen_Plats_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Scen_Plats_Annex` AS
SELECT
    'ST_LOC_Scen_Plats_Annex' AS `Construct`,
    'no row in ST_LOC_Scen_Plats_Posit for ST_LOC_ID' AS `Violation`,
    CAST(json_object('ST_LOC_ID', CAST(c.`ST_LOC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Scen_Plats_Annex` c
LEFT JOIN
    `attributes`.`ST_LOC_Scen_Plats_Posit` p
ON
    p.`ST_LOC_ID` = c.`ST_LOC_ID`
WHERE
    p.`ST_LOC_ID` IS NULL
GROUP BY
    c.`ST_LOC_ID`
;
-- ST_LOC_Scen_Plats integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Scen_Plats` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_LOC_Scen_Plats' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_LOC_Assertion', CAST(`ST_LOC_Assertion` AS VARCHAR),
        'ST_LOC_ST_ID', CAST(`ST_LOC_ST_ID` AS VARCHAR),
        'ST_LOC_PositedAt', CAST(`ST_LOC_PositedAt` AS VARCHAR),
        'ST_LOC_Positor', CAST(`ST_LOC_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Scen_Plats`
GROUP BY
    `ST_LOC_Assertion`,
    `ST_LOC_ST_ID`,
    `ST_LOC_PositedAt`,
    `ST_LOC_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'ST_LOC_Scen_Plats' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_LOC_Positor', CAST(s.`ST_LOC_Positor` AS VARCHAR),
        'ST_LOC_ST_ID', CAST(s.`ST_LOC_ST_ID` AS VARCHAR),
        'ST_LOC_PositedAt', CAST(s.`ST_LOC_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_LOC_Positor`,
        c.`ST_LOC_ST_ID`,
        c.`ST_LOC_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_LOC_Positor`,
                c.`ST_LOC_ST_ID`
            ORDER BY
                c.`ST_LOC_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_LOC_Positor`,
                c.`ST_LOC_ST_ID`
            ORDER BY
                c.`ST_LOC_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_LOC_Positor`,
            a.`ST_LOC_ST_ID`,
            a.`ST_LOC_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_LOC_ID`, a.`ST_LOC_Positor` ORDER BY a.`ST_LOC_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_LOC_ID`, a.`ST_LOC_Positor` ORDER BY a.`ST_LOC_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_LOC_ID`,
                `ST_LOC_Positor`,
                `ST_LOC_ST_ID`,
                `ST_LOC_PositedAt`,
                IF(`ST_LOC_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_LOC_Assertion`
                    WHEN '+' THEN `ST_LOC_Reliability`
                    WHEN '-' THEN 1 + `ST_LOC_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`ST_LOC_Scen_Plats`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_LOC_Positor`,
    s.`ST_LOC_ST_ID`,
    s.`ST_LOC_PositedAt`,
    s.`asserted`
;
-- ST_AVG_Scen_Medel_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Scen_Medel_Posit` AS
SELECT
    'ST_AVG_Scen_Medel_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_AVG_ID', CAST(d.`ST_AVG_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_AVG_ID`,
        COUNT(*) OVER (PARTITION BY `ST_AVG_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_AVG_ID` ORDER BY `ST_AVG_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_AVG_Scen_Medel_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_AVG_Scen_Medel_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_AVG_ST_ID', CAST(`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(`ST_AVG_ChangedAt` AS VARCHAR),
        'ST_AVG_UTL_ID', CAST(`ST_AVG_UTL_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit`
GROUP BY
    `ST_AVG_ST_ID`,
    `ST_AVG_ChangedAt`,
    `ST_AVG_UTL_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_AVG_Scen_Medel_Posit',
    'no row in ST_Scen for ST_AVG_ST_ID',
    CAST(json_object('ST_AVG_ST_ID', CAST(c.`ST_AVG_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_AVG_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_AVG_ST_ID`
UNION ALL
SELECT
    'ST_AVG_Scen_Medel_Posit',
    'no row in UTL_Utnyttjande for ST_AVG_UTL_ID',
    CAST(json_object('ST_AVG_UTL_ID', CAST(c.`ST_AVG_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Scen_Medel_Posit` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`ST_AVG_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_AVG_UTL_ID`
;
-- ST_AVG_Scen_Medel_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Scen_Medel_Annex` AS
SELECT
    'ST_AVG_Scen_Medel_Annex' AS `Construct`,
    'no row in ST_AVG_Scen_Medel_Posit for ST_AVG_ID' AS `Violation`,
    CAST(json_object('ST_AVG_ID', CAST(c.`ST_AVG_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_AVG_Scen_Medel_Annex` c
LEFT JOIN
    `attributes`.`ST_AVG_Scen_Medel_Posit` p
ON
    p.`ST_AVG_ID` = c.`ST_AVG_ID`
WHERE
    p.`ST_AVG_ID` IS NULL
GROUP BY
    c.`ST_AVG_ID`
;
-- ST_AVG_Scen_Medel integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Scen_Medel` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_AVG_Scen_Medel' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_AVG_Assertion', CAST(`ST_AVG_Assertion` AS VARCHAR),
        'ST_AVG_ST_ID', CAST(`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(`ST_AVG_ChangedAt` AS VARCHAR),
        'ST_AVG_PositedAt', CAST(`ST_AVG_PositedAt` AS VARCHAR),
        'ST_AVG_Positor', CAST(`ST_AVG_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_AVG_Scen_Medel`
GROUP BY
    `ST_AVG_Assertion`,
    `ST_AVG_ST_ID`,
    `ST_AVG_ChangedAt`,
    `ST_AVG_PositedAt`,
    `ST_AVG_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'ST_AVG_Scen_Medel' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_AVG_Positor', CAST(s.`ST_AVG_Positor` AS VARCHAR),
        'ST_AVG_ST_ID', CAST(s.`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(s.`ST_AVG_ChangedAt` AS VARCHAR),
        'ST_AVG_PositedAt', CAST(s.`ST_AVG_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_AVG_Positor`,
        c.`ST_AVG_ST_ID`,
        c.`ST_AVG_ChangedAt`,
        c.`ST_AVG_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_AVG_Positor`,
                c.`ST_AVG_ST_ID`,
                c.`ST_AVG_ChangedAt`
            ORDER BY
                c.`ST_AVG_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_AVG_Positor`,
                c.`ST_AVG_ST_ID`,
                c.`ST_AVG_ChangedAt`
            ORDER BY
                c.`ST_AVG_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_AVG_Positor`,
            a.`ST_AVG_ST_ID`,
            a.`ST_AVG_ChangedAt`,
            a.`ST_AVG_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_AVG_ID`, a.`ST_AVG_Positor` ORDER BY a.`ST_AVG_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_AVG_ID`, a.`ST_AVG_Positor` ORDER BY a.`ST_AVG_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_AVG_ID`,
                `ST_AVG_Positor`,
                `ST_AVG_ST_ID`,
                `ST_AVG_ChangedAt`,
                `ST_AVG_PositedAt`,
                IF(`ST_AVG_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_AVG_Assertion`
                    WHEN '+' THEN `ST_AVG_Reliability`
                    WHEN '-' THEN 1 + `ST_AVG_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`ST_AVG_Scen_Medel`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_AVG_Positor`,
    s.`ST_AVG_ST_ID`,
    s.`ST_AVG_ChangedAt`,
    s.`ST_AVG_PositedAt`,
    s.`asserted`
UNION ALL
-- restatement in what is in effect: the latest annex row of each posit of a positor, when it asserts the posit
SELECT
    'ST_AVG_Scen_Medel',
    'restatement',
    CAST(json_object(
        'ST_AVG_Positor', CAST(v.`ST_AVG_Positor` AS VARCHAR),
        'ST_AVG_ST_ID', CAST(v.`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(v.`ST_AVG_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        e.`ST_AVG_Positor`,
        e.`ST_AVG_ST_ID`,
        e.`ST_AVG_ChangedAt`,
        e.`ST_AVG_UTL_ID` AS `compared`,
        LAG(e.`ST_AVG_UTL_ID`) OVER (
            PARTITION BY e.`ST_AVG_Positor`, e.`ST_AVG_ST_ID`
            ORDER BY e.`ST_AVG_ChangedAt`, e.`ST_AVG_ID`
        ) AS `previous`,
        LAG(e.`ST_AVG_ChangedAt`) OVER (
            PARTITION BY e.`ST_AVG_Positor`, e.`ST_AVG_ST_ID`
            ORDER BY e.`ST_AVG_ChangedAt`, e.`ST_AVG_ID`
        ) AS `previous_changing`
    FROM (
        SELECT
            l.`ST_AVG_ID`,
            l.`ST_AVG_Positor`,
            l.`ST_AVG_ST_ID`,
            l.`ST_AVG_ChangedAt`,
            l.`ST_AVG_UTL_ID`,
            l.`ST_AVG_Assertion`,
            row_number() OVER (
                PARTITION BY l.`ST_AVG_ID`, l.`ST_AVG_Positor`
                ORDER BY l.`ST_AVG_PositedAt` DESC
            ) AS `latest`
        FROM
            `attributes`.`ST_AVG_Scen_Medel` l
    ) e
    WHERE
        e.`latest` = 1
    AND
        e.`ST_AVG_Assertion` = '+'
) v
WHERE
    v.`compared` = v.`previous`
AND
    v.`previous_changing` < v.`ST_AVG_ChangedAt`
;
-- ST_MIN_Scen_Minimum_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Scen_Minimum_Posit` AS
SELECT
    'ST_MIN_Scen_Minimum_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_MIN_ID', CAST(d.`ST_MIN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_MIN_ID`,
        COUNT(*) OVER (PARTITION BY `ST_MIN_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_MIN_ID` ORDER BY `ST_MIN_ST_ID`) AS `occurrence`
    FROM
        `attributes`.`ST_MIN_Scen_Minimum_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_MIN_Scen_Minimum_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_MIN_ST_ID', CAST(`ST_MIN_ST_ID` AS VARCHAR),
        'ST_MIN_UTL_ID', CAST(`ST_MIN_UTL_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Posit`
GROUP BY
    `ST_MIN_ST_ID`,
    `ST_MIN_UTL_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_MIN_Scen_Minimum_Posit',
    'no row in ST_Scen for ST_MIN_ST_ID',
    CAST(json_object('ST_MIN_ST_ID', CAST(c.`ST_MIN_ST_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Posit` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_MIN_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_MIN_ST_ID`
UNION ALL
SELECT
    'ST_MIN_Scen_Minimum_Posit',
    'no row in UTL_Utnyttjande for ST_MIN_UTL_ID',
    CAST(json_object('ST_MIN_UTL_ID', CAST(c.`ST_MIN_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Posit` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`ST_MIN_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_MIN_UTL_ID`
;
-- ST_MIN_Scen_Minimum_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Scen_Minimum_Annex` AS
SELECT
    'ST_MIN_Scen_Minimum_Annex' AS `Construct`,
    'no row in ST_MIN_Scen_Minimum_Posit for ST_MIN_ID' AS `Violation`,
    CAST(json_object('ST_MIN_ID', CAST(c.`ST_MIN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Scen_Minimum_Annex` c
LEFT JOIN
    `attributes`.`ST_MIN_Scen_Minimum_Posit` p
ON
    p.`ST_MIN_ID` = c.`ST_MIN_ID`
WHERE
    p.`ST_MIN_ID` IS NULL
GROUP BY
    c.`ST_MIN_ID`
;
-- ST_MIN_Scen_Minimum integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Scen_Minimum` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_MIN_Scen_Minimum' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_MIN_Assertion', CAST(`ST_MIN_Assertion` AS VARCHAR),
        'ST_MIN_ST_ID', CAST(`ST_MIN_ST_ID` AS VARCHAR),
        'ST_MIN_PositedAt', CAST(`ST_MIN_PositedAt` AS VARCHAR),
        'ST_MIN_Positor', CAST(`ST_MIN_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Scen_Minimum`
GROUP BY
    `ST_MIN_Assertion`,
    `ST_MIN_ST_ID`,
    `ST_MIN_PositedAt`,
    `ST_MIN_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'ST_MIN_Scen_Minimum' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_MIN_Positor', CAST(s.`ST_MIN_Positor` AS VARCHAR),
        'ST_MIN_ST_ID', CAST(s.`ST_MIN_ST_ID` AS VARCHAR),
        'ST_MIN_PositedAt', CAST(s.`ST_MIN_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_MIN_Positor`,
        c.`ST_MIN_ST_ID`,
        c.`ST_MIN_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_MIN_Positor`,
                c.`ST_MIN_ST_ID`
            ORDER BY
                c.`ST_MIN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_MIN_Positor`,
                c.`ST_MIN_ST_ID`
            ORDER BY
                c.`ST_MIN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_MIN_Positor`,
            a.`ST_MIN_ST_ID`,
            a.`ST_MIN_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_MIN_ID`, a.`ST_MIN_Positor` ORDER BY a.`ST_MIN_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_MIN_ID`, a.`ST_MIN_Positor` ORDER BY a.`ST_MIN_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_MIN_ID`,
                `ST_MIN_Positor`,
                `ST_MIN_ST_ID`,
                `ST_MIN_PositedAt`,
                IF(`ST_MIN_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_MIN_Assertion`
                    WHEN '+' THEN `ST_MIN_Reliability`
                    WHEN '-' THEN 1 + `ST_MIN_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`ST_MIN_Scen_Minimum`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_MIN_Positor`,
    s.`ST_MIN_ST_ID`,
    s.`ST_MIN_PositedAt`,
    s.`asserted`
;
-- AC_NAM_Skådespelare_Namn_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Skådespelare_Namn_Posit` AS
SELECT
    'AC_NAM_Skådespelare_Namn_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_NAM_ID', CAST(d.`AC_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_NAM_ID`,
        COUNT(*) OVER (PARTITION BY `AC_NAM_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_NAM_ID` ORDER BY `AC_NAM_AC_ID`) AS `occurrence`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_NAM_Skådespelare_Namn_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_NAM_AC_ID', CAST(`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(`AC_NAM_ChangedAt` AS VARCHAR),
        'AC_NAM_Skådespelare_Namn', CAST(`AC_NAM_Skådespelare_Namn` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit`
GROUP BY
    `AC_NAM_AC_ID`,
    `AC_NAM_ChangedAt`,
    `AC_NAM_Skådespelare_Namn`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_NAM_Skådespelare_Namn_Posit',
    'no row in AC_Skådespelare for AC_NAM_AC_ID',
    CAST(json_object('AC_NAM_AC_ID', CAST(c.`AC_NAM_AC_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_NAM_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_NAM_AC_ID`
;
-- AC_NAM_Skådespelare_Namn_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Skådespelare_Namn_Annex` AS
SELECT
    'AC_NAM_Skådespelare_Namn_Annex' AS `Construct`,
    'no row in AC_NAM_Skådespelare_Namn_Posit for AC_NAM_ID' AS `Violation`,
    CAST(json_object('AC_NAM_ID', CAST(c.`AC_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn_Annex` c
LEFT JOIN
    `attributes`.`AC_NAM_Skådespelare_Namn_Posit` p
ON
    p.`AC_NAM_ID` = c.`AC_NAM_ID`
WHERE
    p.`AC_NAM_ID` IS NULL
GROUP BY
    c.`AC_NAM_ID`
;
-- AC_NAM_Skådespelare_Namn integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Skådespelare_Namn` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_NAM_Skådespelare_Namn' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_NAM_Assertion', CAST(`AC_NAM_Assertion` AS VARCHAR),
        'AC_NAM_AC_ID', CAST(`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(`AC_NAM_ChangedAt` AS VARCHAR),
        'AC_NAM_PositedAt', CAST(`AC_NAM_PositedAt` AS VARCHAR),
        'AC_NAM_Positor', CAST(`AC_NAM_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn`
GROUP BY
    `AC_NAM_Assertion`,
    `AC_NAM_AC_ID`,
    `AC_NAM_ChangedAt`,
    `AC_NAM_PositedAt`,
    `AC_NAM_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'AC_NAM_Skådespelare_Namn' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_NAM_Positor', CAST(s.`AC_NAM_Positor` AS VARCHAR),
        'AC_NAM_AC_ID', CAST(s.`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(s.`AC_NAM_ChangedAt` AS VARCHAR),
        'AC_NAM_PositedAt', CAST(s.`AC_NAM_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_NAM_Positor`,
        c.`AC_NAM_AC_ID`,
        c.`AC_NAM_ChangedAt`,
        c.`AC_NAM_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_NAM_Positor`,
                c.`AC_NAM_AC_ID`,
                c.`AC_NAM_ChangedAt`
            ORDER BY
                c.`AC_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_NAM_Positor`,
                c.`AC_NAM_AC_ID`,
                c.`AC_NAM_ChangedAt`
            ORDER BY
                c.`AC_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_NAM_Positor`,
            a.`AC_NAM_AC_ID`,
            a.`AC_NAM_ChangedAt`,
            a.`AC_NAM_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_NAM_ID`, a.`AC_NAM_Positor` ORDER BY a.`AC_NAM_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_NAM_ID`, a.`AC_NAM_Positor` ORDER BY a.`AC_NAM_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_NAM_ID`,
                `AC_NAM_Positor`,
                `AC_NAM_AC_ID`,
                `AC_NAM_ChangedAt`,
                `AC_NAM_PositedAt`,
                IF(`AC_NAM_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_NAM_Assertion`
                    WHEN '+' THEN `AC_NAM_Reliability`
                    WHEN '-' THEN 1 + `AC_NAM_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`AC_NAM_Skådespelare_Namn`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_NAM_Positor`,
    s.`AC_NAM_AC_ID`,
    s.`AC_NAM_ChangedAt`,
    s.`AC_NAM_PositedAt`,
    s.`asserted`
UNION ALL
-- restatement in what is in effect: the latest annex row of each posit of a positor, when it asserts the posit
SELECT
    'AC_NAM_Skådespelare_Namn',
    'restatement',
    CAST(json_object(
        'AC_NAM_Positor', CAST(v.`AC_NAM_Positor` AS VARCHAR),
        'AC_NAM_AC_ID', CAST(v.`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(v.`AC_NAM_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        e.`AC_NAM_Positor`,
        e.`AC_NAM_AC_ID`,
        e.`AC_NAM_ChangedAt`,
        e.`AC_NAM_Skådespelare_Namn` AS `compared`,
        LAG(e.`AC_NAM_Skådespelare_Namn`) OVER (
            PARTITION BY e.`AC_NAM_Positor`, e.`AC_NAM_AC_ID`
            ORDER BY e.`AC_NAM_ChangedAt`, e.`AC_NAM_ID`
        ) AS `previous`,
        LAG(e.`AC_NAM_ChangedAt`) OVER (
            PARTITION BY e.`AC_NAM_Positor`, e.`AC_NAM_AC_ID`
            ORDER BY e.`AC_NAM_ChangedAt`, e.`AC_NAM_ID`
        ) AS `previous_changing`
    FROM (
        SELECT
            l.`AC_NAM_ID`,
            l.`AC_NAM_Positor`,
            l.`AC_NAM_AC_ID`,
            l.`AC_NAM_ChangedAt`,
            l.`AC_NAM_Skådespelare_Namn`,
            l.`AC_NAM_Assertion`,
            row_number() OVER (
                PARTITION BY l.`AC_NAM_ID`, l.`AC_NAM_Positor`
                ORDER BY l.`AC_NAM_PositedAt` DESC
            ) AS `latest`
        FROM
            `attributes`.`AC_NAM_Skådespelare_Namn` l
    ) e
    WHERE
        e.`latest` = 1
    AND
        e.`AC_NAM_Assertion` = '+'
) v
WHERE
    v.`compared` = v.`previous`
AND
    v.`previous_changing` < v.`AC_NAM_ChangedAt`
;
-- AC_GEN_Skådespelare_Kön_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Skådespelare_Kön_Posit` AS
SELECT
    'AC_GEN_Skådespelare_Kön_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_GEN_ID', CAST(d.`AC_GEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_GEN_ID`,
        COUNT(*) OVER (PARTITION BY `AC_GEN_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_GEN_ID` ORDER BY `AC_GEN_AC_ID`) AS `occurrence`
    FROM
        `attributes`.`AC_GEN_Skådespelare_Kön_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_GEN_Skådespelare_Kön_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_GEN_AC_ID', CAST(`AC_GEN_AC_ID` AS VARCHAR),
        'AC_GEN_GEN_ID', CAST(`AC_GEN_GEN_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit`
GROUP BY
    `AC_GEN_AC_ID`,
    `AC_GEN_GEN_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_GEN_Skådespelare_Kön_Posit',
    'no row in AC_Skådespelare for AC_GEN_AC_ID',
    CAST(json_object('AC_GEN_AC_ID', CAST(c.`AC_GEN_AC_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_GEN_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_GEN_AC_ID`
UNION ALL
SELECT
    'AC_GEN_Skådespelare_Kön_Posit',
    'no row in GEN_Kön for AC_GEN_GEN_ID',
    CAST(json_object('AC_GEN_GEN_ID', CAST(c.`AC_GEN_GEN_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit` c
LEFT JOIN
    `knots`.`GEN_Kön` p
ON
    p.`GEN_ID` = c.`AC_GEN_GEN_ID`
WHERE
    p.`GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_GEN_ID`
;
-- AC_GEN_Skådespelare_Kön_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Skådespelare_Kön_Annex` AS
SELECT
    'AC_GEN_Skådespelare_Kön_Annex' AS `Construct`,
    'no row in AC_GEN_Skådespelare_Kön_Posit for AC_GEN_ID' AS `Violation`,
    CAST(json_object('AC_GEN_ID', CAST(c.`AC_GEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön_Annex` c
LEFT JOIN
    `attributes`.`AC_GEN_Skådespelare_Kön_Posit` p
ON
    p.`AC_GEN_ID` = c.`AC_GEN_ID`
WHERE
    p.`AC_GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_ID`
;
-- AC_GEN_Skådespelare_Kön integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Skådespelare_Kön` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_GEN_Skådespelare_Kön' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_GEN_Assertion', CAST(`AC_GEN_Assertion` AS VARCHAR),
        'AC_GEN_AC_ID', CAST(`AC_GEN_AC_ID` AS VARCHAR),
        'AC_GEN_PositedAt', CAST(`AC_GEN_PositedAt` AS VARCHAR),
        'AC_GEN_Positor', CAST(`AC_GEN_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön`
GROUP BY
    `AC_GEN_Assertion`,
    `AC_GEN_AC_ID`,
    `AC_GEN_PositedAt`,
    `AC_GEN_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'AC_GEN_Skådespelare_Kön' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_GEN_Positor', CAST(s.`AC_GEN_Positor` AS VARCHAR),
        'AC_GEN_AC_ID', CAST(s.`AC_GEN_AC_ID` AS VARCHAR),
        'AC_GEN_PositedAt', CAST(s.`AC_GEN_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_GEN_Positor`,
        c.`AC_GEN_AC_ID`,
        c.`AC_GEN_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_GEN_Positor`,
                c.`AC_GEN_AC_ID`
            ORDER BY
                c.`AC_GEN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_GEN_Positor`,
                c.`AC_GEN_AC_ID`
            ORDER BY
                c.`AC_GEN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_GEN_Positor`,
            a.`AC_GEN_AC_ID`,
            a.`AC_GEN_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_GEN_ID`, a.`AC_GEN_Positor` ORDER BY a.`AC_GEN_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_GEN_ID`, a.`AC_GEN_Positor` ORDER BY a.`AC_GEN_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_GEN_ID`,
                `AC_GEN_Positor`,
                `AC_GEN_AC_ID`,
                `AC_GEN_PositedAt`,
                IF(`AC_GEN_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_GEN_Assertion`
                    WHEN '+' THEN `AC_GEN_Reliability`
                    WHEN '-' THEN 1 + `AC_GEN_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`AC_GEN_Skådespelare_Kön`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_GEN_Positor`,
    s.`AC_GEN_AC_ID`,
    s.`AC_GEN_PositedAt`,
    s.`asserted`
;
-- AC_PLV_Skådespelare_Yrkesnivå_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå_Posit` AS
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_PLV_ID', CAST(d.`AC_PLV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_PLV_ID`,
        COUNT(*) OVER (PARTITION BY `AC_PLV_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_PLV_ID` ORDER BY `AC_PLV_AC_ID`) AS `occurrence`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_PLV_AC_ID', CAST(`AC_PLV_AC_ID` AS VARCHAR),
        'AC_PLV_ChangedAt', CAST(`AC_PLV_ChangedAt` AS VARCHAR),
        'AC_PLV_PLV_ID', CAST(`AC_PLV_PLV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit`
GROUP BY
    `AC_PLV_AC_ID`,
    `AC_PLV_ChangedAt`,
    `AC_PLV_PLV_ID`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå_Posit',
    'no row in AC_Skådespelare for AC_PLV_AC_ID',
    CAST(json_object('AC_PLV_AC_ID', CAST(c.`AC_PLV_AC_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_PLV_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_PLV_AC_ID`
UNION ALL
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå_Posit',
    'no row in PLV_Yrkesnivå for AC_PLV_PLV_ID',
    CAST(json_object('AC_PLV_PLV_ID', CAST(c.`AC_PLV_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` c
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` p
ON
    p.`PLV_ID` = c.`AC_PLV_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_PLV_ID`
;
-- AC_PLV_Skådespelare_Yrkesnivå_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå_Annex` AS
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå_Annex' AS `Construct`,
    'no row in AC_PLV_Skådespelare_Yrkesnivå_Posit for AC_PLV_ID' AS `Violation`,
    CAST(json_object('AC_PLV_ID', CAST(c.`AC_PLV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Annex` c
LEFT JOIN
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå_Posit` p
ON
    p.`AC_PLV_ID` = c.`AC_PLV_ID`
WHERE
    p.`AC_PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_ID`
;
-- AC_PLV_Skådespelare_Yrkesnivå integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_PLV_Assertion', CAST(`AC_PLV_Assertion` AS VARCHAR),
        'AC_PLV_AC_ID', CAST(`AC_PLV_AC_ID` AS VARCHAR),
        'AC_PLV_ChangedAt', CAST(`AC_PLV_ChangedAt` AS VARCHAR),
        'AC_PLV_PositedAt', CAST(`AC_PLV_PositedAt` AS VARCHAR),
        'AC_PLV_Positor', CAST(`AC_PLV_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå`
GROUP BY
    `AC_PLV_Assertion`,
    `AC_PLV_AC_ID`,
    `AC_PLV_ChangedAt`,
    `AC_PLV_PositedAt`,
    `AC_PLV_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_PLV_Positor', CAST(s.`AC_PLV_Positor` AS VARCHAR),
        'AC_PLV_AC_ID', CAST(s.`AC_PLV_AC_ID` AS VARCHAR),
        'AC_PLV_ChangedAt', CAST(s.`AC_PLV_ChangedAt` AS VARCHAR),
        'AC_PLV_PositedAt', CAST(s.`AC_PLV_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_PLV_Positor`,
        c.`AC_PLV_AC_ID`,
        c.`AC_PLV_ChangedAt`,
        c.`AC_PLV_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_PLV_Positor`,
                c.`AC_PLV_AC_ID`,
                c.`AC_PLV_ChangedAt`
            ORDER BY
                c.`AC_PLV_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_PLV_Positor`,
                c.`AC_PLV_AC_ID`,
                c.`AC_PLV_ChangedAt`
            ORDER BY
                c.`AC_PLV_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_PLV_Positor`,
            a.`AC_PLV_AC_ID`,
            a.`AC_PLV_ChangedAt`,
            a.`AC_PLV_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_PLV_ID`, a.`AC_PLV_Positor` ORDER BY a.`AC_PLV_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_PLV_ID`, a.`AC_PLV_Positor` ORDER BY a.`AC_PLV_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_PLV_ID`,
                `AC_PLV_Positor`,
                `AC_PLV_AC_ID`,
                `AC_PLV_ChangedAt`,
                `AC_PLV_PositedAt`,
                IF(`AC_PLV_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_PLV_Assertion`
                    WHEN '+' THEN `AC_PLV_Reliability`
                    WHEN '-' THEN 1 + `AC_PLV_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`AC_PLV_Skådespelare_Yrkesnivå`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_PLV_Positor`,
    s.`AC_PLV_AC_ID`,
    s.`AC_PLV_ChangedAt`,
    s.`AC_PLV_PositedAt`,
    s.`asserted`
;
-- PR_NAM_Föreställning_Namn_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Föreställning_Namn_Posit` AS
SELECT
    'PR_NAM_Föreställning_Namn_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PR_NAM_ID', CAST(d.`PR_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PR_NAM_ID`,
        COUNT(*) OVER (PARTITION BY `PR_NAM_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_NAM_ID` ORDER BY `PR_NAM_PR_ID`) AS `occurrence`
    FROM
        `attributes`.`PR_NAM_Föreställning_Namn_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_NAM_Föreställning_Namn_Posit',
    'duplicate unique key',
    CAST(json_object(
        'PR_NAM_PR_ID', CAST(`PR_NAM_PR_ID` AS VARCHAR),
        'PR_NAM_Föreställning_Namn', CAST(`PR_NAM_Föreställning_Namn` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Posit`
GROUP BY
    `PR_NAM_PR_ID`,
    `PR_NAM_Föreställning_Namn`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_NAM_Föreställning_Namn_Posit',
    'no row in PR_Föreställning for PR_NAM_PR_ID',
    CAST(json_object('PR_NAM_PR_ID', CAST(c.`PR_NAM_PR_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Posit` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_NAM_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_NAM_PR_ID`
;
-- PR_NAM_Föreställning_Namn_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Föreställning_Namn_Annex` AS
SELECT
    'PR_NAM_Föreställning_Namn_Annex' AS `Construct`,
    'no row in PR_NAM_Föreställning_Namn_Posit for PR_NAM_ID' AS `Violation`,
    CAST(json_object('PR_NAM_ID', CAST(c.`PR_NAM_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn_Annex` c
LEFT JOIN
    `attributes`.`PR_NAM_Föreställning_Namn_Posit` p
ON
    p.`PR_NAM_ID` = c.`PR_NAM_ID`
WHERE
    p.`PR_NAM_ID` IS NULL
GROUP BY
    c.`PR_NAM_ID`
;
-- PR_NAM_Föreställning_Namn integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Föreställning_Namn` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'PR_NAM_Föreställning_Namn' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'PR_NAM_Assertion', CAST(`PR_NAM_Assertion` AS VARCHAR),
        'PR_NAM_PR_ID', CAST(`PR_NAM_PR_ID` AS VARCHAR),
        'PR_NAM_PositedAt', CAST(`PR_NAM_PositedAt` AS VARCHAR),
        'PR_NAM_Positor', CAST(`PR_NAM_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn`
GROUP BY
    `PR_NAM_Assertion`,
    `PR_NAM_PR_ID`,
    `PR_NAM_PositedAt`,
    `PR_NAM_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'PR_NAM_Föreställning_Namn' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'PR_NAM_Positor', CAST(s.`PR_NAM_Positor` AS VARCHAR),
        'PR_NAM_PR_ID', CAST(s.`PR_NAM_PR_ID` AS VARCHAR),
        'PR_NAM_PositedAt', CAST(s.`PR_NAM_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`PR_NAM_Positor`,
        c.`PR_NAM_PR_ID`,
        c.`PR_NAM_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`PR_NAM_Positor`,
                c.`PR_NAM_PR_ID`
            ORDER BY
                c.`PR_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`PR_NAM_Positor`,
                c.`PR_NAM_PR_ID`
            ORDER BY
                c.`PR_NAM_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`PR_NAM_Positor`,
            a.`PR_NAM_PR_ID`,
            a.`PR_NAM_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`PR_NAM_ID`, a.`PR_NAM_Positor` ORDER BY a.`PR_NAM_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`PR_NAM_ID`, a.`PR_NAM_Positor` ORDER BY a.`PR_NAM_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `PR_NAM_ID`,
                `PR_NAM_Positor`,
                `PR_NAM_PR_ID`,
                `PR_NAM_PositedAt`,
                IF(`PR_NAM_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `PR_NAM_Assertion`
                    WHEN '+' THEN `PR_NAM_Reliability`
                    WHEN '-' THEN 1 + `PR_NAM_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`PR_NAM_Föreställning_Namn`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`PR_NAM_Positor`,
    s.`PR_NAM_PR_ID`,
    s.`PR_NAM_PositedAt`,
    s.`asserted`
;
-- PR_LEN_Föreställning_Längd_Posit integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Föreställning_Längd_Posit` AS
SELECT
    'PR_LEN_Föreställning_Längd_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PR_LEN_ID', CAST(d.`PR_LEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PR_LEN_ID`,
        COUNT(*) OVER (PARTITION BY `PR_LEN_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_LEN_ID` ORDER BY `PR_LEN_PR_ID`) AS `occurrence`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_LEN_Föreställning_Längd_Posit',
    'duplicate unique key',
    CAST(json_object(
        'PR_LEN_PR_ID', CAST(`PR_LEN_PR_ID` AS VARCHAR),
        'PR_LEN_ChangedAt', CAST(`PR_LEN_ChangedAt` AS VARCHAR),
        'PR_LEN_Föreställning_Längd', CAST(`PR_LEN_Föreställning_Längd` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit`
GROUP BY
    `PR_LEN_PR_ID`,
    `PR_LEN_ChangedAt`,
    `PR_LEN_Föreställning_Längd`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_LEN_Föreställning_Längd_Posit',
    'no row in PR_Föreställning for PR_LEN_PR_ID',
    CAST(json_object('PR_LEN_PR_ID', CAST(c.`PR_LEN_PR_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Posit` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_LEN_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_LEN_PR_ID`
;
-- PR_LEN_Föreställning_Längd_Annex integrity ----------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Föreställning_Längd_Annex` AS
SELECT
    'PR_LEN_Föreställning_Längd_Annex' AS `Construct`,
    'no row in PR_LEN_Föreställning_Längd_Posit for PR_LEN_ID' AS `Violation`,
    CAST(json_object('PR_LEN_ID', CAST(c.`PR_LEN_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd_Annex` c
LEFT JOIN
    `attributes`.`PR_LEN_Föreställning_Längd_Posit` p
ON
    p.`PR_LEN_ID` = c.`PR_LEN_ID`
WHERE
    p.`PR_LEN_ID` IS NULL
GROUP BY
    c.`PR_LEN_ID`
;
-- PR_LEN_Föreställning_Längd integrity ---------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Föreställning_Längd` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'PR_LEN_Föreställning_Längd' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'PR_LEN_Assertion', CAST(`PR_LEN_Assertion` AS VARCHAR),
        'PR_LEN_PR_ID', CAST(`PR_LEN_PR_ID` AS VARCHAR),
        'PR_LEN_ChangedAt', CAST(`PR_LEN_ChangedAt` AS VARCHAR),
        'PR_LEN_PositedAt', CAST(`PR_LEN_PositedAt` AS VARCHAR),
        'PR_LEN_Positor', CAST(`PR_LEN_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd`
GROUP BY
    `PR_LEN_Assertion`,
    `PR_LEN_PR_ID`,
    `PR_LEN_ChangedAt`,
    `PR_LEN_PositedAt`,
    `PR_LEN_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same entity and changing time: a posit is asserted from its annex row until the
-- next annex row of its own, so what is asserted at a positing time is the running sum of the changes up to it
SELECT
    'PR_LEN_Föreställning_Längd' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'PR_LEN_Positor', CAST(s.`PR_LEN_Positor` AS VARCHAR),
        'PR_LEN_PR_ID', CAST(s.`PR_LEN_PR_ID` AS VARCHAR),
        'PR_LEN_ChangedAt', CAST(s.`PR_LEN_ChangedAt` AS VARCHAR),
        'PR_LEN_PositedAt', CAST(s.`PR_LEN_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`PR_LEN_Positor`,
        c.`PR_LEN_PR_ID`,
        c.`PR_LEN_ChangedAt`,
        c.`PR_LEN_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`PR_LEN_Positor`,
                c.`PR_LEN_PR_ID`,
                c.`PR_LEN_ChangedAt`
            ORDER BY
                c.`PR_LEN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`PR_LEN_Positor`,
                c.`PR_LEN_PR_ID`,
                c.`PR_LEN_ChangedAt`
            ORDER BY
                c.`PR_LEN_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`PR_LEN_Positor`,
            a.`PR_LEN_PR_ID`,
            a.`PR_LEN_ChangedAt`,
            a.`PR_LEN_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`PR_LEN_ID`, a.`PR_LEN_Positor` ORDER BY a.`PR_LEN_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`PR_LEN_ID`, a.`PR_LEN_Positor` ORDER BY a.`PR_LEN_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `PR_LEN_ID`,
                `PR_LEN_Positor`,
                `PR_LEN_PR_ID`,
                `PR_LEN_ChangedAt`,
                `PR_LEN_PositedAt`,
                IF(`PR_LEN_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `PR_LEN_Assertion`
                    WHEN '+' THEN `PR_LEN_Reliability`
                    WHEN '-' THEN 1 + `PR_LEN_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `attributes`.`PR_LEN_Föreställning_Längd`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`PR_LEN_Positor`,
    s.`PR_LEN_PR_ID`,
    s.`PR_LEN_ChangedAt`,
    s.`PR_LEN_PositedAt`,
    s.`asserted`
;
-- AC_partner_AC_with_ONG_currently_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_partner_AC_with_ONG_currently_Posit` AS
SELECT
    'AC_partner_AC_with_ONG_currently_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_partner_AC_with_ONG_currently_ID', CAST(d.`AC_partner_AC_with_ONG_currently_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_partner_AC_with_ONG_currently_ID`,
        COUNT(*) OVER (PARTITION BY `AC_partner_AC_with_ONG_currently_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_partner_AC_with_ONG_currently_ID` ORDER BY `AC_ID_partner`) AS `occurrence`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_partner', CAST(`AC_ID_partner` AS VARCHAR),
        'AC_ID_with', CAST(`AC_ID_with` AS VARCHAR),
        'ONG_ID_currently', CAST(`ONG_ID_currently` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
GROUP BY
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'duplicate unique key (AC_partner)',
    CAST(json_object(
        'AC_ID_partner', CAST(`AC_ID_partner` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
GROUP BY
    `AC_ID_partner`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'duplicate unique key (AC_with)',
    CAST(json_object(
        'AC_ID_with', CAST(`AC_ID_with` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
GROUP BY
    `AC_ID_with`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'no row in AC_Skådespelare for AC_ID_partner',
    CAST(json_object('AC_ID_partner', CAST(c.`AC_ID_partner` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_partner`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_partner`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'no row in AC_Skådespelare for AC_ID_with',
    CAST(json_object('AC_ID_with', CAST(c.`AC_ID_with` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_with`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_with`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently_Posit',
    'no row in ONG_Pågående for ONG_ID_currently',
    CAST(json_object('ONG_ID_currently', CAST(c.`ONG_ID_currently` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` c
LEFT JOIN
    `knots`.`ONG_Pågående` p
ON
    p.`ONG_ID` = c.`ONG_ID_currently`
WHERE
    p.`ONG_ID` IS NULL
GROUP BY
    c.`ONG_ID_currently`
;
-- AC_partner_AC_with_ONG_currently_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_partner_AC_with_ONG_currently_Annex` AS
SELECT
    'AC_partner_AC_with_ONG_currently_Annex' AS `Construct`,
    'no row in AC_partner_AC_with_ONG_currently_Posit for AC_partner_AC_with_ONG_currently_ID' AS `Violation`,
    CAST(json_object('AC_partner_AC_with_ONG_currently_ID', CAST(c.`AC_partner_AC_with_ONG_currently_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Annex` c
LEFT JOIN
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
ON
    p.`AC_partner_AC_with_ONG_currently_ID` = c.`AC_partner_AC_with_ONG_currently_ID`
WHERE
    p.`AC_partner_AC_with_ONG_currently_ID` IS NULL
GROUP BY
    c.`AC_partner_AC_with_ONG_currently_ID`
;
-- AC_partner_AC_with_ONG_currently integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_partner_AC_with_ONG_currently` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_partner_AC_with_ONG_currently_Assertion', CAST(`AC_partner_AC_with_ONG_currently_Assertion` AS VARCHAR),
        'AC_ID_partner', CAST(`AC_ID_partner` AS VARCHAR),
        'AC_ID_with', CAST(`AC_ID_with` AS VARCHAR),
        'ONG_ID_currently', CAST(`ONG_ID_currently` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_PositedAt', CAST(`AC_partner_AC_with_ONG_currently_PositedAt` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_Positor', CAST(`AC_partner_AC_with_ONG_currently_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently`
GROUP BY
    `AC_partner_AC_with_ONG_currently_Assertion`,
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`,
    `AC_partner_AC_with_ONG_currently_PositedAt`,
    `AC_partner_AC_with_ONG_currently_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_partner_AC_with_ONG_currently_Positor', CAST(s.`AC_partner_AC_with_ONG_currently_Positor` AS VARCHAR),
        'AC_ID_partner', CAST(s.`AC_ID_partner` AS VARCHAR),
        'AC_ID_with', CAST(s.`AC_ID_with` AS VARCHAR),
        'ONG_ID_currently', CAST(s.`ONG_ID_currently` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(s.`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_PositedAt', CAST(s.`AC_partner_AC_with_ONG_currently_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_partner_AC_with_ONG_currently_Positor`,
        c.`AC_ID_partner`,
        c.`AC_ID_with`,
        c.`ONG_ID_currently`,
        c.`AC_partner_AC_with_ONG_currently_ChangedAt`,
        c.`AC_partner_AC_with_ONG_currently_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_partner_AC_with_ONG_currently_Positor`,
                c.`AC_ID_partner`,
                c.`AC_ID_with`,
                c.`ONG_ID_currently`,
                c.`AC_partner_AC_with_ONG_currently_ChangedAt`
            ORDER BY
                c.`AC_partner_AC_with_ONG_currently_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_partner_AC_with_ONG_currently_Positor`,
                c.`AC_ID_partner`,
                c.`AC_ID_with`,
                c.`ONG_ID_currently`,
                c.`AC_partner_AC_with_ONG_currently_ChangedAt`
            ORDER BY
                c.`AC_partner_AC_with_ONG_currently_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_partner_AC_with_ONG_currently_Positor`,
            a.`AC_ID_partner`,
            a.`AC_ID_with`,
            a.`ONG_ID_currently`,
            a.`AC_partner_AC_with_ONG_currently_ChangedAt`,
            a.`AC_partner_AC_with_ONG_currently_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_partner_AC_with_ONG_currently_ID`, a.`AC_partner_AC_with_ONG_currently_Positor` ORDER BY a.`AC_partner_AC_with_ONG_currently_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_partner_AC_with_ONG_currently_ID`, a.`AC_partner_AC_with_ONG_currently_Positor` ORDER BY a.`AC_partner_AC_with_ONG_currently_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                `AC_partner_AC_with_ONG_currently_Positor`,
                `AC_ID_partner`,
                `AC_ID_with`,
                `ONG_ID_currently`,
                `AC_partner_AC_with_ONG_currently_ChangedAt`,
                `AC_partner_AC_with_ONG_currently_PositedAt`,
                IF(`AC_partner_AC_with_ONG_currently_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_partner_AC_with_ONG_currently_Assertion`
                    WHEN '+' THEN `AC_partner_AC_with_ONG_currently_Reliability`
                    WHEN '-' THEN 1 + `AC_partner_AC_with_ONG_currently_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_partner_AC_with_ONG_currently_Positor`,
    s.`AC_ID_partner`,
    s.`AC_ID_with`,
    s.`ONG_ID_currently`,
    s.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    s.`AC_partner_AC_with_ONG_currently_PositedAt`,
    s.`asserted`
;
-- AC_subset_PN_of_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_subset_PN_of_Posit` AS
SELECT
    'AC_subset_PN_of_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_subset_PN_of_ID', CAST(d.`AC_subset_PN_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_subset_PN_of_ID`,
        COUNT(*) OVER (PARTITION BY `AC_subset_PN_of_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_subset_PN_of_ID` ORDER BY `AC_ID_subset`) AS `occurrence`
    FROM
        `ties`.`AC_subset_PN_of_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_subset_PN_of_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_subset', CAST(`AC_ID_subset` AS VARCHAR),
        'PN_ID_of', CAST(`PN_ID_of` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit`
GROUP BY
    `AC_ID_subset`,
    `PN_ID_of`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_subset_PN_of_Posit',
    'duplicate unique key (AC_subset)',
    CAST(json_object(
        'AC_ID_subset', CAST(`AC_ID_subset` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit`
GROUP BY
    `AC_ID_subset`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_subset_PN_of_Posit',
    'duplicate unique key (PN_of)',
    CAST(json_object(
        'PN_ID_of', CAST(`PN_ID_of` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit`
GROUP BY
    `PN_ID_of`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_subset_PN_of_Posit',
    'no row in AC_Skådespelare for AC_ID_subset',
    CAST(json_object('AC_ID_subset', CAST(c.`AC_ID_subset` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_subset`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_subset`
UNION ALL
SELECT
    'AC_subset_PN_of_Posit',
    'no row in PN_Person for PN_ID_of',
    CAST(json_object('PN_ID_of', CAST(c.`PN_ID_of` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_subset_PN_of_Posit` c
LEFT JOIN
    `anchors`.`PN_Person` p
ON
    p.`PN_ID` = c.`PN_ID_of`
WHERE
    p.`PN_ID` IS NULL
GROUP BY
    c.`PN_ID_of`
;
-- AC_subset_PN_of_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_subset_PN_of_Annex` AS
SELECT
    'AC_subset_PN_of_Annex' AS `Construct`,
    'no row in AC_subset_PN_of_Posit for AC_subset_PN_of_ID' AS `Violation`,
    CAST(json_object('AC_subset_PN_of_ID', CAST(c.`AC_subset_PN_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of_Annex` c
LEFT JOIN
    `ties`.`AC_subset_PN_of_Posit` p
ON
    p.`AC_subset_PN_of_ID` = c.`AC_subset_PN_of_ID`
WHERE
    p.`AC_subset_PN_of_ID` IS NULL
GROUP BY
    c.`AC_subset_PN_of_ID`
;
-- AC_subset_PN_of integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_subset_PN_of` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_subset_PN_of' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_subset_PN_of_Assertion', CAST(`AC_subset_PN_of_Assertion` AS VARCHAR),
        'AC_ID_subset', CAST(`AC_ID_subset` AS VARCHAR),
        'PN_ID_of', CAST(`PN_ID_of` AS VARCHAR),
        'AC_subset_PN_of_PositedAt', CAST(`AC_subset_PN_of_PositedAt` AS VARCHAR),
        'AC_subset_PN_of_Positor', CAST(`AC_subset_PN_of_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of`
GROUP BY
    `AC_subset_PN_of_Assertion`,
    `AC_ID_subset`,
    `PN_ID_of`,
    `AC_subset_PN_of_PositedAt`,
    `AC_subset_PN_of_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_subset_PN_of' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_subset_PN_of_Positor', CAST(s.`AC_subset_PN_of_Positor` AS VARCHAR),
        'AC_ID_subset', CAST(s.`AC_ID_subset` AS VARCHAR),
        'PN_ID_of', CAST(s.`PN_ID_of` AS VARCHAR),
        'AC_subset_PN_of_PositedAt', CAST(s.`AC_subset_PN_of_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_subset_PN_of_Positor`,
        c.`AC_ID_subset`,
        c.`PN_ID_of`,
        c.`AC_subset_PN_of_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_subset_PN_of_Positor`,
                c.`AC_ID_subset`,
                c.`PN_ID_of`
            ORDER BY
                c.`AC_subset_PN_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_subset_PN_of_Positor`,
                c.`AC_ID_subset`,
                c.`PN_ID_of`
            ORDER BY
                c.`AC_subset_PN_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_subset_PN_of_Positor`,
            a.`AC_ID_subset`,
            a.`PN_ID_of`,
            a.`AC_subset_PN_of_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_subset_PN_of_ID`, a.`AC_subset_PN_of_Positor` ORDER BY a.`AC_subset_PN_of_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_subset_PN_of_ID`, a.`AC_subset_PN_of_Positor` ORDER BY a.`AC_subset_PN_of_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_subset_PN_of_ID`,
                `AC_subset_PN_of_Positor`,
                `AC_ID_subset`,
                `PN_ID_of`,
                `AC_subset_PN_of_PositedAt`,
                IF(`AC_subset_PN_of_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_subset_PN_of_Assertion`
                    WHEN '+' THEN `AC_subset_PN_of_Reliability`
                    WHEN '-' THEN 1 + `AC_subset_PN_of_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_subset_PN_of`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_subset_PN_of_Positor`,
    s.`AC_ID_subset`,
    s.`PN_ID_of`,
    s.`AC_subset_PN_of_PositedAt`,
    s.`asserted`
;
-- EV_in_AC_rollsattes_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_rollsattes_Posit` AS
SELECT
    'EV_in_AC_rollsattes_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('EV_in_AC_rollsattes_ID', CAST(d.`EV_in_AC_rollsattes_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `EV_in_AC_rollsattes_ID`,
        COUNT(*) OVER (PARTITION BY `EV_in_AC_rollsattes_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `EV_in_AC_rollsattes_ID` ORDER BY `EV_ID_in`) AS `occurrence`
    FROM
        `ties`.`EV_in_AC_rollsattes_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'EV_in_AC_rollsattes_Posit',
    'duplicate unique key',
    CAST(json_object(
        'EV_ID_in', CAST(`EV_ID_in` AS VARCHAR),
        'AC_ID_rollsattes', CAST(`AC_ID_rollsattes` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`EV_in_AC_rollsattes_Posit`
GROUP BY
    `EV_ID_in`,
    `AC_ID_rollsattes`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'EV_in_AC_rollsattes_Posit',
    'no row in EV_Händelse for EV_ID_in',
    CAST(json_object('EV_ID_in', CAST(c.`EV_ID_in` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`EV_in_AC_rollsattes_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_ID_in`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_in`
UNION ALL
SELECT
    'EV_in_AC_rollsattes_Posit',
    'no row in AC_Skådespelare for AC_ID_rollsattes',
    CAST(json_object('AC_ID_rollsattes', CAST(c.`AC_ID_rollsattes` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`EV_in_AC_rollsattes_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_rollsattes`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_rollsattes`
;
-- EV_in_AC_rollsattes_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_rollsattes_Annex` AS
SELECT
    'EV_in_AC_rollsattes_Annex' AS `Construct`,
    'no row in EV_in_AC_rollsattes_Posit for EV_in_AC_rollsattes_ID' AS `Violation`,
    CAST(json_object('EV_in_AC_rollsattes_ID', CAST(c.`EV_in_AC_rollsattes_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_rollsattes_Annex` c
LEFT JOIN
    `ties`.`EV_in_AC_rollsattes_Posit` p
ON
    p.`EV_in_AC_rollsattes_ID` = c.`EV_in_AC_rollsattes_ID`
WHERE
    p.`EV_in_AC_rollsattes_ID` IS NULL
GROUP BY
    c.`EV_in_AC_rollsattes_ID`
;
-- EV_in_AC_rollsattes integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_rollsattes` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'EV_in_AC_rollsattes' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'EV_in_AC_rollsattes_Assertion', CAST(`EV_in_AC_rollsattes_Assertion` AS VARCHAR),
        'EV_ID_in', CAST(`EV_ID_in` AS VARCHAR),
        'AC_ID_rollsattes', CAST(`AC_ID_rollsattes` AS VARCHAR),
        'EV_in_AC_rollsattes_PositedAt', CAST(`EV_in_AC_rollsattes_PositedAt` AS VARCHAR),
        'EV_in_AC_rollsattes_Positor', CAST(`EV_in_AC_rollsattes_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_rollsattes`
GROUP BY
    `EV_in_AC_rollsattes_Assertion`,
    `EV_ID_in`,
    `AC_ID_rollsattes`,
    `EV_in_AC_rollsattes_PositedAt`,
    `EV_in_AC_rollsattes_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'EV_in_AC_rollsattes' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'EV_in_AC_rollsattes_Positor', CAST(s.`EV_in_AC_rollsattes_Positor` AS VARCHAR),
        'EV_ID_in', CAST(s.`EV_ID_in` AS VARCHAR),
        'AC_ID_rollsattes', CAST(s.`AC_ID_rollsattes` AS VARCHAR),
        'EV_in_AC_rollsattes_PositedAt', CAST(s.`EV_in_AC_rollsattes_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`EV_in_AC_rollsattes_Positor`,
        c.`EV_ID_in`,
        c.`AC_ID_rollsattes`,
        c.`EV_in_AC_rollsattes_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`EV_in_AC_rollsattes_Positor`,
                c.`EV_ID_in`,
                c.`AC_ID_rollsattes`
            ORDER BY
                c.`EV_in_AC_rollsattes_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`EV_in_AC_rollsattes_Positor`,
                c.`EV_ID_in`,
                c.`AC_ID_rollsattes`
            ORDER BY
                c.`EV_in_AC_rollsattes_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`EV_in_AC_rollsattes_Positor`,
            a.`EV_ID_in`,
            a.`AC_ID_rollsattes`,
            a.`EV_in_AC_rollsattes_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`EV_in_AC_rollsattes_ID`, a.`EV_in_AC_rollsattes_Positor` ORDER BY a.`EV_in_AC_rollsattes_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`EV_in_AC_rollsattes_ID`, a.`EV_in_AC_rollsattes_Positor` ORDER BY a.`EV_in_AC_rollsattes_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `EV_in_AC_rollsattes_ID`,
                `EV_in_AC_rollsattes_Positor`,
                `EV_ID_in`,
                `AC_ID_rollsattes`,
                `EV_in_AC_rollsattes_PositedAt`,
                IF(`EV_in_AC_rollsattes_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `EV_in_AC_rollsattes_Assertion`
                    WHEN '+' THEN `EV_in_AC_rollsattes_Reliability`
                    WHEN '-' THEN 1 + `EV_in_AC_rollsattes_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`EV_in_AC_rollsattes`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`EV_in_AC_rollsattes_Positor`,
    s.`EV_ID_in`,
    s.`AC_ID_rollsattes`,
    s.`EV_in_AC_rollsattes_PositedAt`,
    s.`asserted`
;
-- AC_deltar_PR_in_RAT_fick_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_deltar_PR_in_RAT_fick_Posit` AS
SELECT
    'AC_deltar_PR_in_RAT_fick_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_deltar_PR_in_RAT_fick_ID', CAST(d.`AC_deltar_PR_in_RAT_fick_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_deltar_PR_in_RAT_fick_ID`,
        COUNT(*) OVER (PARTITION BY `AC_deltar_PR_in_RAT_fick_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_deltar_PR_in_RAT_fick_ID` ORDER BY `AC_ID_deltar`) AS `occurrence`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_deltar_PR_in_RAT_fick_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_deltar', CAST(`AC_ID_deltar` AS VARCHAR),
        'PR_ID_in', CAST(`PR_ID_in` AS VARCHAR),
        'RAT_ID_fick', CAST(`RAT_ID_fick` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_ChangedAt', CAST(`AC_deltar_PR_in_RAT_fick_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit`
GROUP BY
    `AC_ID_deltar`,
    `PR_ID_in`,
    `RAT_ID_fick`,
    `AC_deltar_PR_in_RAT_fick_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_deltar_PR_in_RAT_fick_Posit',
    'no row in AC_Skådespelare for AC_ID_deltar',
    CAST(json_object('AC_ID_deltar', CAST(c.`AC_ID_deltar` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_deltar`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_deltar`
UNION ALL
SELECT
    'AC_deltar_PR_in_RAT_fick_Posit',
    'no row in PR_Föreställning for PR_ID_in',
    CAST(json_object('PR_ID_in', CAST(c.`PR_ID_in` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_in`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_in`
UNION ALL
SELECT
    'AC_deltar_PR_in_RAT_fick_Posit',
    'no row in RAT_Betyg for RAT_ID_fick',
    CAST(json_object('RAT_ID_fick', CAST(c.`RAT_ID_fick` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` c
LEFT JOIN
    `knots`.`RAT_Betyg` p
ON
    p.`RAT_ID` = c.`RAT_ID_fick`
WHERE
    p.`RAT_ID` IS NULL
GROUP BY
    c.`RAT_ID_fick`
;
-- AC_deltar_PR_in_RAT_fick_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_deltar_PR_in_RAT_fick_Annex` AS
SELECT
    'AC_deltar_PR_in_RAT_fick_Annex' AS `Construct`,
    'no row in AC_deltar_PR_in_RAT_fick_Posit for AC_deltar_PR_in_RAT_fick_ID' AS `Violation`,
    CAST(json_object('AC_deltar_PR_in_RAT_fick_ID', CAST(c.`AC_deltar_PR_in_RAT_fick_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Annex` c
LEFT JOIN
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
ON
    p.`AC_deltar_PR_in_RAT_fick_ID` = c.`AC_deltar_PR_in_RAT_fick_ID`
WHERE
    p.`AC_deltar_PR_in_RAT_fick_ID` IS NULL
GROUP BY
    c.`AC_deltar_PR_in_RAT_fick_ID`
;
-- AC_deltar_PR_in_RAT_fick integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_deltar_PR_in_RAT_fick` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_deltar_PR_in_RAT_fick_Assertion', CAST(`AC_deltar_PR_in_RAT_fick_Assertion` AS VARCHAR),
        'AC_ID_deltar', CAST(`AC_ID_deltar` AS VARCHAR),
        'PR_ID_in', CAST(`PR_ID_in` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_ChangedAt', CAST(`AC_deltar_PR_in_RAT_fick_ChangedAt` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_PositedAt', CAST(`AC_deltar_PR_in_RAT_fick_PositedAt` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_Positor', CAST(`AC_deltar_PR_in_RAT_fick_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick`
GROUP BY
    `AC_deltar_PR_in_RAT_fick_Assertion`,
    `AC_ID_deltar`,
    `PR_ID_in`,
    `AC_deltar_PR_in_RAT_fick_ChangedAt`,
    `AC_deltar_PR_in_RAT_fick_PositedAt`,
    `AC_deltar_PR_in_RAT_fick_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_deltar_PR_in_RAT_fick_Positor', CAST(s.`AC_deltar_PR_in_RAT_fick_Positor` AS VARCHAR),
        'AC_ID_deltar', CAST(s.`AC_ID_deltar` AS VARCHAR),
        'PR_ID_in', CAST(s.`PR_ID_in` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_ChangedAt', CAST(s.`AC_deltar_PR_in_RAT_fick_ChangedAt` AS VARCHAR),
        'AC_deltar_PR_in_RAT_fick_PositedAt', CAST(s.`AC_deltar_PR_in_RAT_fick_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_deltar_PR_in_RAT_fick_Positor`,
        c.`AC_ID_deltar`,
        c.`PR_ID_in`,
        c.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
        c.`AC_deltar_PR_in_RAT_fick_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_deltar_PR_in_RAT_fick_Positor`,
                c.`AC_ID_deltar`,
                c.`PR_ID_in`,
                c.`AC_deltar_PR_in_RAT_fick_ChangedAt`
            ORDER BY
                c.`AC_deltar_PR_in_RAT_fick_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_deltar_PR_in_RAT_fick_Positor`,
                c.`AC_ID_deltar`,
                c.`PR_ID_in`,
                c.`AC_deltar_PR_in_RAT_fick_ChangedAt`
            ORDER BY
                c.`AC_deltar_PR_in_RAT_fick_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_deltar_PR_in_RAT_fick_Positor`,
            a.`AC_ID_deltar`,
            a.`PR_ID_in`,
            a.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
            a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_deltar_PR_in_RAT_fick_ID`, a.`AC_deltar_PR_in_RAT_fick_Positor` ORDER BY a.`AC_deltar_PR_in_RAT_fick_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_deltar_PR_in_RAT_fick_ID`, a.`AC_deltar_PR_in_RAT_fick_Positor` ORDER BY a.`AC_deltar_PR_in_RAT_fick_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_deltar_PR_in_RAT_fick_ID`,
                `AC_deltar_PR_in_RAT_fick_Positor`,
                `AC_ID_deltar`,
                `PR_ID_in`,
                `AC_deltar_PR_in_RAT_fick_ChangedAt`,
                `AC_deltar_PR_in_RAT_fick_PositedAt`,
                IF(`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_deltar_PR_in_RAT_fick_Assertion`
                    WHEN '+' THEN `AC_deltar_PR_in_RAT_fick_Reliability`
                    WHEN '-' THEN 1 + `AC_deltar_PR_in_RAT_fick_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_deltar_PR_in_RAT_fick_Positor`,
    s.`AC_ID_deltar`,
    s.`PR_ID_in`,
    s.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    s.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    s.`asserted`
;
-- ST_at_PR_spelas_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_spelas_Posit` AS
SELECT
    'ST_at_PR_spelas_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ST_at_PR_spelas_ID', CAST(d.`ST_at_PR_spelas_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ST_at_PR_spelas_ID`,
        COUNT(*) OVER (PARTITION BY `ST_at_PR_spelas_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_at_PR_spelas_ID` ORDER BY `ST_ID_at`) AS `occurrence`
    FROM
        `ties`.`ST_at_PR_spelas_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'ST_at_PR_spelas_Posit',
    'duplicate unique key',
    CAST(json_object(
        'ST_ID_at', CAST(`ST_ID_at` AS VARCHAR),
        'PR_ID_spelas', CAST(`PR_ID_spelas` AS VARCHAR),
        'ST_at_PR_spelas_ChangedAt', CAST(`ST_at_PR_spelas_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`ST_at_PR_spelas_Posit`
GROUP BY
    `ST_ID_at`,
    `PR_ID_spelas`,
    `ST_at_PR_spelas_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'ST_at_PR_spelas_Posit',
    'no row in ST_Scen for ST_ID_at',
    CAST(json_object('ST_ID_at', CAST(c.`ST_ID_at` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`ST_at_PR_spelas_Posit` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_ID_at`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_at`
UNION ALL
SELECT
    'ST_at_PR_spelas_Posit',
    'no row in PR_Föreställning for PR_ID_spelas',
    CAST(json_object('PR_ID_spelas', CAST(c.`PR_ID_spelas` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`ST_at_PR_spelas_Posit` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_spelas`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_spelas`
;
-- ST_at_PR_spelas_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_spelas_Annex` AS
SELECT
    'ST_at_PR_spelas_Annex' AS `Construct`,
    'no row in ST_at_PR_spelas_Posit for ST_at_PR_spelas_ID' AS `Violation`,
    CAST(json_object('ST_at_PR_spelas_ID', CAST(c.`ST_at_PR_spelas_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_spelas_Annex` c
LEFT JOIN
    `ties`.`ST_at_PR_spelas_Posit` p
ON
    p.`ST_at_PR_spelas_ID` = c.`ST_at_PR_spelas_ID`
WHERE
    p.`ST_at_PR_spelas_ID` IS NULL
GROUP BY
    c.`ST_at_PR_spelas_ID`
;
-- ST_at_PR_spelas integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_spelas` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'ST_at_PR_spelas' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'ST_at_PR_spelas_Assertion', CAST(`ST_at_PR_spelas_Assertion` AS VARCHAR),
        'ST_ID_at', CAST(`ST_ID_at` AS VARCHAR),
        'PR_ID_spelas', CAST(`PR_ID_spelas` AS VARCHAR),
        'ST_at_PR_spelas_ChangedAt', CAST(`ST_at_PR_spelas_ChangedAt` AS VARCHAR),
        'ST_at_PR_spelas_PositedAt', CAST(`ST_at_PR_spelas_PositedAt` AS VARCHAR),
        'ST_at_PR_spelas_Positor', CAST(`ST_at_PR_spelas_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_spelas`
GROUP BY
    `ST_at_PR_spelas_Assertion`,
    `ST_ID_at`,
    `PR_ID_spelas`,
    `ST_at_PR_spelas_ChangedAt`,
    `ST_at_PR_spelas_PositedAt`,
    `ST_at_PR_spelas_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'ST_at_PR_spelas' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'ST_at_PR_spelas_Positor', CAST(s.`ST_at_PR_spelas_Positor` AS VARCHAR),
        'ST_ID_at', CAST(s.`ST_ID_at` AS VARCHAR),
        'PR_ID_spelas', CAST(s.`PR_ID_spelas` AS VARCHAR),
        'ST_at_PR_spelas_ChangedAt', CAST(s.`ST_at_PR_spelas_ChangedAt` AS VARCHAR),
        'ST_at_PR_spelas_PositedAt', CAST(s.`ST_at_PR_spelas_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`ST_at_PR_spelas_Positor`,
        c.`ST_ID_at`,
        c.`PR_ID_spelas`,
        c.`ST_at_PR_spelas_ChangedAt`,
        c.`ST_at_PR_spelas_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`ST_at_PR_spelas_Positor`,
                c.`ST_ID_at`,
                c.`PR_ID_spelas`,
                c.`ST_at_PR_spelas_ChangedAt`
            ORDER BY
                c.`ST_at_PR_spelas_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`ST_at_PR_spelas_Positor`,
                c.`ST_ID_at`,
                c.`PR_ID_spelas`,
                c.`ST_at_PR_spelas_ChangedAt`
            ORDER BY
                c.`ST_at_PR_spelas_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`ST_at_PR_spelas_Positor`,
            a.`ST_ID_at`,
            a.`PR_ID_spelas`,
            a.`ST_at_PR_spelas_ChangedAt`,
            a.`ST_at_PR_spelas_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`ST_at_PR_spelas_ID`, a.`ST_at_PR_spelas_Positor` ORDER BY a.`ST_at_PR_spelas_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`ST_at_PR_spelas_ID`, a.`ST_at_PR_spelas_Positor` ORDER BY a.`ST_at_PR_spelas_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `ST_at_PR_spelas_ID`,
                `ST_at_PR_spelas_Positor`,
                `ST_ID_at`,
                `PR_ID_spelas`,
                `ST_at_PR_spelas_ChangedAt`,
                `ST_at_PR_spelas_PositedAt`,
                IF(`ST_at_PR_spelas_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `ST_at_PR_spelas_Assertion`
                    WHEN '+' THEN `ST_at_PR_spelas_Reliability`
                    WHEN '-' THEN 1 + `ST_at_PR_spelas_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`ST_at_PR_spelas`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`ST_at_PR_spelas_Positor`,
    s.`ST_ID_at`,
    s.`PR_ID_spelas`,
    s.`ST_at_PR_spelas_ChangedAt`,
    s.`ST_at_PR_spelas_PositedAt`,
    s.`asserted`
;
-- AC_förälder_AC_barn_PAT_har_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_förälder_AC_barn_PAT_har_Posit` AS
SELECT
    'AC_förälder_AC_barn_PAT_har_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('AC_förälder_AC_barn_PAT_har_ID', CAST(d.`AC_förälder_AC_barn_PAT_har_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `AC_förälder_AC_barn_PAT_har_ID`,
        COUNT(*) OVER (PARTITION BY `AC_förälder_AC_barn_PAT_har_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_förälder_AC_barn_PAT_har_ID` ORDER BY `AC_ID_förälder`) AS `occurrence`
    FROM
        `ties`.`AC_förälder_AC_barn_PAT_har_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_förälder_AC_barn_PAT_har_Posit',
    'duplicate unique key',
    CAST(json_object(
        'AC_ID_förälder', CAST(`AC_ID_förälder` AS VARCHAR),
        'AC_ID_barn', CAST(`AC_ID_barn` AS VARCHAR),
        'PAT_ID_har', CAST(`PAT_ID_har` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit`
GROUP BY
    `AC_ID_förälder`,
    `AC_ID_barn`,
    `PAT_ID_har`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'AC_förälder_AC_barn_PAT_har_Posit',
    'no row in AC_Skådespelare for AC_ID_förälder',
    CAST(json_object('AC_ID_förälder', CAST(c.`AC_ID_förälder` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_förälder`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_förälder`
UNION ALL
SELECT
    'AC_förälder_AC_barn_PAT_har_Posit',
    'no row in AC_Skådespelare for AC_ID_barn',
    CAST(json_object('AC_ID_barn', CAST(c.`AC_ID_barn` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_barn`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_barn`
UNION ALL
SELECT
    'AC_förälder_AC_barn_PAT_har_Posit',
    'no row in PAT_Föräldratyp for PAT_ID_har',
    CAST(json_object('PAT_ID_har', CAST(c.`PAT_ID_har` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` c
LEFT JOIN
    `knots`.`PAT_Föräldratyp` p
ON
    p.`PAT_ID` = c.`PAT_ID_har`
WHERE
    p.`PAT_ID` IS NULL
GROUP BY
    c.`PAT_ID_har`
;
-- AC_förälder_AC_barn_PAT_har_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_förälder_AC_barn_PAT_har_Annex` AS
SELECT
    'AC_förälder_AC_barn_PAT_har_Annex' AS `Construct`,
    'no row in AC_förälder_AC_barn_PAT_har_Posit for AC_förälder_AC_barn_PAT_har_ID' AS `Violation`,
    CAST(json_object('AC_förälder_AC_barn_PAT_har_ID', CAST(c.`AC_förälder_AC_barn_PAT_har_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Annex` c
LEFT JOIN
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
ON
    p.`AC_förälder_AC_barn_PAT_har_ID` = c.`AC_förälder_AC_barn_PAT_har_ID`
WHERE
    p.`AC_förälder_AC_barn_PAT_har_ID` IS NULL
GROUP BY
    c.`AC_förälder_AC_barn_PAT_har_ID`
;
-- AC_förälder_AC_barn_PAT_har integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_AC_förälder_AC_barn_PAT_har` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'AC_förälder_AC_barn_PAT_har_Assertion', CAST(`AC_förälder_AC_barn_PAT_har_Assertion` AS VARCHAR),
        'AC_ID_förälder', CAST(`AC_ID_förälder` AS VARCHAR),
        'AC_ID_barn', CAST(`AC_ID_barn` AS VARCHAR),
        'PAT_ID_har', CAST(`PAT_ID_har` AS VARCHAR),
        'AC_förälder_AC_barn_PAT_har_PositedAt', CAST(`AC_förälder_AC_barn_PAT_har_PositedAt` AS VARCHAR),
        'AC_förälder_AC_barn_PAT_har_Positor', CAST(`AC_förälder_AC_barn_PAT_har_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har`
GROUP BY
    `AC_förälder_AC_barn_PAT_har_Assertion`,
    `AC_ID_förälder`,
    `AC_ID_barn`,
    `PAT_ID_har`,
    `AC_förälder_AC_barn_PAT_har_PositedAt`,
    `AC_förälder_AC_barn_PAT_har_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'AC_förälder_AC_barn_PAT_har_Positor', CAST(s.`AC_förälder_AC_barn_PAT_har_Positor` AS VARCHAR),
        'AC_ID_förälder', CAST(s.`AC_ID_förälder` AS VARCHAR),
        'AC_ID_barn', CAST(s.`AC_ID_barn` AS VARCHAR),
        'PAT_ID_har', CAST(s.`PAT_ID_har` AS VARCHAR),
        'AC_förälder_AC_barn_PAT_har_PositedAt', CAST(s.`AC_förälder_AC_barn_PAT_har_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`AC_förälder_AC_barn_PAT_har_Positor`,
        c.`AC_ID_förälder`,
        c.`AC_ID_barn`,
        c.`PAT_ID_har`,
        c.`AC_förälder_AC_barn_PAT_har_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`AC_förälder_AC_barn_PAT_har_Positor`,
                c.`AC_ID_förälder`,
                c.`AC_ID_barn`,
                c.`PAT_ID_har`
            ORDER BY
                c.`AC_förälder_AC_barn_PAT_har_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`AC_förälder_AC_barn_PAT_har_Positor`,
                c.`AC_ID_förälder`,
                c.`AC_ID_barn`,
                c.`PAT_ID_har`
            ORDER BY
                c.`AC_förälder_AC_barn_PAT_har_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`AC_förälder_AC_barn_PAT_har_Positor`,
            a.`AC_ID_förälder`,
            a.`AC_ID_barn`,
            a.`PAT_ID_har`,
            a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`AC_förälder_AC_barn_PAT_har_ID`, a.`AC_förälder_AC_barn_PAT_har_Positor` ORDER BY a.`AC_förälder_AC_barn_PAT_har_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`AC_förälder_AC_barn_PAT_har_ID`, a.`AC_förälder_AC_barn_PAT_har_Positor` ORDER BY a.`AC_förälder_AC_barn_PAT_har_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `AC_förälder_AC_barn_PAT_har_ID`,
                `AC_förälder_AC_barn_PAT_har_Positor`,
                `AC_ID_förälder`,
                `AC_ID_barn`,
                `PAT_ID_har`,
                `AC_förälder_AC_barn_PAT_har_PositedAt`,
                IF(`AC_förälder_AC_barn_PAT_har_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `AC_förälder_AC_barn_PAT_har_Assertion`
                    WHEN '+' THEN `AC_förälder_AC_barn_PAT_har_Reliability`
                    WHEN '-' THEN 1 + `AC_förälder_AC_barn_PAT_har_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`AC_förälder_AC_barn_PAT_har_Positor`,
    s.`AC_ID_förälder`,
    s.`AC_ID_barn`,
    s.`PAT_ID_har`,
    s.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    s.`asserted`
;
-- PR_innehåll_ST_plats_EV_of_Posit integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_innehåll_ST_plats_EV_of_Posit` AS
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PR_innehåll_ST_plats_EV_of_ID', CAST(d.`PR_innehåll_ST_plats_EV_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PR_innehåll_ST_plats_EV_of_ID`,
        COUNT(*) OVER (PARTITION BY `PR_innehåll_ST_plats_EV_of_ID`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_innehåll_ST_plats_EV_of_ID` ORDER BY `PR_ID_innehåll`) AS `occurrence`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'duplicate unique key',
    CAST(json_object(
        'PR_ID_innehåll', CAST(`PR_ID_innehåll` AS VARCHAR),
        'ST_ID_plats', CAST(`ST_ID_plats` AS VARCHAR),
        'EV_ID_of', CAST(`EV_ID_of` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
GROUP BY
    `PR_ID_innehåll`,
    `ST_ID_plats`,
    `EV_ID_of`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'duplicate unique key (PR_innehåll)',
    CAST(json_object(
        'PR_ID_innehåll', CAST(`PR_ID_innehåll` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
GROUP BY
    `PR_ID_innehåll`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'duplicate unique key (ST_plats)',
    CAST(json_object(
        'ST_ID_plats', CAST(`ST_ID_plats` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
GROUP BY
    `ST_ID_plats`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
HAVING
    COUNT(*) > 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'no row in PR_Föreställning for PR_ID_innehåll',
    CAST(json_object('PR_ID_innehåll', CAST(c.`PR_ID_innehåll` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_innehåll`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_innehåll`
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'no row in ST_Scen for ST_ID_plats',
    CAST(json_object('ST_ID_plats', CAST(c.`ST_ID_plats` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_ID_plats`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_plats`
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of_Posit',
    'no row in EV_Händelse for EV_ID_of',
    CAST(json_object('EV_ID_of', CAST(c.`EV_ID_of` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_ID_of`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_of`
;
-- PR_innehåll_ST_plats_EV_of_Annex integrity ----------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_innehåll_ST_plats_EV_of_Annex` AS
SELECT
    'PR_innehåll_ST_plats_EV_of_Annex' AS `Construct`,
    'no row in PR_innehåll_ST_plats_EV_of_Posit for PR_innehåll_ST_plats_EV_of_ID' AS `Violation`,
    CAST(json_object('PR_innehåll_ST_plats_EV_of_ID', CAST(c.`PR_innehåll_ST_plats_EV_of_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Annex` c
LEFT JOIN
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
ON
    p.`PR_innehåll_ST_plats_EV_of_ID` = c.`PR_innehåll_ST_plats_EV_of_ID`
WHERE
    p.`PR_innehåll_ST_plats_EV_of_ID` IS NULL
GROUP BY
    c.`PR_innehåll_ST_plats_EV_of_ID`
;
-- PR_innehåll_ST_plats_EV_of integrity ---------------------------------------------------------------------------------------------
-- What the posit and the annex say together, which no key can hold.
CREATE OR REPLACE VIEW `ties`.`ic_PR_innehåll_ST_plats_EV_of` AS
-- entity integrity, the unique key that the assembled view has in SQL Server (the key is the max() of what is the same in a
-- group, so that a filter on it is not pushed below the GROUP BY: StarRocks 4.1 fails on that with table pruning on)
SELECT
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'temporal duplicate' AS `Violation`,
    max(CAST(json_object(
        'PR_innehåll_ST_plats_EV_of_Assertion', CAST(`PR_innehåll_ST_plats_EV_of_Assertion` AS VARCHAR),
        'PR_ID_innehåll', CAST(`PR_ID_innehåll` AS VARCHAR),
        'ST_ID_plats', CAST(`ST_ID_plats` AS VARCHAR),
        'EV_ID_of', CAST(`EV_ID_of` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_PositedAt', CAST(`PR_innehåll_ST_plats_EV_of_PositedAt` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_Positor', CAST(`PR_innehåll_ST_plats_EV_of_Positor` AS VARCHAR)
    ) AS VARCHAR)) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of`
GROUP BY
    `PR_innehåll_ST_plats_EV_of_Assertion`,
    `PR_ID_innehåll`,
    `ST_ID_plats`,
    `EV_ID_of`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`,
    `PR_innehåll_ST_plats_EV_of_PositedAt`,
    `PR_innehåll_ST_plats_EV_of_Positor`
HAVING
    COUNT(*) > 1
UNION ALL
-- what a positor asserts at one time for the same identifiers (all the roles, if there are none) and changing time: a posit
-- is asserted from its annex row until the next annex row of its own, so what is asserted at a positing time is the
-- running sum of the changes up to it
SELECT
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'more than one assertion at a time' AS `Violation`,
    CAST(json_object(
        'PR_innehåll_ST_plats_EV_of_Positor', CAST(s.`PR_innehåll_ST_plats_EV_of_Positor` AS VARCHAR),
        'PR_ID_innehåll', CAST(s.`PR_ID_innehåll` AS VARCHAR),
        'ST_ID_plats', CAST(s.`ST_ID_plats` AS VARCHAR),
        'EV_ID_of', CAST(s.`EV_ID_of` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(s.`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_PositedAt', CAST(s.`PR_innehåll_ST_plats_EV_of_PositedAt` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    s.`asserted` AS `Occurrences`
FROM (
    SELECT
        c.`PR_innehåll_ST_plats_EV_of_Positor`,
        c.`PR_ID_innehåll`,
        c.`ST_ID_plats`,
        c.`EV_ID_of`,
        c.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
        c.`PR_innehåll_ST_plats_EV_of_PositedAt`,
        SUM(c.`asserted_change`) OVER (
            PARTITION BY
                c.`PR_innehåll_ST_plats_EV_of_Positor`,
                c.`PR_ID_innehåll`,
                c.`ST_ID_plats`,
                c.`EV_ID_of`,
                c.`PR_innehåll_ST_plats_EV_of_ChangedAt`
            ORDER BY
                c.`PR_innehåll_ST_plats_EV_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `asserted`,
        SUM(c.`weight_change`) OVER (
            PARTITION BY
                c.`PR_innehåll_ST_plats_EV_of_Positor`,
                c.`PR_ID_innehåll`,
                c.`ST_ID_plats`,
                c.`EV_ID_of`,
                c.`PR_innehåll_ST_plats_EV_of_ChangedAt`
            ORDER BY
                c.`PR_innehåll_ST_plats_EV_of_PositedAt`
            RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS `weight`
    FROM (
        SELECT
            a.`PR_innehåll_ST_plats_EV_of_Positor`,
            a.`PR_ID_innehåll`,
            a.`ST_ID_plats`,
            a.`EV_ID_of`,
            a.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
            a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
            a.`is_asserted` - COALESCE(LAG(a.`is_asserted`) OVER (
                PARTITION BY a.`PR_innehåll_ST_plats_EV_of_ID`, a.`PR_innehåll_ST_plats_EV_of_Positor` ORDER BY a.`PR_innehåll_ST_plats_EV_of_PositedAt`
            ), 0) AS `asserted_change`,
            a.`weight_of` - COALESCE(LAG(a.`weight_of`) OVER (
                PARTITION BY a.`PR_innehåll_ST_plats_EV_of_ID`, a.`PR_innehåll_ST_plats_EV_of_Positor` ORDER BY a.`PR_innehåll_ST_plats_EV_of_PositedAt`
            ), 0) AS `weight_change`
        FROM (
            SELECT
                `PR_innehåll_ST_plats_EV_of_ID`,
                `PR_innehåll_ST_plats_EV_of_Positor`,
                `PR_ID_innehåll`,
                `ST_ID_plats`,
                `EV_ID_of`,
                `PR_innehåll_ST_plats_EV_of_ChangedAt`,
                `PR_innehåll_ST_plats_EV_of_PositedAt`,
                IF(`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', 1, 0) AS `is_asserted`,
                CASE `PR_innehåll_ST_plats_EV_of_Assertion`
                    WHEN '+' THEN `PR_innehåll_ST_plats_EV_of_Reliability`
                    WHEN '-' THEN 1 + `PR_innehåll_ST_plats_EV_of_Reliability`
                    ELSE 0
                END AS `weight_of`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of`
        ) a
    ) c
) s
WHERE
    s.`asserted` > 1
GROUP BY
    s.`PR_innehåll_ST_plats_EV_of_Positor`,
    s.`PR_ID_innehåll`,
    s.`ST_ID_plats`,
    s.`EV_ID_of`,
    s.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    s.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    s.`asserted`
;
-- IntegrityViolations ------------------------------------------------------------------------------------------------
-- Every integrity check of the model, in one view.
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `dw`.`IntegrityViolations` AS
SELECT
    CAST(NULL AS VARCHAR(65533)) AS `Construct`,
    CAST(NULL AS VARCHAR(65533)) AS `Violation`,
    CAST(NULL AS VARCHAR(65533)) AS `ViolationKey`,
    CAST(NULL AS BIGINT) AS `Occurrences`
WHERE
    false
UNION ALL SELECT * FROM `knots`.`ic_PAT_Föräldratyp`
UNION ALL SELECT * FROM `knots`.`ic_GEN_Kön`
UNION ALL SELECT * FROM `knots`.`ic_PLV_Yrkesnivå`
UNION ALL SELECT * FROM `knots`.`ic_UTL_Utnyttjande`
UNION ALL SELECT * FROM `knots`.`ic_ONG_Pågående`
UNION ALL SELECT * FROM `knots`.`ic_RAT_Betyg`
UNION ALL SELECT * FROM `knots`.`ic_ETY_Händelsetyp`
UNION ALL SELECT * FROM `nexuses`.`ic_EV_Händelse`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Händelse_Datum_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Händelse_Datum_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Händelse_Datum`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Händelse_Publik_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Händelse_Publik_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Händelse_Publik`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Händelse_Intäkt_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Händelse_Intäkt_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Händelse_Intäkt`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Händelse_Status_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Händelse_Status_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Händelse_Status`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Händelse_Utnyttjande_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Händelse_Utnyttjande_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Händelse_Utnyttjande`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Händelse_Level_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Händelse_Level_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Händelse_Level`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Scen_Namn_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Scen_Namn_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Scen_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Scen_Plats_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Scen_Plats_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Scen_Plats`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Scen_Medel_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Scen_Medel_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Scen_Medel`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Scen_Minimum_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Scen_Minimum_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Scen_Minimum`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Skådespelare_Namn_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Skådespelare_Namn_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Skådespelare_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Skådespelare_Kön_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Skådespelare_Kön_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Skådespelare_Kön`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Föreställning_Namn_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Föreställning_Namn_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Föreställning_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Föreställning_Längd_Posit`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Föreställning_Längd_Annex`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Föreställning_Längd`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_rollsattes_Posit`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_rollsattes_Annex`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_rollsattes`
UNION ALL SELECT * FROM `ties`.`ic_AC_deltar_PR_in_RAT_fick_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_deltar_PR_in_RAT_fick_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_deltar_PR_in_RAT_fick`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_spelas_Posit`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_spelas_Annex`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_spelas`
UNION ALL SELECT * FROM `ties`.`ic_AC_förälder_AC_barn_PAT_har_Posit`
UNION ALL SELECT * FROM `ties`.`ic_AC_förälder_AC_barn_PAT_har_Annex`
UNION ALL SELECT * FROM `ties`.`ic_AC_förälder_AC_barn_PAT_har`
UNION ALL SELECT * FROM `ties`.`ic_PR_innehåll_ST_plats_EV_of_Posit`
UNION ALL SELECT * FROM `ties`.`ic_PR_innehåll_ST_plats_EV_of_Annex`
UNION ALL SELECT * FROM `ties`.`ic_PR_innehåll_ST_plats_EV_of`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Scen_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Scen_2nd`
UNION ALL SELECT * FROM `anchors`.`ic_key_AC_Skådespelare_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_PR_Föreställning_1st`
UNION ALL SELECT * FROM `nexuses`.`ic_key_EV_Händelse_1st`
;
