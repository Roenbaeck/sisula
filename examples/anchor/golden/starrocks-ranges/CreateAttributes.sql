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
-- EV_DAT_Event_Date table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_DAT_Event_Date` (
    `EV_DAT_EV_ID` bigint NOT NULL,
    `Metadata_EV_DAT` bigint NOT NULL,
    `EV_DAT_Event_Date` datetime NOT NULL COMMENT 'Date and time when the event took place.'
)
PRIMARY KEY (`EV_DAT_EV_ID`)
DISTRIBUTED BY HASH(`EV_DAT_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_DAT_EV_ID) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- EV_AUD_Event_Audience table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_AUD_Event_Audience` (
    `EV_AUD_EV_ID` bigint NOT NULL,
    `Metadata_EV_AUD` bigint NOT NULL,
    `EV_AUD_Event_Audience` int NOT NULL COMMENT 'Number of people in the audience at the event.'
)
PRIMARY KEY (`EV_AUD_EV_ID`)
DISTRIBUTED BY HASH(`EV_AUD_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_AUD_EV_ID) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- EV_REV_Event_Revenue table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_REV_Event_Revenue` (
    `EV_REV_EV_ID` bigint NOT NULL,
    `Metadata_EV_REV` bigint NOT NULL,
    `EV_REV_Event_Revenue` decimal(19,4) NOT NULL COMMENT 'Revenue from ticket sales for the event.'
)
PRIMARY KEY (`EV_REV_EV_ID`)
DISTRIBUTED BY HASH(`EV_REV_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_REV_EV_ID) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- Historized attribute table -----------------------------------------------------------------------------------------
-- EV_STA_Event_Status table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_STA_Event_Status` (
    `EV_STA_EV_ID` bigint NOT NULL,
    `EV_STA_ChangedAt` datetime NOT NULL,
    `Metadata_EV_STA` bigint NOT NULL,
    `EV_STA_Event_Status` varchar(80) NOT NULL COMMENT 'Status of the event, which may change until it has taken place.'
)
PRIMARY KEY (`EV_STA_EV_ID`, `EV_STA_ChangedAt`)
DISTRIBUTED BY HASH(`EV_STA_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_STA_EV_ID) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- Knotted static attribute table -------------------------------------------------------------------------------------
-- EV_UTL_Event_Utilization table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_UTL_Event_Utilization` (
    `EV_UTL_EV_ID` bigint NOT NULL,
    `Metadata_EV_UTL` bigint NOT NULL,
    `EV_UTL_UTL_ID` smallint NOT NULL
)
PRIMARY KEY (`EV_UTL_EV_ID`)
DISTRIBUTED BY HASH(`EV_UTL_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_UTL_EV_ID) REFERENCES nexuses.EV_Event(EV_ID);(EV_UTL_UTL_ID) REFERENCES knots.UTL_Utilization(UTL_ID)"
);
-- Knotted historized attribute table ---------------------------------------------------------------------------------
-- EV_LVL_Event_Level table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_LVL_Event_Level` (
    `EV_LVL_EV_ID` bigint NOT NULL,
    `EV_LVL_ChangedAt` date NOT NULL,
    `Metadata_EV_LVL` bigint NOT NULL,
    `EV_LVL_PLV_ID` smallint NOT NULL COMMENT 'Professional level required for the event, over time.'
)
PRIMARY KEY (`EV_LVL_EV_ID`, `EV_LVL_ChangedAt`)
DISTRIBUTED BY HASH(`EV_LVL_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_LVL_EV_ID) REFERENCES nexuses.EV_Event(EV_ID);(EV_LVL_PLV_ID) REFERENCES knots.PLV_ProfessionalLevel(PLV_ID)"
);
-- Historized attribute table -----------------------------------------------------------------------------------------
-- ST_NAM_Stage_Name table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_NAM_Stage_Name` (
    `ST_NAM_ST_ID` int NOT NULL,
    `ST_NAM_ChangedAt` datetime NOT NULL,
    `Metadata_ST_NAM` bigint NOT NULL,
    `ST_NAM_Stage_Name` varchar(168) NOT NULL COMMENT 'Name of the stage. Historized, since a stage may be renamed over time.'
)
PRIMARY KEY (`ST_NAM_ST_ID`, `ST_NAM_ChangedAt`)
DISTRIBUTED BY HASH(`ST_NAM_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "foreign_key_constraints" = "(ST_NAM_ST_ID) REFERENCES anchors.ST_Stage(ST_ID)"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- ST_LOC_Stage_Location table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_LOC_Stage_Location` (
    `ST_LOC_ST_ID` int NOT NULL,
    `Metadata_ST_LOC` bigint NOT NULL,
    `ST_LOC_Stage_Location` varchar(1048576) NOT NULL COMMENT 'Geographic location of the stage as a geography point.',
    `ST_LOC_Checksum` bigint AS xx_hash3_64(CAST(`ST_LOC_Stage_Location` AS VARCHAR))
)
PRIMARY KEY (`ST_LOC_ST_ID`)
DISTRIBUTED BY HASH(`ST_LOC_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "foreign_key_constraints" = "(ST_LOC_ST_ID) REFERENCES anchors.ST_Stage(ST_ID)"
);
-- Knotted historized attribute table ---------------------------------------------------------------------------------
-- ST_AVG_Stage_Average table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_AVG_Stage_Average` (
    `ST_AVG_ST_ID` int NOT NULL,
    `ST_AVG_ChangedAt` datetime NOT NULL,
    `Metadata_ST_AVG` bigint NOT NULL,
    `ST_AVG_UTL_ID` smallint NOT NULL COMMENT 'Average utilization of the stage capacity, recalculated over time.'
)
PRIMARY KEY (`ST_AVG_ST_ID`, `ST_AVG_ChangedAt`)
DISTRIBUTED BY HASH(`ST_AVG_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "foreign_key_constraints" = "(ST_AVG_ST_ID) REFERENCES anchors.ST_Stage(ST_ID);(ST_AVG_UTL_ID) REFERENCES knots.UTL_Utilization(UTL_ID)"
);
-- Knotted static attribute table -------------------------------------------------------------------------------------
-- ST_MIN_Stage_Minimum table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_MIN_Stage_Minimum` (
    `ST_MIN_ST_ID` int NOT NULL,
    `Metadata_ST_MIN` bigint NOT NULL,
    `ST_MIN_UTL_ID` smallint NOT NULL COMMENT 'Minimum utilization of the stage capacity required for a performance to take place.'
)
PRIMARY KEY (`ST_MIN_ST_ID`)
DISTRIBUTED BY HASH(`ST_MIN_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "foreign_key_constraints" = "(ST_MIN_ST_ID) REFERENCES anchors.ST_Stage(ST_ID);(ST_MIN_UTL_ID) REFERENCES knots.UTL_Utilization(UTL_ID)"
);
-- AC_NAM_Actor_Name is in the encryption group PII, which is not used: this database does not encrypt
-- in this temporalization, so the values are stored as they are
-- Historized attribute table -----------------------------------------------------------------------------------------
-- AC_NAM_Actor_Name table (on AC_Actor)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`AC_NAM_Actor_Name` (
    `AC_NAM_AC_ID` smallint NOT NULL,
    `AC_NAM_ChangedAt` datetime NOT NULL,
    `Metadata_AC_NAM` bigint NOT NULL,
    `AC_NAM_Actor_Name` varchar(168) NOT NULL COMMENT 'Name of the actor, such as a stage name. Historized, since it may change over time.'
)
PRIMARY KEY (`AC_NAM_AC_ID`, `AC_NAM_ChangedAt`)
DISTRIBUTED BY HASH(`AC_NAM_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "foreign_key_constraints" = "(AC_NAM_AC_ID) REFERENCES anchors.AC_Actor(AC_ID)"
);
-- Knotted static attribute table -------------------------------------------------------------------------------------
-- AC_GEN_Actor_Gender table (on AC_Actor)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`AC_GEN_Actor_Gender` (
    `AC_GEN_AC_ID` smallint NOT NULL,
    `Metadata_AC_GEN` bigint NOT NULL,
    `AC_GEN_GEN_ID` smallint NOT NULL COMMENT 'Gender of the actor.'
)
PRIMARY KEY (`AC_GEN_AC_ID`)
DISTRIBUTED BY HASH(`AC_GEN_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "foreign_key_constraints" = "(AC_GEN_AC_ID) REFERENCES anchors.AC_Actor(AC_ID);(AC_GEN_GEN_ID) REFERENCES knots.GEN_Gender(GEN_ID)"
);
-- Knotted historized attribute table ---------------------------------------------------------------------------------
-- AC_PLV_Actor_ProfessionalLevel table (on AC_Actor)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`AC_PLV_Actor_ProfessionalLevel` (
    `AC_PLV_AC_ID` smallint NOT NULL,
    `AC_PLV_ChangedAt` datetime NOT NULL,
    `Metadata_AC_PLV` bigint NOT NULL,
    `AC_PLV_PLV_ID` smallint NOT NULL COMMENT 'Professional level of the actor, which may change as the actor gains experience.'
)
PRIMARY KEY (`AC_PLV_AC_ID`, `AC_PLV_ChangedAt`)
DISTRIBUTED BY HASH(`AC_PLV_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "foreign_key_constraints" = "(AC_PLV_AC_ID) REFERENCES anchors.AC_Actor(AC_ID);(AC_PLV_PLV_ID) REFERENCES knots.PLV_ProfessionalLevel(PLV_ID)"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- PR_NAM_Program_Name table (on PR_Program)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`PR_NAM_Program_Name` (
    `PR_NAM_PR_ID` bigint NOT NULL,
    `Metadata_PR_NAM` bigint NOT NULL,
    `PR_NAM_Program_Name` varchar(168) NOT NULL COMMENT 'Name or title of the program.'
)
PRIMARY KEY (`PR_NAM_PR_ID`)
DISTRIBUTED BY HASH(`PR_NAM_PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program",
    "foreign_key_constraints" = "(PR_NAM_PR_ID) REFERENCES anchors.PR_Program(PR_ID)"
);
-- Historized attribute table -----------------------------------------------------------------------------------------
-- PR_LEN_Program_Length table (on PR_Program)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`PR_LEN_Program_Length` (
    `PR_LEN_PR_ID` bigint NOT NULL,
    `PR_LEN_ChangedAt` date NOT NULL,
    `Metadata_PR_LEN` bigint NOT NULL,
    `PR_LEN_Program_Length` varchar(21) NOT NULL COMMENT 'Running time of the program. Historized, since the program may be shortened or extended over time.'
)
PRIMARY KEY (`PR_LEN_PR_ID`, `PR_LEN_ChangedAt`)
DISTRIBUTED BY HASH(`PR_LEN_PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program",
    "foreign_key_constraints" = "(PR_LEN_PR_ID) REFERENCES anchors.PR_Program(PR_ID)"
);
