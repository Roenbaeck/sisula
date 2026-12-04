-- ATTRIBUTES ---------------------------------------------------------------------------------------------------------
--
-- Attributes are mutable properties on anchors or nexuses.
-- Attributes have four flavors: static, historized, knotted static, and knotted historized.
--
-- An attribute is a Primary Key table, on the identity (and the changing time if it is historized): a row with a key that
-- is there already replaces it. It is hashed on the identity into the buckets of its anchor or nexus, in the same
-- colocation group, so that it is joined to it where it is. Its references are declared, not enforced: ic_<attribute>
-- finds one that refers to nothing. A checksum is computed from the value (a generated column, which StarRocks makes
-- nullable).
--
-- Static attribute table ---------------------------------------------------------------------------------------------
-- EV_DAT_Händelse_Datum table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_DAT_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_DAT_Händelse_Datum` (
    `EV_DAT_EV_ID` bigint NOT NULL,
    `Metadata_EV_DAT` int NOT NULL,
    `EV_DAT_Händelse_Datum` datetime NOT NULL COMMENT 'Date and time when the event took place.'
)
PRIMARY KEY (`EV_DAT_EV_ID`)
DISTRIBUTED BY HASH(`EV_DAT_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- EV_AUD_Händelse_Publik table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_AUD_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_AUD_Händelse_Publik` (
    `EV_AUD_EV_ID` bigint NOT NULL,
    `Metadata_EV_AUD` int NOT NULL,
    `EV_AUD_Händelse_Publik` int NOT NULL COMMENT 'Number of people in the audience at the event.'
)
PRIMARY KEY (`EV_AUD_EV_ID`)
DISTRIBUTED BY HASH(`EV_AUD_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- EV_REV_Händelse_Intäkt table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_REV_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_REV_Händelse_Intäkt` (
    `EV_REV_EV_ID` bigint NOT NULL,
    `Metadata_EV_REV` int NOT NULL,
    `EV_REV_Händelse_Intäkt` decimal(19,4) NOT NULL COMMENT 'Revenue from ticket sales for the event.'
)
PRIMARY KEY (`EV_REV_EV_ID`)
DISTRIBUTED BY HASH(`EV_REV_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse"
);
-- Historized attribute table -----------------------------------------------------------------------------------------
-- EV_STA_Händelse_Status table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_STA_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_STA_Händelse_Status` (
    `EV_STA_EV_ID` bigint NOT NULL,
    `EV_STA_ChangedAt` datetime NOT NULL,
    `Metadata_EV_STA` int NOT NULL,
    `EV_STA_Händelse_Status` varchar(80) NOT NULL COMMENT 'Status of the event, which may change until it has taken place.'
)
PRIMARY KEY (`EV_STA_EV_ID`, `EV_STA_ChangedAt`)
DISTRIBUTED BY HASH(`EV_STA_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse"
);
-- Knotted static attribute table -------------------------------------------------------------------------------------
-- EV_UTL_Händelse_Utnyttjande table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_UTL_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_UTL_Händelse_Utnyttjande` (
    `EV_UTL_EV_ID` bigint NOT NULL,
    `Metadata_EV_UTL` int NOT NULL,
    `EV_UTL_UTL_ID` smallint NOT NULL
)
PRIMARY KEY (`EV_UTL_EV_ID`)
DISTRIBUTED BY HASH(`EV_UTL_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse",
    "foreign_key_constraints" = "(EV_UTL_UTL_ID) REFERENCES knots.UTL_Utnyttjande(UTL_ID)"
);
-- Knotted historized attribute table ---------------------------------------------------------------------------------
-- EV_LVL_Händelse_Level table (on EV_Händelse)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_LVL_EV_ID to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of EV_LVL_PLV_ID to PLV_Yrkesnivå is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`EV_LVL_Händelse_Level` (
    `EV_LVL_EV_ID` bigint NOT NULL,
    `EV_LVL_ChangedAt` date NOT NULL,
    `Metadata_EV_LVL` int NOT NULL,
    `EV_LVL_PLV_ID` smallint NOT NULL COMMENT 'Professional level required for the event, over time.'
)
PRIMARY KEY (`EV_LVL_EV_ID`, `EV_LVL_ChangedAt`)
DISTRIBUTED BY HASH(`EV_LVL_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse"
);
-- Historized attribute table -----------------------------------------------------------------------------------------
-- ST_NAM_Scen_Namn table (on ST_Scen)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_NAM_Scen_Namn` (
    `ST_NAM_ST_ID` int NOT NULL,
    `ST_NAM_ChangedAt` datetime NOT NULL,
    `Metadata_ST_NAM` int NOT NULL,
    `ST_NAM_Scen_Namn` varchar(168) NOT NULL COMMENT 'Name of the stage. Historized, since a stage may be renamed over time.'
)
PRIMARY KEY (`ST_NAM_ST_ID`, `ST_NAM_ChangedAt`)
DISTRIBUTED BY HASH(`ST_NAM_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "foreign_key_constraints" = "(ST_NAM_ST_ID) REFERENCES anchors.ST_Scen(ST_ID)"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- ST_LOC_Scen_Plats table (on ST_Scen)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_LOC_Scen_Plats` (
    `ST_LOC_ST_ID` int NOT NULL,
    `Metadata_ST_LOC` int NOT NULL,
    `ST_LOC_Scen_Plats` varchar(1048576) NOT NULL COMMENT 'Geographic location of the stage as a geography point.',
    `ST_LOC_Checksum` bigint AS xx_hash3_64(CAST(`ST_LOC_Scen_Plats` AS VARCHAR))
)
PRIMARY KEY (`ST_LOC_ST_ID`)
DISTRIBUTED BY HASH(`ST_LOC_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "foreign_key_constraints" = "(ST_LOC_ST_ID) REFERENCES anchors.ST_Scen(ST_ID)"
);
-- Knotted historized attribute table ---------------------------------------------------------------------------------
-- ST_AVG_Scen_Medel table (on ST_Scen)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_AVG_Scen_Medel` (
    `ST_AVG_ST_ID` int NOT NULL,
    `ST_AVG_ChangedAt` datetime NOT NULL,
    `Metadata_ST_AVG` int NOT NULL,
    `ST_AVG_UTL_ID` smallint NOT NULL COMMENT 'Average utilization of the stage capacity, recalculated over time.'
)
PRIMARY KEY (`ST_AVG_ST_ID`, `ST_AVG_ChangedAt`)
DISTRIBUTED BY HASH(`ST_AVG_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "foreign_key_constraints" = "(ST_AVG_ST_ID) REFERENCES anchors.ST_Scen(ST_ID);(ST_AVG_UTL_ID) REFERENCES knots.UTL_Utnyttjande(UTL_ID)"
);
-- Knotted static attribute table -------------------------------------------------------------------------------------
-- ST_MIN_Scen_Minimum table (on ST_Scen)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_MIN_Scen_Minimum` (
    `ST_MIN_ST_ID` int NOT NULL,
    `Metadata_ST_MIN` int NOT NULL,
    `ST_MIN_UTL_ID` smallint NOT NULL COMMENT 'Minimum utilization of the stage capacity required for a performance to take place.'
)
PRIMARY KEY (`ST_MIN_ST_ID`)
DISTRIBUTED BY HASH(`ST_MIN_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "foreign_key_constraints" = "(ST_MIN_ST_ID) REFERENCES anchors.ST_Scen(ST_ID);(ST_MIN_UTL_ID) REFERENCES knots.UTL_Utnyttjande(UTL_ID)"
);
-- AC_NAM_Skådespelare_Namn is in the encryption group PII, which is not used: this database does not encrypt
-- in this temporalization, so the values are stored as they are
-- Historized attribute table -----------------------------------------------------------------------------------------
-- AC_NAM_Skådespelare_Namn table (on AC_Skådespelare)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_NAM_AC_ID to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`AC_NAM_Skådespelare_Namn` (
    `AC_NAM_AC_ID` smallint NOT NULL,
    `AC_NAM_ChangedAt` datetime NOT NULL,
    `Metadata_AC_NAM` int NOT NULL,
    `AC_NAM_Skådespelare_Namn` varchar(168) NOT NULL COMMENT 'Name of the actor, such as a stage name. Historized, since it may change over time.'
)
PRIMARY KEY (`AC_NAM_AC_ID`, `AC_NAM_ChangedAt`)
DISTRIBUTED BY HASH(`AC_NAM_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare"
);
-- Knotted static attribute table -------------------------------------------------------------------------------------
-- AC_GEN_Skådespelare_Kön table (on AC_Skådespelare)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_GEN_AC_ID to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_GEN_GEN_ID to GEN_Kön is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`AC_GEN_Skådespelare_Kön` (
    `AC_GEN_AC_ID` smallint NOT NULL,
    `Metadata_AC_GEN` int NOT NULL,
    `AC_GEN_GEN_ID` smallint NOT NULL COMMENT 'Gender of the actor.'
)
PRIMARY KEY (`AC_GEN_AC_ID`)
DISTRIBUTED BY HASH(`AC_GEN_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare"
);
-- Knotted historized attribute table ---------------------------------------------------------------------------------
-- AC_PLV_Skådespelare_Yrkesnivå table (on AC_Skådespelare)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_PLV_AC_ID to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_PLV_PLV_ID to PLV_Yrkesnivå is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` (
    `AC_PLV_AC_ID` smallint NOT NULL,
    `AC_PLV_ChangedAt` datetime NOT NULL,
    `Metadata_AC_PLV` int NOT NULL,
    `AC_PLV_PLV_ID` smallint NOT NULL COMMENT 'Professional level of the actor, which may change as the actor gains experience.'
)
PRIMARY KEY (`AC_PLV_AC_ID`, `AC_PLV_ChangedAt`)
DISTRIBUTED BY HASH(`AC_PLV_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- PR_NAM_Föreställning_Namn table (on PR_Föreställning)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_NAM_PR_ID to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`PR_NAM_Föreställning_Namn` (
    `PR_NAM_PR_ID` bigint NOT NULL,
    `Metadata_PR_NAM` int NOT NULL,
    `PR_NAM_Föreställning_Namn` varchar(168) NOT NULL COMMENT 'Name or title of the program.'
)
PRIMARY KEY (`PR_NAM_PR_ID`)
DISTRIBUTED BY HASH(`PR_NAM_PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Föreställning"
);
-- Historized attribute table -----------------------------------------------------------------------------------------
-- PR_LEN_Föreställning_Längd table (on PR_Föreställning)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_LEN_PR_ID to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `attributes`.`PR_LEN_Föreställning_Längd` (
    `PR_LEN_PR_ID` bigint NOT NULL,
    `PR_LEN_ChangedAt` date NOT NULL,
    `Metadata_PR_LEN` int NOT NULL,
    `PR_LEN_Föreställning_Längd` varchar(21) NOT NULL COMMENT 'Running time of the program. Historized, since the program may be shortened or extended over time.'
)
PRIMARY KEY (`PR_LEN_PR_ID`, `PR_LEN_ChangedAt`)
DISTRIBUTED BY HASH(`PR_LEN_PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Föreställning"
);
