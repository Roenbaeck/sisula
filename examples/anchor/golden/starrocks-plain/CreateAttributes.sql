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
CREATE TABLE IF NOT EXISTS `public`.`EV_DAT_Event_Date` (
    `EV_ID` int NOT NULL,
    `EV_DAT_Event_Date` datetime NOT NULL COMMENT 'Date and time when the event took place.'
)
PRIMARY KEY (`EV_ID`)
DISTRIBUTED BY HASH(`EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_ID) REFERENCES public.EV_Event(EV_ID)"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- EV_AUD_Event_Audience table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`EV_AUD_Event_Audience` (
    `EV_ID` int NOT NULL,
    `EV_AUD_Event_Audience` int NOT NULL COMMENT 'Number of people in the audience at the event.'
)
PRIMARY KEY (`EV_ID`)
DISTRIBUTED BY HASH(`EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_ID) REFERENCES public.EV_Event(EV_ID)"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- EV_REV_Event_Revenue table (on EV_Event)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`EV_REV_Event_Revenue` (
    `EV_ID` int NOT NULL,
    `EV_REV_Event_Revenue` decimal(19,4) NOT NULL COMMENT 'Revenue from ticket sales for the event.'
)
PRIMARY KEY (`EV_ID`)
DISTRIBUTED BY HASH(`EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_ID) REFERENCES public.EV_Event(EV_ID)"
);
-- Historized attribute table -----------------------------------------------------------------------------------------
-- ST_NAM_Stage_Name table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`ST_NAM_Stage_Name` (
    `ST_ID` int NOT NULL,
    `ST_NAM_ChangedAt` datetime NOT NULL,
    `ST_NAM_Stage_Name` varchar(168) NOT NULL COMMENT 'Name of the stage. Historized, since a stage may be renamed over time.'
)
PRIMARY KEY (`ST_ID`, `ST_NAM_ChangedAt`)
DISTRIBUTED BY HASH(`ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "foreign_key_constraints" = "(ST_ID) REFERENCES public.ST_Stage(ST_ID)"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- ST_LOC_Stage_Location table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`ST_LOC_Stage_Location` (
    `ST_ID` int NOT NULL,
    `ST_LOC_Stage_Location` varchar(1048576) NOT NULL COMMENT 'Geographic location of the stage as a geography point.',
    `ST_LOC_Checksum` bigint AS xx_hash3_64(CAST(`ST_LOC_Stage_Location` AS VARCHAR))
)
PRIMARY KEY (`ST_ID`)
DISTRIBUTED BY HASH(`ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "foreign_key_constraints" = "(ST_ID) REFERENCES public.ST_Stage(ST_ID)"
);
-- Knotted historized attribute table ---------------------------------------------------------------------------------
-- ST_AVG_Stage_Average table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`ST_AVG_Stage_Average` (
    `ST_ID` int NOT NULL,
    `ST_AVG_ChangedAt` datetime NOT NULL,
    `UTL_ID` smallint NOT NULL COMMENT 'Average utilization of the stage capacity, recalculated over time.'
)
PRIMARY KEY (`ST_ID`, `ST_AVG_ChangedAt`)
DISTRIBUTED BY HASH(`ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "foreign_key_constraints" = "(ST_ID) REFERENCES public.ST_Stage(ST_ID);(UTL_ID) REFERENCES public.UTL_Utilization(UTL_ID)"
);
-- Knotted static attribute table -------------------------------------------------------------------------------------
-- ST_MIN_Stage_Minimum table (on ST_Stage)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`ST_MIN_Stage_Minimum` (
    `ST_ID` int NOT NULL,
    `UTL_ID` smallint NOT NULL COMMENT 'Minimum utilization of the stage capacity required for a performance to take place.'
)
PRIMARY KEY (`ST_ID`)
DISTRIBUTED BY HASH(`ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "foreign_key_constraints" = "(ST_ID) REFERENCES public.ST_Stage(ST_ID);(UTL_ID) REFERENCES public.UTL_Utilization(UTL_ID)"
);
-- Historized attribute table -----------------------------------------------------------------------------------------
-- AC_NAM_Actor_Name table (on AC_Actor)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`AC_NAM_Actor_Name` (
    `AC_ID` int NOT NULL,
    `AC_NAM_ChangedAt` datetime NOT NULL,
    `AC_NAM_Actor_Name` varchar(168) NOT NULL COMMENT 'Name of the actor, such as a stage name. Historized, since it may change over time.'
)
PRIMARY KEY (`AC_ID`, `AC_NAM_ChangedAt`)
DISTRIBUTED BY HASH(`AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "foreign_key_constraints" = "(AC_ID) REFERENCES public.AC_Actor(AC_ID)"
);
-- Knotted static attribute table -------------------------------------------------------------------------------------
-- AC_GEN_Actor_Gender table (on AC_Actor)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`AC_GEN_Actor_Gender` (
    `AC_ID` int NOT NULL,
    `GEN_ID` smallint NOT NULL COMMENT 'Gender of the actor.'
)
PRIMARY KEY (`AC_ID`)
DISTRIBUTED BY HASH(`AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "foreign_key_constraints" = "(AC_ID) REFERENCES public.AC_Actor(AC_ID);(GEN_ID) REFERENCES public.GEN_Gender(GEN_ID)"
);
-- Knotted historized attribute table ---------------------------------------------------------------------------------
-- AC_PLV_Actor_ProfessionalLevel table (on AC_Actor)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`AC_PLV_Actor_ProfessionalLevel` (
    `AC_ID` int NOT NULL,
    `AC_PLV_ChangedAt` datetime NOT NULL,
    `PLV_ID` smallint NOT NULL COMMENT 'Professional level of the actor, which may change as the actor gains experience.'
)
PRIMARY KEY (`AC_ID`, `AC_PLV_ChangedAt`)
DISTRIBUTED BY HASH(`AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "foreign_key_constraints" = "(AC_ID) REFERENCES public.AC_Actor(AC_ID);(PLV_ID) REFERENCES public.PLV_ProfessionalLevel(PLV_ID)"
);
-- Static attribute table ---------------------------------------------------------------------------------------------
-- PR_NAM_Program_Name table (on PR_Program)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`PR_NAM_Program_Name` (
    `PR_ID` int NOT NULL,
    `PR_NAM_Program_Name` varchar(168) NOT NULL COMMENT 'Name or title of the program.'
)
PRIMARY KEY (`PR_ID`)
DISTRIBUTED BY HASH(`PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program",
    "foreign_key_constraints" = "(PR_ID) REFERENCES public.PR_Program(PR_ID)"
);
-- Historized attribute table -----------------------------------------------------------------------------------------
-- PR_LEN_Program_Length table (on PR_Program)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`PR_LEN_Program_Length` (
    `PR_ID` int NOT NULL,
    `PR_LEN_ChangedAt` date NOT NULL,
    `PR_LEN_Program_Length` varchar(21) NOT NULL COMMENT 'Running time of the program. Historized, since the program may be shortened or extended over time.'
)
PRIMARY KEY (`PR_ID`, `PR_LEN_ChangedAt`)
DISTRIBUTED BY HASH(`PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program",
    "foreign_key_constraints" = "(PR_ID) REFERENCES public.PR_Program(PR_ID)"
);
