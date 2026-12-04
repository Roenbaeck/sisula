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
-- EV_DAT_Event_Date_Fact table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_DAT_Event_Date_Fact` (
    `EV_DAT_EV_ID` bigint NOT NULL,
    `EV_DAT_ID` bigint NOT NULL,
    `EV_DAT_Event_Date` datetime NOT NULL COMMENT 'Date and time when the event took place.'
)
PRIMARY KEY (`EV_DAT_EV_ID`, `EV_DAT_ID`)
DISTRIBUTED BY HASH(`EV_DAT_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "unique_constraints" = "EV_DAT_ID",
    "foreign_key_constraints" = "(EV_DAT_EV_ID) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_DAT_Event_Date_Meta table (of EV_DAT_Event_Date_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_DAT_Event_Date_Meta` (
    `EV_DAT_ID` bigint NOT NULL,
    `EV_DAT_Who` smallint NOT NULL,
    `EV_DAT_PositedAt` datetime NOT NULL,
    `EV_DAT_Confidence` decimal(7,3) NOT NULL,
    `Metadata_EV_DAT` bigint NOT NULL,
    `EV_DAT_Stance` char(1) AS (
        CASE
            WHEN `EV_DAT_Confidence` > 0.25 THEN '+'
            WHEN `EV_DAT_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_DAT_ID`, `EV_DAT_Who`, `EV_DAT_PositedAt`)
DISTRIBUTED BY HASH(`EV_DAT_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(EV_DAT_ID) REFERENCES attributes.EV_DAT_Event_Date_Fact(EV_DAT_ID)"
);
-- Static attribute posit table ---------------------------------------------------------------------------------------
-- EV_AUD_Event_Audience_Fact table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_AUD_Event_Audience_Fact` (
    `EV_AUD_EV_ID` bigint NOT NULL,
    `EV_AUD_ID` bigint NOT NULL,
    `EV_AUD_Event_Audience` int NOT NULL COMMENT 'Number of people in the audience at the event.'
)
PRIMARY KEY (`EV_AUD_EV_ID`, `EV_AUD_ID`)
DISTRIBUTED BY HASH(`EV_AUD_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "unique_constraints" = "EV_AUD_ID",
    "foreign_key_constraints" = "(EV_AUD_EV_ID) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_AUD_Event_Audience_Meta table (of EV_AUD_Event_Audience_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_AUD_Event_Audience_Meta` (
    `EV_AUD_ID` bigint NOT NULL,
    `EV_AUD_Who` smallint NOT NULL,
    `EV_AUD_PositedAt` datetime NOT NULL,
    `EV_AUD_Confidence` decimal(7,3) NOT NULL,
    `Metadata_EV_AUD` bigint NOT NULL,
    `EV_AUD_Stance` char(1) AS (
        CASE
            WHEN `EV_AUD_Confidence` > 0.25 THEN '+'
            WHEN `EV_AUD_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_AUD_ID`, `EV_AUD_Who`, `EV_AUD_PositedAt`)
DISTRIBUTED BY HASH(`EV_AUD_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(EV_AUD_ID) REFERENCES attributes.EV_AUD_Event_Audience_Fact(EV_AUD_ID)"
);
-- Static attribute posit table ---------------------------------------------------------------------------------------
-- EV_REV_Event_Revenue_Fact table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_REV_Event_Revenue_Fact` (
    `EV_REV_EV_ID` bigint NOT NULL,
    `EV_REV_ID` bigint NOT NULL,
    `EV_REV_Event_Revenue` decimal(19,4) NOT NULL COMMENT 'Revenue from ticket sales for the event.'
)
PRIMARY KEY (`EV_REV_EV_ID`, `EV_REV_ID`)
DISTRIBUTED BY HASH(`EV_REV_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "unique_constraints" = "EV_REV_ID",
    "foreign_key_constraints" = "(EV_REV_EV_ID) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_REV_Event_Revenue_Meta table (of EV_REV_Event_Revenue_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_REV_Event_Revenue_Meta` (
    `EV_REV_ID` bigint NOT NULL,
    `EV_REV_Who` smallint NOT NULL,
    `EV_REV_PositedAt` datetime NOT NULL,
    `EV_REV_Confidence` decimal(7,3) NOT NULL,
    `Metadata_EV_REV` bigint NOT NULL,
    `EV_REV_Stance` char(1) AS (
        CASE
            WHEN `EV_REV_Confidence` > 0.25 THEN '+'
            WHEN `EV_REV_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_REV_ID`, `EV_REV_Who`, `EV_REV_PositedAt`)
DISTRIBUTED BY HASH(`EV_REV_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(EV_REV_ID) REFERENCES attributes.EV_REV_Event_Revenue_Fact(EV_REV_ID)"
);
-- Historized attribute posit table -----------------------------------------------------------------------------------
-- EV_STA_Event_Status_Fact table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_STA_Event_Status_Fact` (
    `EV_STA_EV_ID` bigint NOT NULL,
    `EV_STA_ID` bigint NOT NULL,
    `EV_STA_ChangedAt` datetime NOT NULL,
    `EV_STA_Event_Status` varchar(80) NOT NULL COMMENT 'Status of the event, which may change until it has taken place.'
)
PRIMARY KEY (`EV_STA_EV_ID`, `EV_STA_ID`)
DISTRIBUTED BY HASH(`EV_STA_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "unique_constraints" = "EV_STA_ID",
    "foreign_key_constraints" = "(EV_STA_EV_ID) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_STA_Event_Status_Meta table (of EV_STA_Event_Status_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_STA_Event_Status_Meta` (
    `EV_STA_ID` bigint NOT NULL,
    `EV_STA_Who` smallint NOT NULL,
    `EV_STA_PositedAt` datetime NOT NULL,
    `EV_STA_Confidence` decimal(7,3) NOT NULL,
    `Metadata_EV_STA` bigint NOT NULL,
    `EV_STA_Stance` char(1) AS (
        CASE
            WHEN `EV_STA_Confidence` > 0.25 THEN '+'
            WHEN `EV_STA_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_STA_ID`, `EV_STA_Who`, `EV_STA_PositedAt`)
DISTRIBUTED BY HASH(`EV_STA_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(EV_STA_ID) REFERENCES attributes.EV_STA_Event_Status_Fact(EV_STA_ID)"
);
-- Knotted static attribute posit table -------------------------------------------------------------------------------
-- EV_UTL_Event_Utilization_Fact table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_UTL_Event_Utilization_Fact` (
    `EV_UTL_EV_ID` bigint NOT NULL,
    `EV_UTL_ID` bigint NOT NULL,
    `EV_UTL_UTL_ID` smallint NOT NULL
)
PRIMARY KEY (`EV_UTL_EV_ID`, `EV_UTL_ID`)
DISTRIBUTED BY HASH(`EV_UTL_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "unique_constraints" = "EV_UTL_ID",
    "foreign_key_constraints" = "(EV_UTL_EV_ID) REFERENCES nexuses.EV_Event(EV_ID);(EV_UTL_UTL_ID) REFERENCES knots.UTL_Utilization(UTL_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_UTL_Event_Utilization_Meta table (of EV_UTL_Event_Utilization_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_UTL_Event_Utilization_Meta` (
    `EV_UTL_ID` bigint NOT NULL,
    `EV_UTL_Who` smallint NOT NULL,
    `EV_UTL_PositedAt` datetime NOT NULL,
    `EV_UTL_Confidence` decimal(7,3) NOT NULL,
    `Metadata_EV_UTL` bigint NOT NULL,
    `EV_UTL_Stance` char(1) AS (
        CASE
            WHEN `EV_UTL_Confidence` > 0.25 THEN '+'
            WHEN `EV_UTL_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_UTL_ID`, `EV_UTL_Who`, `EV_UTL_PositedAt`)
DISTRIBUTED BY HASH(`EV_UTL_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(EV_UTL_ID) REFERENCES attributes.EV_UTL_Event_Utilization_Fact(EV_UTL_ID)"
);
-- Knotted historized attribute posit table ---------------------------------------------------------------------------
-- EV_LVL_Event_Level_Fact table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_LVL_Event_Level_Fact` (
    `EV_LVL_EV_ID` bigint NOT NULL,
    `EV_LVL_ID` bigint NOT NULL,
    `EV_LVL_ChangedAt` date NOT NULL,
    `EV_LVL_PLV_ID` smallint NOT NULL COMMENT 'Professional level required for the event, over time.'
)
PRIMARY KEY (`EV_LVL_EV_ID`, `EV_LVL_ID`)
DISTRIBUTED BY HASH(`EV_LVL_EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "unique_constraints" = "EV_LVL_ID",
    "foreign_key_constraints" = "(EV_LVL_EV_ID) REFERENCES nexuses.EV_Event(EV_ID);(EV_LVL_PLV_ID) REFERENCES knots.PLV_ProfessionalLevel(PLV_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- EV_LVL_Event_Level_Meta table (of EV_LVL_Event_Level_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`EV_LVL_Event_Level_Meta` (
    `EV_LVL_ID` bigint NOT NULL,
    `EV_LVL_Who` smallint NOT NULL,
    `EV_LVL_PositedAt` datetime NOT NULL,
    `EV_LVL_Confidence` decimal(7,3) NOT NULL,
    `Metadata_EV_LVL` bigint NOT NULL,
    `EV_LVL_Stance` char(1) AS (
        CASE
            WHEN `EV_LVL_Confidence` > 0.25 THEN '+'
            WHEN `EV_LVL_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_LVL_ID`, `EV_LVL_Who`, `EV_LVL_PositedAt`)
DISTRIBUTED BY HASH(`EV_LVL_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(EV_LVL_ID) REFERENCES attributes.EV_LVL_Event_Level_Fact(EV_LVL_ID)"
);
-- Historized attribute posit table -----------------------------------------------------------------------------------
-- ST_NAM_Stage_Name_Fact table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_NAM_Stage_Name_Fact` (
    `ST_NAM_ST_ID` int NOT NULL,
    `ST_NAM_ID` bigint NOT NULL,
    `ST_NAM_ChangedAt` datetime NOT NULL,
    `ST_NAM_Stage_Name` varchar(168) NOT NULL COMMENT 'Name of the stage. Historized, since a stage may be renamed over time.'
)
PRIMARY KEY (`ST_NAM_ST_ID`, `ST_NAM_ID`)
DISTRIBUTED BY HASH(`ST_NAM_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "unique_constraints" = "ST_NAM_ID",
    "foreign_key_constraints" = "(ST_NAM_ST_ID) REFERENCES anchors.ST_Stage(ST_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- ST_NAM_Stage_Name_Meta table (of ST_NAM_Stage_Name_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_NAM_Stage_Name_Meta` (
    `ST_NAM_ID` bigint NOT NULL,
    `ST_NAM_Who` smallint NOT NULL,
    `ST_NAM_PositedAt` datetime NOT NULL,
    `ST_NAM_Confidence` decimal(7,3) NOT NULL,
    `Metadata_ST_NAM` bigint NOT NULL,
    `ST_NAM_Stance` char(1) AS (
        CASE
            WHEN `ST_NAM_Confidence` > 0.25 THEN '+'
            WHEN `ST_NAM_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_NAM_ID`, `ST_NAM_Who`, `ST_NAM_PositedAt`)
DISTRIBUTED BY HASH(`ST_NAM_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_NAM_ID) REFERENCES attributes.ST_NAM_Stage_Name_Fact(ST_NAM_ID)"
);
-- Static attribute posit table ---------------------------------------------------------------------------------------
-- ST_LOC_Stage_Location_Fact table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_LOC_Stage_Location_Fact` (
    `ST_LOC_ST_ID` int NOT NULL,
    `ST_LOC_ID` bigint NOT NULL,
    `ST_LOC_Stage_Location` varchar(1048576) NOT NULL COMMENT 'Geographic location of the stage as a geography point.',
    `ST_LOC_Checksum` bigint AS xx_hash3_64(CAST(`ST_LOC_Stage_Location` AS VARCHAR))
)
PRIMARY KEY (`ST_LOC_ST_ID`, `ST_LOC_ID`)
DISTRIBUTED BY HASH(`ST_LOC_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "unique_constraints" = "ST_LOC_ID",
    "foreign_key_constraints" = "(ST_LOC_ST_ID) REFERENCES anchors.ST_Stage(ST_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- ST_LOC_Stage_Location_Meta table (of ST_LOC_Stage_Location_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_LOC_Stage_Location_Meta` (
    `ST_LOC_ID` bigint NOT NULL,
    `ST_LOC_Who` smallint NOT NULL,
    `ST_LOC_PositedAt` datetime NOT NULL,
    `ST_LOC_Confidence` decimal(7,3) NOT NULL,
    `Metadata_ST_LOC` bigint NOT NULL,
    `ST_LOC_Stance` char(1) AS (
        CASE
            WHEN `ST_LOC_Confidence` > 0.25 THEN '+'
            WHEN `ST_LOC_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_LOC_ID`, `ST_LOC_Who`, `ST_LOC_PositedAt`)
DISTRIBUTED BY HASH(`ST_LOC_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_LOC_ID) REFERENCES attributes.ST_LOC_Stage_Location_Fact(ST_LOC_ID)"
);
-- Knotted historized attribute posit table ---------------------------------------------------------------------------
-- ST_AVG_Stage_Average_Fact table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_AVG_Stage_Average_Fact` (
    `ST_AVG_ST_ID` int NOT NULL,
    `ST_AVG_ID` bigint NOT NULL,
    `ST_AVG_ChangedAt` datetime NOT NULL,
    `ST_AVG_UTL_ID` smallint NOT NULL COMMENT 'Average utilization of the stage capacity, recalculated over time.'
)
PRIMARY KEY (`ST_AVG_ST_ID`, `ST_AVG_ID`)
DISTRIBUTED BY HASH(`ST_AVG_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "unique_constraints" = "ST_AVG_ID",
    "foreign_key_constraints" = "(ST_AVG_ST_ID) REFERENCES anchors.ST_Stage(ST_ID);(ST_AVG_UTL_ID) REFERENCES knots.UTL_Utilization(UTL_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- ST_AVG_Stage_Average_Meta table (of ST_AVG_Stage_Average_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_AVG_Stage_Average_Meta` (
    `ST_AVG_ID` bigint NOT NULL,
    `ST_AVG_Who` smallint NOT NULL,
    `ST_AVG_PositedAt` datetime NOT NULL,
    `ST_AVG_Confidence` decimal(7,3) NOT NULL,
    `Metadata_ST_AVG` bigint NOT NULL,
    `ST_AVG_Stance` char(1) AS (
        CASE
            WHEN `ST_AVG_Confidence` > 0.25 THEN '+'
            WHEN `ST_AVG_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_AVG_ID`, `ST_AVG_Who`, `ST_AVG_PositedAt`)
DISTRIBUTED BY HASH(`ST_AVG_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_AVG_ID) REFERENCES attributes.ST_AVG_Stage_Average_Fact(ST_AVG_ID)"
);
-- Knotted static attribute posit table -------------------------------------------------------------------------------
-- ST_MIN_Stage_Minimum_Fact table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_MIN_Stage_Minimum_Fact` (
    `ST_MIN_ST_ID` int NOT NULL,
    `ST_MIN_ID` bigint NOT NULL,
    `ST_MIN_UTL_ID` smallint NOT NULL COMMENT 'Minimum utilization of the stage capacity required for a performance to take place.'
)
PRIMARY KEY (`ST_MIN_ST_ID`, `ST_MIN_ID`)
DISTRIBUTED BY HASH(`ST_MIN_ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "unique_constraints" = "ST_MIN_ID",
    "foreign_key_constraints" = "(ST_MIN_ST_ID) REFERENCES anchors.ST_Stage(ST_ID);(ST_MIN_UTL_ID) REFERENCES knots.UTL_Utilization(UTL_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- ST_MIN_Stage_Minimum_Meta table (of ST_MIN_Stage_Minimum_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`ST_MIN_Stage_Minimum_Meta` (
    `ST_MIN_ID` bigint NOT NULL,
    `ST_MIN_Who` smallint NOT NULL,
    `ST_MIN_PositedAt` datetime NOT NULL,
    `ST_MIN_Confidence` decimal(7,3) NOT NULL,
    `Metadata_ST_MIN` bigint NOT NULL,
    `ST_MIN_Stance` char(1) AS (
        CASE
            WHEN `ST_MIN_Confidence` > 0.25 THEN '+'
            WHEN `ST_MIN_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_MIN_ID`, `ST_MIN_Who`, `ST_MIN_PositedAt`)
DISTRIBUTED BY HASH(`ST_MIN_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_MIN_ID) REFERENCES attributes.ST_MIN_Stage_Minimum_Fact(ST_MIN_ID)"
);
-- AC_NAM_Actor_Name is in the encryption group PII, which is not used: this database does not encrypt
-- in this temporalization, so the values are stored as they are
-- Historized attribute posit table -----------------------------------------------------------------------------------
-- AC_NAM_Actor_Name_Fact table (on AC_Actor)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`AC_NAM_Actor_Name_Fact` (
    `AC_NAM_AC_ID` smallint NOT NULL,
    `AC_NAM_ID` bigint NOT NULL,
    `AC_NAM_ChangedAt` datetime NOT NULL,
    `AC_NAM_Actor_Name` varchar(168) NOT NULL COMMENT 'Name of the actor, such as a stage name. Historized, since it may change over time.'
)
PRIMARY KEY (`AC_NAM_AC_ID`, `AC_NAM_ID`)
DISTRIBUTED BY HASH(`AC_NAM_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "unique_constraints" = "AC_NAM_ID",
    "foreign_key_constraints" = "(AC_NAM_AC_ID) REFERENCES anchors.AC_Actor(AC_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- AC_NAM_Actor_Name_Meta table (of AC_NAM_Actor_Name_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`AC_NAM_Actor_Name_Meta` (
    `AC_NAM_ID` bigint NOT NULL,
    `AC_NAM_Who` smallint NOT NULL,
    `AC_NAM_PositedAt` datetime NOT NULL,
    `AC_NAM_Confidence` decimal(7,3) NOT NULL,
    `Metadata_AC_NAM` bigint NOT NULL,
    `AC_NAM_Stance` char(1) AS (
        CASE
            WHEN `AC_NAM_Confidence` > 0.25 THEN '+'
            WHEN `AC_NAM_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_NAM_ID`, `AC_NAM_Who`, `AC_NAM_PositedAt`)
DISTRIBUTED BY HASH(`AC_NAM_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_NAM_ID) REFERENCES attributes.AC_NAM_Actor_Name_Fact(AC_NAM_ID)"
);
-- Knotted static attribute posit table -------------------------------------------------------------------------------
-- AC_GEN_Actor_Gender_Fact table (on AC_Actor)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`AC_GEN_Actor_Gender_Fact` (
    `AC_GEN_AC_ID` smallint NOT NULL,
    `AC_GEN_ID` bigint NOT NULL,
    `AC_GEN_GEN_ID` smallint NOT NULL COMMENT 'Gender of the actor.'
)
PRIMARY KEY (`AC_GEN_AC_ID`, `AC_GEN_ID`)
DISTRIBUTED BY HASH(`AC_GEN_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "unique_constraints" = "AC_GEN_ID",
    "foreign_key_constraints" = "(AC_GEN_AC_ID) REFERENCES anchors.AC_Actor(AC_ID);(AC_GEN_GEN_ID) REFERENCES knots.GEN_Gender(GEN_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- AC_GEN_Actor_Gender_Meta table (of AC_GEN_Actor_Gender_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`AC_GEN_Actor_Gender_Meta` (
    `AC_GEN_ID` bigint NOT NULL,
    `AC_GEN_Who` smallint NOT NULL,
    `AC_GEN_PositedAt` datetime NOT NULL,
    `AC_GEN_Confidence` decimal(7,3) NOT NULL,
    `Metadata_AC_GEN` bigint NOT NULL,
    `AC_GEN_Stance` char(1) AS (
        CASE
            WHEN `AC_GEN_Confidence` > 0.25 THEN '+'
            WHEN `AC_GEN_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_GEN_ID`, `AC_GEN_Who`, `AC_GEN_PositedAt`)
DISTRIBUTED BY HASH(`AC_GEN_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_GEN_ID) REFERENCES attributes.AC_GEN_Actor_Gender_Fact(AC_GEN_ID)"
);
-- Knotted historized attribute posit table ---------------------------------------------------------------------------
-- AC_PLV_Actor_ProfessionalLevel_Fact table (on AC_Actor)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`AC_PLV_Actor_ProfessionalLevel_Fact` (
    `AC_PLV_AC_ID` smallint NOT NULL,
    `AC_PLV_ID` bigint NOT NULL,
    `AC_PLV_ChangedAt` datetime NOT NULL,
    `AC_PLV_PLV_ID` smallint NOT NULL COMMENT 'Professional level of the actor, which may change as the actor gains experience.'
)
PRIMARY KEY (`AC_PLV_AC_ID`, `AC_PLV_ID`)
DISTRIBUTED BY HASH(`AC_PLV_AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "unique_constraints" = "AC_PLV_ID",
    "foreign_key_constraints" = "(AC_PLV_AC_ID) REFERENCES anchors.AC_Actor(AC_ID);(AC_PLV_PLV_ID) REFERENCES knots.PLV_ProfessionalLevel(PLV_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- AC_PLV_Actor_ProfessionalLevel_Meta table (of AC_PLV_Actor_ProfessionalLevel_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`AC_PLV_Actor_ProfessionalLevel_Meta` (
    `AC_PLV_ID` bigint NOT NULL,
    `AC_PLV_Who` smallint NOT NULL,
    `AC_PLV_PositedAt` datetime NOT NULL,
    `AC_PLV_Confidence` decimal(7,3) NOT NULL,
    `Metadata_AC_PLV` bigint NOT NULL,
    `AC_PLV_Stance` char(1) AS (
        CASE
            WHEN `AC_PLV_Confidence` > 0.25 THEN '+'
            WHEN `AC_PLV_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_PLV_ID`, `AC_PLV_Who`, `AC_PLV_PositedAt`)
DISTRIBUTED BY HASH(`AC_PLV_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_PLV_ID) REFERENCES attributes.AC_PLV_Actor_ProfessionalLevel_Fact(AC_PLV_ID)"
);
-- Static attribute posit table ---------------------------------------------------------------------------------------
-- PR_NAM_Program_Name_Fact table (on PR_Program)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`PR_NAM_Program_Name_Fact` (
    `PR_NAM_PR_ID` bigint NOT NULL,
    `PR_NAM_ID` bigint NOT NULL,
    `PR_NAM_Program_Name` varchar(168) NOT NULL COMMENT 'Name or title of the program.'
)
PRIMARY KEY (`PR_NAM_PR_ID`, `PR_NAM_ID`)
DISTRIBUTED BY HASH(`PR_NAM_PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program",
    "unique_constraints" = "PR_NAM_ID",
    "foreign_key_constraints" = "(PR_NAM_PR_ID) REFERENCES anchors.PR_Program(PR_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- PR_NAM_Program_Name_Meta table (of PR_NAM_Program_Name_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`PR_NAM_Program_Name_Meta` (
    `PR_NAM_ID` bigint NOT NULL,
    `PR_NAM_Who` smallint NOT NULL,
    `PR_NAM_PositedAt` datetime NOT NULL,
    `PR_NAM_Confidence` decimal(7,3) NOT NULL,
    `Metadata_PR_NAM` bigint NOT NULL,
    `PR_NAM_Stance` char(1) AS (
        CASE
            WHEN `PR_NAM_Confidence` > 0.25 THEN '+'
            WHEN `PR_NAM_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`PR_NAM_ID`, `PR_NAM_Who`, `PR_NAM_PositedAt`)
DISTRIBUTED BY HASH(`PR_NAM_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(PR_NAM_ID) REFERENCES attributes.PR_NAM_Program_Name_Fact(PR_NAM_ID)"
);
-- Historized attribute posit table -----------------------------------------------------------------------------------
-- PR_LEN_Program_Length_Fact table (on PR_Program)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`PR_LEN_Program_Length_Fact` (
    `PR_LEN_PR_ID` bigint NOT NULL,
    `PR_LEN_ID` bigint NOT NULL,
    `PR_LEN_ChangedAt` date NOT NULL,
    `PR_LEN_Program_Length` varchar(21) NOT NULL COMMENT 'Running time of the program. Historized, since the program may be shortened or extended over time.'
)
PRIMARY KEY (`PR_LEN_PR_ID`, `PR_LEN_ID`)
DISTRIBUTED BY HASH(`PR_LEN_PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program",
    "unique_constraints" = "PR_LEN_ID",
    "foreign_key_constraints" = "(PR_LEN_PR_ID) REFERENCES anchors.PR_Program(PR_ID)"
);
-- Attribute annex table ----------------------------------------------------------------------------------------------
-- PR_LEN_Program_Length_Meta table (of PR_LEN_Program_Length_Fact)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `attributes`.`PR_LEN_Program_Length_Meta` (
    `PR_LEN_ID` bigint NOT NULL,
    `PR_LEN_Who` smallint NOT NULL,
    `PR_LEN_PositedAt` datetime NOT NULL,
    `PR_LEN_Confidence` decimal(7,3) NOT NULL,
    `Metadata_PR_LEN` bigint NOT NULL,
    `PR_LEN_Stance` char(1) AS (
        CASE
            WHEN `PR_LEN_Confidence` > 0.25 THEN '+'
            WHEN `PR_LEN_Confidence` = 0.25 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`PR_LEN_ID`, `PR_LEN_Who`, `PR_LEN_PositedAt`)
DISTRIBUTED BY HASH(`PR_LEN_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(PR_LEN_ID) REFERENCES attributes.PR_LEN_Program_Length_Fact(PR_LEN_ID)"
);
