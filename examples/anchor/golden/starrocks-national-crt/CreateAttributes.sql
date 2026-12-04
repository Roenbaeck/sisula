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
