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
-- PAT_ParentalType table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`PAT_ParentalType` (
    `PAT_ID` smallint NOT NULL,
    `Metadata_PAT` int NOT NULL,
    `PAT_ParentalType` varchar(168) NOT NULL COMMENT 'Kind of parent-child relationship between two actors, such as biological or adoptive parent.'
)
PRIMARY KEY (`PAT_ID`)
COMMENT 'Kind of parent-child relationship between two actors, such as biological or adoptive parent.'
DISTRIBUTED BY HASH(`PAT_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "PAT_ParentalType"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- GEN_Gender table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`GEN_Gender` (
    `GEN_ID` smallint NOT NULL,
    `Metadata_GEN` int NOT NULL,
    `GEN_Gender` varchar(168) NOT NULL COMMENT 'Gender of an actor.',
    `GEN_Checksum` bigint AS xx_hash3_64(CAST(`GEN_Gender` AS VARCHAR))
)
PRIMARY KEY (`GEN_ID`)
COMMENT 'Gender of an actor.'
DISTRIBUTED BY HASH(`GEN_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "GEN_Checksum"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- PLV_ProfessionalLevel table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`PLV_ProfessionalLevel` (
    `PLV_ID` smallint NOT NULL,
    `Metadata_PLV` int NOT NULL,
    `PLV_ProfessionalLevel` varchar(1048576) NOT NULL COMMENT 'Professional level of an actor, describing experience and seniority, such as amateur, trained or professional.',
    `PLV_Checksum` bigint AS xx_hash3_64(CAST(`PLV_ProfessionalLevel` AS VARCHAR))
)
PRIMARY KEY (`PLV_ID`)
COMMENT 'Professional level of an actor, describing experience and seniority, such as amateur, trained or professional.'
DISTRIBUTED BY HASH(`PLV_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "PLV_Checksum"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- UTL_Utilization table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`UTL_Utilization` (
    `UTL_ID` smallint NOT NULL,
    `Metadata_UTL` int NOT NULL,
    `UTL_Utilization` smallint NOT NULL COMMENT 'Utilization expressed as a percentage (0-100) of the capacity of a stage that is in use.'
)
PRIMARY KEY (`UTL_ID`)
COMMENT 'Utilization expressed as a percentage (0-100) of the capacity of a stage that is in use.'
DISTRIBUTED BY HASH(`UTL_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "UTL_Utilization"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- ONG_Ongoing table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`ONG_Ongoing` (
    `ONG_ID` smallint NOT NULL,
    `Metadata_ONG` int NOT NULL,
    `ONG_Ongoing` varchar(12) NOT NULL COMMENT 'Yes or No flag indicating whether a relationship is still ongoing or has ended.'
)
PRIMARY KEY (`ONG_ID`)
COMMENT 'Yes or No flag indicating whether a relationship is still ongoing or has ended.'
DISTRIBUTED BY HASH(`ONG_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "ONG_Ongoing"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- RAT_Rating table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`RAT_Rating` (
    `RAT_ID` smallint NOT NULL,
    `Metadata_RAT` int NOT NULL,
    `RAT_Rating` varchar(168) NOT NULL COMMENT 'Rating of how well an actor performs a part in a program, such as good, mediocre or bad.',
    `RAT_Checksum` bigint AS xx_hash3_64(CAST(`RAT_Rating` AS VARCHAR))
)
PRIMARY KEY (`RAT_ID`)
COMMENT 'Rating of how well an actor performs a part in a program, such as good, mediocre or bad.'
DISTRIBUTED BY HASH(`RAT_ID`) BUCKETS 1
PROPERTIES (
    "unique_constraints" = "RAT_Checksum"
);
-- Knot table ---------------------------------------------------------------------------------------------------------
-- ETY_EventType table
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `knots`.`ETY_EventType` (
    `ETY_ID` smallint NOT NULL,
    `Metadata_ETY` int NOT NULL,
    `ETY_EventType` varchar(168) NOT NULL,
    `ETY_Checksum` bigint AS xx_hash3_64(CAST(`ETY_EventType` AS VARCHAR))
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
-- ST_Stage table (with 4 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `anchors`.`ST_Stage` (
    `ST_ID` int NOT NULL,
    `Metadata_ST` int NOT NULL
)
PRIMARY KEY (`ST_ID`)
COMMENT 'A stage or venue where programs are played and events are held.'
DISTRIBUTED BY HASH(`ST_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage"
);
-- Anchor table -------------------------------------------------------------------------------------------------------
-- AC_Actor table (with 3 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `anchors`.`AC_Actor` (
    `AC_ID` smallint NOT NULL,
    `Metadata_AC` int NOT NULL
)
PRIMARY KEY (`AC_ID`)
COMMENT 'An actor, a person who performs parts in programs and is cast in events.'
DISTRIBUTED BY HASH(`AC_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor"
);
-- Anchor table -------------------------------------------------------------------------------------------------------
-- PR_Program table (with 2 attributes)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `anchors`.`PR_Program` (
    `PR_ID` bigint NOT NULL,
    `Metadata_PR` int NOT NULL
)
PRIMARY KEY (`PR_ID`)
DISTRIBUTED BY HASH(`PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program"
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
-- EV_Event table (with 6 attributes and 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `nexuses`.`EV_Event` (
    `EV_ID` bigint NOT NULL,
    `ST_ID_wasHeldAt` int NOT NULL COMMENT 'The stage at which the event was held.',
    `PR_ID_wasPlayed` bigint NOT NULL COMMENT 'The program that was played at the event.',
    `ETY_ID_of` smallint NOT NULL,
    `Metadata_EV` int NOT NULL
)
PRIMARY KEY (`EV_ID`)
COMMENT 'An event, a single performance of a program held at a stage at a specific date and time.'
DISTRIBUTED BY HASH(`EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(ST_ID_wasHeldAt) REFERENCES anchors.ST_Stage(ST_ID);(PR_ID_wasPlayed) REFERENCES anchors.PR_Program(PR_ID);(ETY_ID_of) REFERENCES knots.ETY_EventType(ETY_ID)"
);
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
    `Metadata_EV_DAT` int NOT NULL,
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
    `Metadata_EV_AUD` int NOT NULL,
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
    `Metadata_EV_REV` int NOT NULL,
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
    `Metadata_EV_STA` int NOT NULL,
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
    `Metadata_EV_UTL` int NOT NULL,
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
    `Metadata_EV_LVL` int NOT NULL,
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
    `Metadata_ST_NAM` int NOT NULL,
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
    `Metadata_ST_LOC` int NOT NULL,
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
    `Metadata_ST_AVG` int NOT NULL,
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
    `Metadata_ST_MIN` int NOT NULL,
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
    `Metadata_AC_NAM` int NOT NULL,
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
    `Metadata_AC_GEN` int NOT NULL,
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
    `Metadata_AC_PLV` int NOT NULL,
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
    `Metadata_PR_NAM` int NOT NULL,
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
    `Metadata_PR_LEN` int NOT NULL,
    `PR_LEN_Program_Length` varchar(21) NOT NULL COMMENT 'Running time of the program. Historized, since the program may be shortened or extended over time.'
)
PRIMARY KEY (`PR_LEN_PR_ID`, `PR_LEN_ChangedAt`)
DISTRIBUTED BY HASH(`PR_LEN_PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program",
    "foreign_key_constraints" = "(PR_LEN_PR_ID) REFERENCES anchors.PR_Program(PR_ID)"
);
-- TIES ---------------------------------------------------------------------------------------------------------------
--
-- Ties are used to represent relationships between entities.
-- They come in four flavors: static, historized, knotted static, and knotted historized.
-- Ties have cardinality, constraining how members may participate in the relationship.
-- Every entity that is a member in a tie has a specified role in the relationship.
-- Ties must have at least two anchor roles and zero or more knot roles.
--
-- A tie is a Primary Key table, on its identifiers (or all its roles, if it has none) and the changing time if it is
-- historized. Its key columns come first, as StarRocks requires. A table is distributed by one column only, so a tie is
-- hashed on the first role of its key that is an anchor or a nexus, and is in that one's colocation group: a join on that
-- role is made where the rows are, and a join on another role moves the rows of one side. A tie without identifiers is one
-- to one: each anchor is there once (at a changing time), which is declared and not enforced, and so are its references;
-- ic_<tie> finds what breaks them.
--
-- Knotted historized tie table ---------------------------------------------------------------------------------------
-- AC_partner_AC_with_ONG_currently table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_partner_AC_with_ONG_currently` (
    `AC_ID_partner` smallint NOT NULL COMMENT 'One of the actors in the partnership.',
    `AC_ID_with` smallint NOT NULL COMMENT 'The other actor in the partnership.',
    `ONG_ID_currently` smallint NOT NULL COMMENT 'Whether the partnership is still ongoing (Yes) or has ended (No).',
    `AC_partner_AC_with_ONG_currently_ChangedAt` datetime NOT NULL,
    `Metadata_AC_partner_AC_with_ONG_currently` int NOT NULL
)
PRIMARY KEY (
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
)
COMMENT 'Marriage or domestic partnership between two actors. This is a one-to-one relationship, since an actor can have at most one partner at any point in time. History is never deleted, so the end of a partnership is recorded by changing its ongoing status to No.'
DISTRIBUTED BY HASH(`AC_ID_partner`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "unique_constraints" = "AC_ID_partner,AC_partner_AC_with_ONG_currently_ChangedAt;AC_ID_with,AC_partner_AC_with_ONG_currently_ChangedAt",
    "foreign_key_constraints" = "(AC_ID_partner) REFERENCES anchors.AC_Actor(AC_ID);(AC_ID_with) REFERENCES anchors.AC_Actor(AC_ID);(ONG_ID_currently) REFERENCES knots.ONG_Ongoing(ONG_ID)"
);
-- Static tie table ---------------------------------------------------------------------------------------------------
-- AC_subset_PN_of table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_subset_PN_of` (
    `AC_ID_subset` smallint NOT NULL COMMENT 'An actor, a person who performs parts in programs and is cast in events.',
    `PN_ID_of` bigint NOT NULL COMMENT 'The person who is the actor.',
    `Metadata_AC_subset_PN_of` int NOT NULL
)
PRIMARY KEY (
    `AC_ID_subset`,
    `PN_ID_of`
)
DISTRIBUTED BY HASH(`AC_ID_subset`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "unique_constraints" = "AC_ID_subset;PN_ID_of",
    "foreign_key_constraints" = "(AC_ID_subset) REFERENCES anchors.AC_Actor(AC_ID);(PN_ID_of) REFERENCES anchors.PN_Person(PN_ID)"
);
-- Static tie table ---------------------------------------------------------------------------------------------------
-- EV_in_AC_wasCast table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`EV_in_AC_wasCast` (
    `EV_ID_in` bigint NOT NULL COMMENT 'The event the actor was cast in.',
    `AC_ID_wasCast` smallint NOT NULL COMMENT 'An actor cast in the event.',
    `Metadata_EV_in_AC_wasCast` int NOT NULL
)
PRIMARY KEY (
    `EV_ID_in`,
    `AC_ID_wasCast`
)
COMMENT 'The actors that were cast in an event, meaning those who performed at that performance.'
DISTRIBUTED BY HASH(`EV_ID_in`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(EV_ID_in) REFERENCES nexuses.EV_Event(EV_ID);(AC_ID_wasCast) REFERENCES anchors.AC_Actor(AC_ID)"
);
-- Knotted historized tie table ---------------------------------------------------------------------------------------
-- AC_part_PR_in_RAT_got table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_part_PR_in_RAT_got` (
    `AC_ID_part` smallint NOT NULL COMMENT 'The actor having a part in the program.',
    `PR_ID_in` bigint NOT NULL COMMENT 'The program the actor has a part in.',
    `AC_part_PR_in_RAT_got_ChangedAt` datetime NOT NULL,
    `RAT_ID_got` smallint NOT NULL COMMENT 'The rating the actor got for the part.',
    `Metadata_AC_part_PR_in_RAT_got` int NOT NULL
)
PRIMARY KEY (
    `AC_ID_part`,
    `PR_ID_in`,
    `AC_part_PR_in_RAT_got_ChangedAt`
)
COMMENT 'Actors having a part in a program, along with a rating of how well they perform the part. Historized, since the rating may change over time.'
DISTRIBUTED BY HASH(`AC_ID_part`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "foreign_key_constraints" = "(AC_ID_part) REFERENCES anchors.AC_Actor(AC_ID);(PR_ID_in) REFERENCES anchors.PR_Program(PR_ID);(RAT_ID_got) REFERENCES knots.RAT_Rating(RAT_ID)"
);
-- Historized tie table -----------------------------------------------------------------------------------------------
-- ST_at_PR_isPlaying table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`ST_at_PR_isPlaying` (
    `ST_ID_at` int NOT NULL COMMENT 'The stage where the program is playing.',
    `PR_ID_isPlaying` bigint NOT NULL COMMENT 'The program playing at the stage.',
    `ST_at_PR_isPlaying_ChangedAt` datetime NOT NULL,
    `Metadata_ST_at_PR_isPlaying` int NOT NULL
)
PRIMARY KEY (
    `ST_ID_at`,
    `PR_ID_isPlaying`,
    `ST_at_PR_isPlaying_ChangedAt`
)
COMMENT 'Programs that are currently playing at stages, meaning which stage is running which program. Historized over time.'
DISTRIBUTED BY HASH(`ST_ID_at`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "foreign_key_constraints" = "(ST_ID_at) REFERENCES anchors.ST_Stage(ST_ID);(PR_ID_isPlaying) REFERENCES anchors.PR_Program(PR_ID)"
);
-- Knotted static tie table -------------------------------------------------------------------------------------------
-- AC_parent_AC_child_PAT_having table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_parent_AC_child_PAT_having` (
    `AC_ID_parent` smallint NOT NULL COMMENT 'The actor who is the parent.',
    `AC_ID_child` smallint NOT NULL COMMENT 'The actor who is the child.',
    `PAT_ID_having` smallint NOT NULL COMMENT 'The type of parental relationship.',
    `Metadata_AC_parent_AC_child_PAT_having` int NOT NULL
)
PRIMARY KEY (
    `AC_ID_parent`,
    `AC_ID_child`,
    `PAT_ID_having`
)
COMMENT 'Parent-child relationships between actors, along with the type of parental relationship.'
DISTRIBUTED BY HASH(`AC_ID_parent`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "foreign_key_constraints" = "(AC_ID_parent) REFERENCES anchors.AC_Actor(AC_ID);(AC_ID_child) REFERENCES anchors.AC_Actor(AC_ID);(PAT_ID_having) REFERENCES knots.PAT_ParentalType(PAT_ID)"
);
-- Historized tie table -----------------------------------------------------------------------------------------------
-- PR_content_ST_location_EV_of table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`PR_content_ST_location_EV_of` (
    `PR_ID_content` bigint NOT NULL COMMENT 'The program that made up the content of the event.',
    `ST_ID_location` int NOT NULL COMMENT 'The stage where the event was located.',
    `EV_ID_of` bigint NOT NULL COMMENT 'The event.',
    `PR_content_ST_location_EV_of_ChangedAt` datetime NOT NULL,
    `Metadata_PR_content_ST_location_EV_of` int NOT NULL
)
PRIMARY KEY (
    `PR_ID_content`,
    `ST_ID_location`,
    `EV_ID_of`,
    `PR_content_ST_location_EV_of_ChangedAt`
)
COMMENT 'The program content and stage location of an event, connecting each event to what was played and where. This deliberately repeats the wasHeldAt and wasPlayed roles of the Event nexus, to show that the same fact can be modeled either as nexus roles or as a tie.'
DISTRIBUTED BY HASH(`PR_ID_content`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program",
    "unique_constraints" = "PR_ID_content,PR_content_ST_location_EV_of_ChangedAt;ST_ID_location,PR_content_ST_location_EV_of_ChangedAt",
    "foreign_key_constraints" = "(PR_ID_content) REFERENCES anchors.PR_Program(PR_ID);(ST_ID_location) REFERENCES anchors.ST_Stage(ST_ID);(EV_ID_of) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- ATTRIBUTE REWINDERS ------------------------------------------------------------------------------------------------
--
-- A rewinder, r<attribute>, shows a historized attribute as it was at @changingTimepoint: every row that had come into
-- effect by then, without picking a version (the point-in-time perspective picks the latest of them). It is a view that
-- reads the time from the session that queries it, since StarRocks has no function that returns a table:
--
--   SET @changingTimepoint = '2024-06-01 00:00:00';
--   SELECT * FROM rAC_NAM_Actor_Name;
--
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Event_Status` AS
SELECT
    `Metadata_EV_STA`,
    `EV_STA_EV_ID`,
    `EV_STA_Event_Status`,
    `EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Event_Status`
WHERE
    `EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Event_Level` AS
SELECT
    `Metadata_EV_LVL`,
    `EV_LVL_EV_ID`,
    `EV_LVL_PLV_ID`,
    `EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Event_Level`
WHERE
    `EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Stage_Name` AS
SELECT
    `Metadata_ST_NAM`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Stage_Name`,
    `ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Stage_Name`
WHERE
    `ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Stage_Average` AS
SELECT
    `Metadata_ST_AVG`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Stage_Average`
WHERE
    `ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Actor_Name` AS
SELECT
    `Metadata_AC_NAM`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Actor_Name`,
    `AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Actor_Name`
WHERE
    `AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Actor_ProfessionalLevel` AS
SELECT
    `Metadata_AC_PLV`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel`
WHERE
    `AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Program_Length` AS
SELECT
    `Metadata_PR_LEN`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Program_Length`,
    `PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Program_Length`
WHERE
    `PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
;
-- ANCHOR TEMPORAL PERSPECTIVES ----------------------------------------------------------------------------------------
--
-- Uni-temporal anchor perspectives: latest (l), point-in-time (p), now (n) and difference (d), all views. StarRocks has
-- no function that returns a table, so a perspective that takes a time reads it from a user variable, which a view reads
-- from the session that queries it, when it is queried:
--
--   SET @changingTimepoint = '2024-06-01 00:00:00';      the time of the point-in-time perspective
--   SELECT * FROM pAC_Actor;
--
--   SET @intervalStart = '2024-01-01', @intervalEnd = '2024-12-31';
--   SET @selection = 'NAM PLV';                           the mnemonics of the attributes whose changes to show (NULL: all)
--   SELECT * FROM dAC_Actor;
--
-- A variable that is not set is NULL, and then a point-in-time perspective has no value of a historized attribute and a
-- difference perspective no row, as with a NULL time on other databases. The latest shows the value with the latest
-- changing time of every historized attribute, which may be in the future; the now and point-in-time perspectives show
-- the latest that is not after now, or after @changingTimepoint. The difference perspective shows, for each change in
-- the interval of a selected attribute, the anchor with the values in effect then.
--
-- The latest version of a historized attribute is found with one GROUP BY of its identity: max() of the changing time,
-- and max_by(column, changing time) of every other column, which is the column of the row with that time. A knot of the
-- attribute is joined inside the GROUP BY, and its columns are taken in the same way. StarRocks leaves out a join that a
-- query does not use (table pruning) when it knows that the joined side has at most one row for each identity, which a
-- GROUP BY and a primary key tell it, and a window does not. It does not when a column of the joined side is used by a
-- later join, which is why the knot of a historized attribute is not joined after it. Table pruning is off by default:
-- see the beginning of the script.
--
CREATE OR REPLACE VIEW `anchors`.`lST_Stage` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Stage_Name`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Stage_Location`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_UTL_Utilization`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utilization` AS `ST_MIN_UTL_Utilization`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Stage` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_NAM_ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`Metadata_ST_NAM`, h.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(h.`ST_NAM_Stage_Name`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Stage_Name`
    FROM
        `attributes`.`ST_NAM_Stage_Name` h
    GROUP BY
        h.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_LOC_Stage_Location` `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_AVG_ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(h.`Metadata_ST_AVG`, h.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(k.`UTL_Utilization`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utilization`,
        max_by(k.`Metadata_UTL`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(h.`ST_AVG_UTL_ID`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM
        `attributes`.`ST_AVG_Stage_Average` h
    LEFT JOIN
        `knots`.`UTL_Utilization` k
    ON
        k.`UTL_ID` = h.`ST_AVG_UTL_ID`
    GROUP BY
        h.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_MIN_Stage_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utilization` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`pST_Stage` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Stage_Name`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Stage_Location`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_UTL_Utilization`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utilization` AS `ST_MIN_UTL_Utilization`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Stage` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_NAM_ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`Metadata_ST_NAM`, h.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(h.`ST_NAM_Stage_Name`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Stage_Name`
    FROM
        `attributes`.`ST_NAM_Stage_Name` h
    WHERE
        h.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    GROUP BY
        h.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_LOC_Stage_Location` `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_AVG_ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(h.`Metadata_ST_AVG`, h.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(k.`UTL_Utilization`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utilization`,
        max_by(k.`Metadata_UTL`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(h.`ST_AVG_UTL_ID`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM
        `attributes`.`ST_AVG_Stage_Average` h
    LEFT JOIN
        `knots`.`UTL_Utilization` k
    ON
        k.`UTL_ID` = h.`ST_AVG_UTL_ID`
    WHERE
        h.`ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    GROUP BY
        h.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_MIN_Stage_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utilization` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nST_Stage` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Stage_Name`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Stage_Location`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_UTL_Utilization`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utilization` AS `ST_MIN_UTL_Utilization`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Stage` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_NAM_ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`Metadata_ST_NAM`, h.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(h.`ST_NAM_Stage_Name`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Stage_Name`
    FROM
        `attributes`.`ST_NAM_Stage_Name` h
    WHERE
        h.`ST_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_LOC_Stage_Location` `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_AVG_ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(h.`Metadata_ST_AVG`, h.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(k.`UTL_Utilization`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utilization`,
        max_by(k.`Metadata_UTL`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(h.`ST_AVG_UTL_ID`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM
        `attributes`.`ST_AVG_Stage_Average` h
    LEFT JOIN
        `knots`.`UTL_Utilization` k
    ON
        k.`UTL_ID` = h.`ST_AVG_UTL_ID`
    WHERE
        h.`ST_AVG_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_MIN_Stage_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utilization` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
-- the difference perspective: each change in the interval, with the values in effect then, every version joined with the
-- time until which it holds, when the next one does
CREATE OR REPLACE VIEW `anchors`.`dST_Stage` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Stage_Name`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Stage_Location`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `kAVG`.`UTL_Utilization` AS `ST_AVG_UTL_Utilization`,
    `kAVG`.`Metadata_UTL` AS `ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utilization` AS `ST_MIN_UTL_Utilization`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM (
    SELECT DISTINCT
        h.`ST_NAM_ST_ID` AS `ST_ID`,
        CAST(h.`ST_NAM_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'NAM' AS `mnemonic`
    FROM
        `attributes`.`ST_NAM_Stage_Name` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%NAM%')
    AND
        h.`ST_NAM_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`ST_AVG_ST_ID` AS `ST_ID`,
        CAST(h.`ST_AVG_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'AVG' AS `mnemonic`
    FROM
        `attributes`.`ST_AVG_Stage_Average` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%AVG%')
    AND
        h.`ST_AVG_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) timepoints
JOIN
    `anchors`.`ST_Stage` `ST`
ON
    `ST`.`ST_ID` = timepoints.`ST_ID`
LEFT JOIN (
    SELECT
        h.*,
        lead(h.`ST_NAM_ChangedAt`) OVER (
            PARTITION BY h.`ST_NAM_ST_ID`
            ORDER BY h.`ST_NAM_ChangedAt`
        ) AS `until`
    FROM
        `attributes`.`ST_NAM_Stage_Name` h
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
AND
    `NAM`.`ST_NAM_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `NAM`.`until` IS NULL
OR
    `NAM`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `attributes`.`ST_LOC_Stage_Location` `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    SELECT
        h.*,
        lead(h.`ST_AVG_ChangedAt`) OVER (
            PARTITION BY h.`ST_AVG_ST_ID`
            ORDER BY h.`ST_AVG_ChangedAt`
        ) AS `until`
    FROM
        `attributes`.`ST_AVG_Stage_Average` h
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
AND
    `AVG`.`ST_AVG_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `AVG`.`until` IS NULL
OR
    `AVG`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`UTL_Utilization` `kAVG`
ON
    `kAVG`.`UTL_ID` = `AVG`.`ST_AVG_UTL_ID`
LEFT JOIN
    `attributes`.`ST_MIN_Stage_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utilization` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`lAC_Actor` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Actor_Name`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Gender` AS `AC_GEN_GEN_Gender`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_ProfessionalLevel`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Actor` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_NAM_AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`Metadata_AC_NAM`, h.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(h.`AC_NAM_Actor_Name`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Actor_Name`
    FROM
        `attributes`.`AC_NAM_Actor_Name` h
    GROUP BY
        h.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `attributes`.`AC_GEN_Actor_Gender` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Gender` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_PLV_AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(h.`Metadata_AC_PLV`, h.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_ProfessionalLevel`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ProfessionalLevel`,
        max_by(k.`Metadata_PLV`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(h.`AC_PLV_PLV_ID`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM
        `attributes`.`AC_PLV_Actor_ProfessionalLevel` h
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = h.`AC_PLV_PLV_ID`
    GROUP BY
        h.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `anchors`.`pAC_Actor` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Actor_Name`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Gender` AS `AC_GEN_GEN_Gender`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_ProfessionalLevel`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Actor` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_NAM_AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`Metadata_AC_NAM`, h.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(h.`AC_NAM_Actor_Name`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Actor_Name`
    FROM
        `attributes`.`AC_NAM_Actor_Name` h
    WHERE
        h.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    GROUP BY
        h.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `attributes`.`AC_GEN_Actor_Gender` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Gender` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_PLV_AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(h.`Metadata_AC_PLV`, h.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_ProfessionalLevel`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ProfessionalLevel`,
        max_by(k.`Metadata_PLV`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(h.`AC_PLV_PLV_ID`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM
        `attributes`.`AC_PLV_Actor_ProfessionalLevel` h
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = h.`AC_PLV_PLV_ID`
    WHERE
        h.`AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    GROUP BY
        h.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nAC_Actor` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Actor_Name`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Gender` AS `AC_GEN_GEN_Gender`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_ProfessionalLevel`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Actor` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_NAM_AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`Metadata_AC_NAM`, h.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(h.`AC_NAM_Actor_Name`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Actor_Name`
    FROM
        `attributes`.`AC_NAM_Actor_Name` h
    WHERE
        h.`AC_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `attributes`.`AC_GEN_Actor_Gender` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Gender` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_PLV_AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(h.`Metadata_AC_PLV`, h.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_ProfessionalLevel`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ProfessionalLevel`,
        max_by(k.`Metadata_PLV`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(h.`AC_PLV_PLV_ID`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM
        `attributes`.`AC_PLV_Actor_ProfessionalLevel` h
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = h.`AC_PLV_PLV_ID`
    WHERE
        h.`AC_PLV_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
-- the difference perspective: each change in the interval, with the values in effect then, every version joined with the
-- time until which it holds, when the next one does
CREATE OR REPLACE VIEW `anchors`.`dAC_Actor` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Actor_Name`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Gender` AS `AC_GEN_GEN_Gender`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `kPLV`.`PLV_Checksum` AS `AC_PLV_PLV_Checksum`,
    `kPLV`.`PLV_ProfessionalLevel` AS `AC_PLV_PLV_ProfessionalLevel`,
    `kPLV`.`Metadata_PLV` AS `AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM (
    SELECT DISTINCT
        h.`AC_NAM_AC_ID` AS `AC_ID`,
        CAST(h.`AC_NAM_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'NAM' AS `mnemonic`
    FROM
        `attributes`.`AC_NAM_Actor_Name` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%NAM%')
    AND
        h.`AC_NAM_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`AC_PLV_AC_ID` AS `AC_ID`,
        CAST(h.`AC_PLV_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'PLV' AS `mnemonic`
    FROM
        `attributes`.`AC_PLV_Actor_ProfessionalLevel` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%PLV%')
    AND
        h.`AC_PLV_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) timepoints
JOIN
    `anchors`.`AC_Actor` `AC`
ON
    `AC`.`AC_ID` = timepoints.`AC_ID`
LEFT JOIN (
    SELECT
        h.*,
        lead(h.`AC_NAM_ChangedAt`) OVER (
            PARTITION BY h.`AC_NAM_AC_ID`
            ORDER BY h.`AC_NAM_ChangedAt`
        ) AS `until`
    FROM
        `attributes`.`AC_NAM_Actor_Name` h
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
AND
    `NAM`.`AC_NAM_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `NAM`.`until` IS NULL
OR
    `NAM`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `attributes`.`AC_GEN_Actor_Gender` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Gender` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    SELECT
        h.*,
        lead(h.`AC_PLV_ChangedAt`) OVER (
            PARTITION BY h.`AC_PLV_AC_ID`
            ORDER BY h.`AC_PLV_ChangedAt`
        ) AS `until`
    FROM
        `attributes`.`AC_PLV_Actor_ProfessionalLevel` h
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
AND
    `PLV`.`AC_PLV_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `PLV`.`until` IS NULL
OR
    `PLV`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`PLV_ProfessionalLevel` `kPLV`
ON
    `kPLV`.`PLV_ID` = `PLV`.`AC_PLV_PLV_ID`
;
CREATE OR REPLACE VIEW `anchors`.`lPR_Program` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Program_Name`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Program_Length`
FROM
    `anchors`.`PR_Program` `PR`
LEFT JOIN
    `attributes`.`PR_NAM_Program_Name` `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_LEN_PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`Metadata_PR_LEN`, h.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(h.`PR_LEN_Program_Length`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Program_Length`
    FROM
        `attributes`.`PR_LEN_Program_Length` h
    GROUP BY
        h.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
CREATE OR REPLACE VIEW `anchors`.`pPR_Program` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Program_Name`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Program_Length`
FROM
    `anchors`.`PR_Program` `PR`
LEFT JOIN
    `attributes`.`PR_NAM_Program_Name` `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_LEN_PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`Metadata_PR_LEN`, h.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(h.`PR_LEN_Program_Length`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Program_Length`
    FROM
        `attributes`.`PR_LEN_Program_Length` h
    WHERE
        h.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
    GROUP BY
        h.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nPR_Program` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Program_Name`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Program_Length`
FROM
    `anchors`.`PR_Program` `PR`
LEFT JOIN
    `attributes`.`PR_NAM_Program_Name` `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_LEN_PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`Metadata_PR_LEN`, h.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(h.`PR_LEN_Program_Length`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Program_Length`
    FROM
        `attributes`.`PR_LEN_Program_Length` h
    WHERE
        h.`PR_LEN_ChangedAt` <= CAST(utc_timestamp() AS date)
    GROUP BY
        h.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
-- the difference perspective: each change in the interval, with the values in effect then, every version joined with the
-- time until which it holds, when the next one does
CREATE OR REPLACE VIEW `anchors`.`dPR_Program` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Program_Name`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Program_Length`
FROM (
    SELECT DISTINCT
        h.`PR_LEN_PR_ID` AS `PR_ID`,
        CAST(h.`PR_LEN_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'LEN' AS `mnemonic`
    FROM
        `attributes`.`PR_LEN_Program_Length` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%LEN%')
    AND
        h.`PR_LEN_ChangedAt` BETWEEN CAST(@intervalStart AS date) AND CAST(@intervalEnd AS date)
) timepoints
JOIN
    `anchors`.`PR_Program` `PR`
ON
    `PR`.`PR_ID` = timepoints.`PR_ID`
LEFT JOIN
    `attributes`.`PR_NAM_Program_Name` `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    SELECT
        h.*,
        lead(h.`PR_LEN_ChangedAt`) OVER (
            PARTITION BY h.`PR_LEN_PR_ID`
            ORDER BY h.`PR_LEN_ChangedAt`
        ) AS `until`
    FROM
        `attributes`.`PR_LEN_Program_Length` h
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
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
-- Uni-temporal nexus perspectives: latest (l), point-in-time (p), now (n) and difference (d), all views. They are made
-- as the anchor perspectives are: the point-in-time perspective reads @changingTimepoint and the difference perspective
-- @intervalStart, @intervalEnd and @selection, from the session that queries them, and the latest version of a
-- historized attribute is found with one GROUP BY and max_by() and not with a window, so that a query that does not use
-- the attribute does not read it.
--
CREATE OR REPLACE VIEW `nexuses`.`lEV_Event` AS
SELECT
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Event_Revenue`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Event_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utilization` AS `EV_UTL_UTL_Utilization`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_ProfessionalLevel`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Event` `EV`
LEFT JOIN
    `knots`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN
    `attributes`.`EV_DAT_Event_Date` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Event_Audience` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Event_Revenue` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_STA_EV_ID`,
        max(h.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(h.`Metadata_EV_STA`, h.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(h.`EV_STA_Event_Status`, h.`EV_STA_ChangedAt`) AS `EV_STA_Event_Status`
    FROM
        `attributes`.`EV_STA_Event_Status` h
    GROUP BY
        h.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_UTL_Event_Utilization` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utilization` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_LVL_EV_ID`,
        max(h.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(h.`Metadata_EV_LVL`, h.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(k.`PLV_Checksum`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_ProfessionalLevel`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ProfessionalLevel`,
        max_by(k.`Metadata_PLV`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(h.`EV_LVL_PLV_ID`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM
        `attributes`.`EV_LVL_Event_Level` h
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = h.`EV_LVL_PLV_ID`
    GROUP BY
        h.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `nexuses`.`pEV_Event` AS
SELECT
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Event_Revenue`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Event_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utilization` AS `EV_UTL_UTL_Utilization`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_ProfessionalLevel`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Event` `EV`
LEFT JOIN
    `knots`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN
    `attributes`.`EV_DAT_Event_Date` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Event_Audience` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Event_Revenue` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_STA_EV_ID`,
        max(h.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(h.`Metadata_EV_STA`, h.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(h.`EV_STA_Event_Status`, h.`EV_STA_ChangedAt`) AS `EV_STA_Event_Status`
    FROM
        `attributes`.`EV_STA_Event_Status` h
    WHERE
        h.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    GROUP BY
        h.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_UTL_Event_Utilization` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utilization` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_LVL_EV_ID`,
        max(h.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(h.`Metadata_EV_LVL`, h.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(k.`PLV_Checksum`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_ProfessionalLevel`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ProfessionalLevel`,
        max_by(k.`Metadata_PLV`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(h.`EV_LVL_PLV_ID`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM
        `attributes`.`EV_LVL_Event_Level` h
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = h.`EV_LVL_PLV_ID`
    WHERE
        h.`EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
    GROUP BY
        h.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `nexuses`.`nEV_Event` AS
SELECT
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Event_Revenue`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Event_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utilization` AS `EV_UTL_UTL_Utilization`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_ProfessionalLevel`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Event` `EV`
LEFT JOIN
    `knots`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN
    `attributes`.`EV_DAT_Event_Date` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Event_Audience` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Event_Revenue` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_STA_EV_ID`,
        max(h.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(h.`Metadata_EV_STA`, h.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(h.`EV_STA_Event_Status`, h.`EV_STA_ChangedAt`) AS `EV_STA_Event_Status`
    FROM
        `attributes`.`EV_STA_Event_Status` h
    WHERE
        h.`EV_STA_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_UTL_Event_Utilization` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utilization` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_LVL_EV_ID`,
        max(h.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(h.`Metadata_EV_LVL`, h.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(k.`PLV_Checksum`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_ProfessionalLevel`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ProfessionalLevel`,
        max_by(k.`Metadata_PLV`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(h.`EV_LVL_PLV_ID`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM
        `attributes`.`EV_LVL_Event_Level` h
    LEFT JOIN
        `knots`.`PLV_ProfessionalLevel` k
    ON
        k.`PLV_ID` = h.`EV_LVL_PLV_ID`
    WHERE
        h.`EV_LVL_ChangedAt` <= CAST(utc_timestamp() AS date)
    GROUP BY
        h.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
-- the difference perspective: each change in the interval, with the values in effect then, every version joined with the
-- time until which it holds, when the next one does
CREATE OR REPLACE VIEW `nexuses`.`dEV_Event` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `EV`.`EV_ID`,
    `EV`.`Metadata_EV`,
    `EV`.`ST_ID_wasHeldAt`,
    `EV`.`PR_ID_wasPlayed`,
    `kETY_of`.`ETY_Checksum` AS `of_ETY_Checksum`,
    `kETY_of`.`ETY_EventType` AS `of_ETY_EventType`,
    `kETY_of`.`Metadata_ETY` AS `of_Metadata_ETY`,
    `EV`.`ETY_ID_of`,
    `DAT`.`EV_DAT_EV_ID`,
    `DAT`.`Metadata_EV_DAT`,
    `DAT`.`EV_DAT_Event_Date`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Event_Audience`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Event_Revenue`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Event_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utilization` AS `EV_UTL_UTL_Utilization`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
    `kLVL`.`PLV_Checksum` AS `EV_LVL_PLV_Checksum`,
    `kLVL`.`PLV_ProfessionalLevel` AS `EV_LVL_PLV_ProfessionalLevel`,
    `kLVL`.`Metadata_PLV` AS `EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM (
    SELECT DISTINCT
        h.`EV_STA_EV_ID` AS `EV_ID`,
        CAST(h.`EV_STA_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'STA' AS `mnemonic`
    FROM
        `attributes`.`EV_STA_Event_Status` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%STA%')
    AND
        h.`EV_STA_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
    UNION
    SELECT DISTINCT
        h.`EV_LVL_EV_ID` AS `EV_ID`,
        CAST(h.`EV_LVL_ChangedAt` AS datetime) AS `inspectedTimepoint`,
        'LVL' AS `mnemonic`
    FROM
        `attributes`.`EV_LVL_Event_Level` h
    WHERE
        (@selection IS NULL OR @selection LIKE '%LVL%')
    AND
        h.`EV_LVL_ChangedAt` BETWEEN CAST(@intervalStart AS date) AND CAST(@intervalEnd AS date)
) timepoints
JOIN
    `nexuses`.`EV_Event` `EV`
ON
    `EV`.`EV_ID` = timepoints.`EV_ID`
LEFT JOIN
    `knots`.`ETY_EventType` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN
    `attributes`.`EV_DAT_Event_Date` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Event_Audience` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Event_Revenue` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    SELECT
        h.*,
        lead(h.`EV_STA_ChangedAt`) OVER (
            PARTITION BY h.`EV_STA_EV_ID`
            ORDER BY h.`EV_STA_ChangedAt`
        ) AS `until`
    FROM
        `attributes`.`EV_STA_Event_Status` h
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
AND
    `STA`.`EV_STA_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS datetime)
AND (
    `STA`.`until` IS NULL
OR
    `STA`.`until` > CAST(timepoints.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `attributes`.`EV_UTL_Event_Utilization` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utilization` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    SELECT
        h.*,
        lead(h.`EV_LVL_ChangedAt`) OVER (
            PARTITION BY h.`EV_LVL_EV_ID`
            ORDER BY h.`EV_LVL_ChangedAt`
        ) AS `until`
    FROM
        `attributes`.`EV_LVL_Event_Level` h
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
AND
    `LVL`.`EV_LVL_ChangedAt` <= CAST(timepoints.`inspectedTimepoint` AS date)
AND (
    `LVL`.`until` IS NULL
OR
    `LVL`.`until` > CAST(timepoints.`inspectedTimepoint` AS date)
)
LEFT JOIN
    `knots`.`PLV_ProfessionalLevel` `kLVL`
ON
    `kLVL`.`PLV_ID` = `LVL`.`EV_LVL_PLV_ID`
;
-- TIE TEMPORAL PERSPECTIVES ------------------------------------------------------------------------------------------
--
-- Uni-temporal tie perspectives: latest (l), point-in-time (p), now (n) and difference (d), all views. They read the
-- same variables as the anchor perspectives: @changingTimepoint, and @intervalStart and @intervalEnd. The latest shows
-- the version with the latest changing time of every historized tie, which may be in the future; the now and
-- point-in-time perspectives show the latest that is not after now, or after @changingTimepoint. The difference
-- perspective of a historized tie shows its versions with a changing time in the interval. A tie perspective is not
-- joined into another view, so the latest version is picked with a window here.
--
CREATE OR REPLACE VIEW `ties`.`lAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- a tie without identifiers is one to one: the latest version for each of its anchors
        row_number() OVER (
            PARTITION BY r.`AC_ID_partner`
            ORDER BY
                r.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC
        ) AS `latestAC_ID_partner`,
        row_number() OVER (
            PARTITION BY r.`AC_ID_with`
            ORDER BY
                r.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC
        ) AS `latestAC_ID_with`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently` r
) t
LEFT JOIN
    `knots`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- a tie without identifiers is one to one: the latest version for each of its anchors
        row_number() OVER (
            PARTITION BY r.`AC_ID_partner`
            ORDER BY
                r.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC
        ) AS `latestAC_ID_partner`,
        row_number() OVER (
            PARTITION BY r.`AC_ID_with`
            ORDER BY
                r.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC
        ) AS `latestAC_ID_with`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently` r
    WHERE
        r.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
) t
LEFT JOIN
    `knots`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- a tie without identifiers is one to one: the latest version for each of its anchors
        row_number() OVER (
            PARTITION BY r.`AC_ID_partner`
            ORDER BY
                r.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC
        ) AS `latestAC_ID_partner`,
        row_number() OVER (
            PARTITION BY r.`AC_ID_with`
            ORDER BY
                r.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC
        ) AS `latestAC_ID_with`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently` r
    WHERE
        r.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(utc_timestamp() AS datetime)
) t
LEFT JOIN
    `knots`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`dAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` t
LEFT JOIN
    `knots`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`AC_partner_AC_with_ONG_currently_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`lAC_subset_PN_of` AS
SELECT
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`
FROM
    `ties`.`AC_subset_PN_of` t
;
CREATE OR REPLACE VIEW `ties`.`pAC_subset_PN_of` AS
SELECT
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`
FROM
    `ties`.`AC_subset_PN_of` t
;
CREATE OR REPLACE VIEW `ties`.`nAC_subset_PN_of` AS
SELECT
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`
FROM
    `ties`.`AC_subset_PN_of` t
;
CREATE OR REPLACE VIEW `ties`.`lEV_in_AC_wasCast` AS
SELECT
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`
FROM
    `ties`.`EV_in_AC_wasCast` t
;
CREATE OR REPLACE VIEW `ties`.`pEV_in_AC_wasCast` AS
SELECT
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`
FROM
    `ties`.`EV_in_AC_wasCast` t
;
CREATE OR REPLACE VIEW `ties`.`nEV_in_AC_wasCast` AS
SELECT
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`
FROM
    `ties`.`EV_in_AC_wasCast` t
;
CREATE OR REPLACE VIEW `ties`.`lAC_part_PR_in_RAT_got` AS
SELECT
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Checksum` AS `got_RAT_Checksum`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`AC_ID_part`,
                r.`PR_ID_in`
            ORDER BY
                r.`AC_part_PR_in_RAT_got_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`AC_part_PR_in_RAT_got` r
) t
LEFT JOIN
    `knots`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_part_PR_in_RAT_got` AS
SELECT
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Checksum` AS `got_RAT_Checksum`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`AC_ID_part`,
                r.`PR_ID_in`
            ORDER BY
                r.`AC_part_PR_in_RAT_got_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`AC_part_PR_in_RAT_got` r
    WHERE
        r.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(@changingTimepoint AS datetime)
) t
LEFT JOIN
    `knots`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_part_PR_in_RAT_got` AS
SELECT
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Checksum` AS `got_RAT_Checksum`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`AC_ID_part`,
                r.`PR_ID_in`
            ORDER BY
                r.`AC_part_PR_in_RAT_got_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`AC_part_PR_in_RAT_got` r
    WHERE
        r.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(utc_timestamp() AS datetime)
) t
LEFT JOIN
    `knots`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`dAC_part_PR_in_RAT_got` AS
SELECT
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Checksum` AS `got_RAT_Checksum`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`
FROM
    `ties`.`AC_part_PR_in_RAT_got` t
LEFT JOIN
    `knots`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`AC_part_PR_in_RAT_got_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`lST_at_PR_isPlaying` AS
SELECT
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`ST_ID_at`,
                r.`PR_ID_isPlaying`
            ORDER BY
                r.`ST_at_PR_isPlaying_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`ST_at_PR_isPlaying` r
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`pST_at_PR_isPlaying` AS
SELECT
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`ST_ID_at`,
                r.`PR_ID_isPlaying`
            ORDER BY
                r.`ST_at_PR_isPlaying_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`ST_at_PR_isPlaying` r
    WHERE
        r.`ST_at_PR_isPlaying_ChangedAt` <= CAST(@changingTimepoint AS datetime)
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`nST_at_PR_isPlaying` AS
SELECT
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`ST_ID_at`,
                r.`PR_ID_isPlaying`
            ORDER BY
                r.`ST_at_PR_isPlaying_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`ST_at_PR_isPlaying` r
    WHERE
        r.`ST_at_PR_isPlaying_ChangedAt` <= CAST(utc_timestamp() AS datetime)
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`dST_at_PR_isPlaying` AS
SELECT
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`
FROM
    `ties`.`ST_at_PR_isPlaying` t
WHERE
    t.`ST_at_PR_isPlaying_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`lAC_parent_AC_child_PAT_having` AS
SELECT
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`
FROM
    `ties`.`AC_parent_AC_child_PAT_having` t
LEFT JOIN
    `knots`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
;
CREATE OR REPLACE VIEW `ties`.`pAC_parent_AC_child_PAT_having` AS
SELECT
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`
FROM
    `ties`.`AC_parent_AC_child_PAT_having` t
LEFT JOIN
    `knots`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
;
CREATE OR REPLACE VIEW `ties`.`nAC_parent_AC_child_PAT_having` AS
SELECT
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`
FROM
    `ties`.`AC_parent_AC_child_PAT_having` t
LEFT JOIN
    `knots`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
;
CREATE OR REPLACE VIEW `ties`.`lPR_content_ST_location_EV_of` AS
SELECT
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_content_ST_location_EV_of_ChangedAt`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- a tie without identifiers is one to one: the latest version for each of its anchors
        row_number() OVER (
            PARTITION BY r.`PR_ID_content`
            ORDER BY
                r.`PR_content_ST_location_EV_of_ChangedAt` DESC
        ) AS `latestPR_ID_content`,
        row_number() OVER (
            PARTITION BY r.`ST_ID_location`
            ORDER BY
                r.`PR_content_ST_location_EV_of_ChangedAt` DESC
        ) AS `latestST_ID_location`
    FROM
        `ties`.`PR_content_ST_location_EV_of` r
) t
WHERE
    t.`latestPR_ID_content` = 1
AND
    t.`latestST_ID_location` = 1
;
CREATE OR REPLACE VIEW `ties`.`pPR_content_ST_location_EV_of` AS
SELECT
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_content_ST_location_EV_of_ChangedAt`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- a tie without identifiers is one to one: the latest version for each of its anchors
        row_number() OVER (
            PARTITION BY r.`PR_ID_content`
            ORDER BY
                r.`PR_content_ST_location_EV_of_ChangedAt` DESC
        ) AS `latestPR_ID_content`,
        row_number() OVER (
            PARTITION BY r.`ST_ID_location`
            ORDER BY
                r.`PR_content_ST_location_EV_of_ChangedAt` DESC
        ) AS `latestST_ID_location`
    FROM
        `ties`.`PR_content_ST_location_EV_of` r
    WHERE
        r.`PR_content_ST_location_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
) t
WHERE
    t.`latestPR_ID_content` = 1
AND
    t.`latestST_ID_location` = 1
;
CREATE OR REPLACE VIEW `ties`.`nPR_content_ST_location_EV_of` AS
SELECT
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_content_ST_location_EV_of_ChangedAt`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- a tie without identifiers is one to one: the latest version for each of its anchors
        row_number() OVER (
            PARTITION BY r.`PR_ID_content`
            ORDER BY
                r.`PR_content_ST_location_EV_of_ChangedAt` DESC
        ) AS `latestPR_ID_content`,
        row_number() OVER (
            PARTITION BY r.`ST_ID_location`
            ORDER BY
                r.`PR_content_ST_location_EV_of_ChangedAt` DESC
        ) AS `latestST_ID_location`
    FROM
        `ties`.`PR_content_ST_location_EV_of` r
    WHERE
        r.`PR_content_ST_location_EV_of_ChangedAt` <= CAST(utc_timestamp() AS datetime)
) t
WHERE
    t.`latestPR_ID_content` = 1
AND
    t.`latestST_ID_location` = 1
;
CREATE OR REPLACE VIEW `ties`.`dPR_content_ST_location_EV_of` AS
SELECT
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_content_ST_location_EV_of_ChangedAt`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`
FROM
    `ties`.`PR_content_ST_location_EV_of` t
WHERE
    t.`PR_content_ST_location_EV_of_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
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
--
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_ST_Stage_1st` AS
SELECT
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_LOC_Stage_Location` AS `ST_LOC_Stage_Location`,
    `ST`.`ST_LOC_Checksum` AS `ST_LOC_Checksum`
FROM
    `anchors`.`lST_Stage` `ST`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_ST_Stage_1st` AS
SELECT
    'key_ST_Stage_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'ST_LOC_Checksum', CAST(`ST_LOC_Checksum` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `anchors`.`key_ST_Stage_1st`
WHERE
    `ST_LOC_Checksum` IS NOT NULL
GROUP BY
    `ST_LOC_Checksum`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Stage_1st',
    'more than one natural key',
    CAST(json_object(
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_ST_Stage_1st`
GROUP BY
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 2nd key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_ST_Stage_2nd` AS
SELECT
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_NAM_Stage_Name` AS `ST_NAM_Stage_Name`
FROM
    `anchors`.`lST_Stage` `ST`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 2nd key of ST_Stage at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`pkey_ST_Stage_2nd` AS
SELECT
    `ST`.`ST_ID` AS `ST_ID`,
    `ST`.`ST_NAM_Stage_Name` AS `ST_NAM_Stage_Name`
FROM
    `anchors`.`pST_Stage` `ST`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 2nd key of ST_Stage
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_ST_Stage_2nd` AS
SELECT
    'key_ST_Stage_2nd' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'ST_NAM_Stage_Name', CAST(`ST_NAM_Stage_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `anchors`.`key_ST_Stage_2nd`
WHERE
    `ST_NAM_Stage_Name` IS NOT NULL
GROUP BY
    `ST_NAM_Stage_Name`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Stage_2nd',
    'more than one natural key',
    CAST(json_object(
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_ST_Stage_2nd`
GROUP BY
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of AC_Actor
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_AC_Actor_1st` AS
SELECT
    `AC`.`AC_ID` AS `AC_ID`,
    `AC`.`AC_NAM_Actor_Name` AS `AC_NAM_Actor_Name`
FROM
    `anchors`.`lAC_Actor` `AC`
;
-- Point-in-time key --------------------------------------------------------------------------------------------------
-- 1st key of AC_Actor at @changingTimepoint
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`pkey_AC_Actor_1st` AS
SELECT
    `AC`.`AC_ID` AS `AC_ID`,
    `AC`.`AC_NAM_Actor_Name` AS `AC_NAM_Actor_Name`
FROM
    `anchors`.`pAC_Actor` `AC`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of AC_Actor
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_AC_Actor_1st` AS
SELECT
    'key_AC_Actor_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'AC_NAM_Actor_Name', CAST(`AC_NAM_Actor_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `AC_ID`) AS `Occurrences`
FROM
    `anchors`.`key_AC_Actor_1st`
WHERE
    `AC_NAM_Actor_Name` IS NOT NULL
GROUP BY
    `AC_NAM_Actor_Name`
HAVING
    COUNT(DISTINCT `AC_ID`) > 1
UNION ALL
SELECT
    'key_AC_Actor_1st',
    'more than one natural key',
    CAST(json_object(
        'AC_ID', CAST(`AC_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_AC_Actor_1st`
GROUP BY
    `AC_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of PR_Program
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_PR_Program_1st` AS
SELECT
    `PR`.`PR_ID` AS `PR_ID`,
    `PR`.`PR_NAM_Program_Name` AS `PR_NAM_Program_Name`
FROM
    `anchors`.`lPR_Program` `PR`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of PR_Program
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`ic_key_PR_Program_1st` AS
SELECT
    'key_PR_Program_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'PR_NAM_Program_Name', CAST(`PR_NAM_Program_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `PR_ID`) AS `Occurrences`
FROM
    `anchors`.`key_PR_Program_1st`
WHERE
    `PR_NAM_Program_Name` IS NOT NULL
GROUP BY
    `PR_NAM_Program_Name`
HAVING
    COUNT(DISTINCT `PR_ID`) > 1
UNION ALL
SELECT
    'key_PR_Program_1st',
    'more than one natural key',
    CAST(json_object(
        'PR_ID', CAST(`PR_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_PR_Program_1st`
GROUP BY
    `PR_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of EV_Event
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`key_EV_Event_1st` AS
SELECT
    `EV`.`EV_ID` AS `EV_ID`,
    `EV`.`EV_DAT_Event_Date` AS `EV_DAT_Event_Date`,
    `s2`.`ST_LOC_Stage_Location` AS `wasHeldAt_ST_LOC_Stage_Location`,
    `s2`.`ST_LOC_Checksum` AS `wasHeldAt_ST_LOC_Checksum`,
    `s4`.`PR_NAM_Program_Name` AS `wasPlayed_PR_NAM_Program_Name`
FROM
    `nexuses`.`lEV_Event` `EV`
LEFT JOIN
    `anchors`.`lST_Stage` `s2`
ON
    `s2`.`ST_ID` = `EV`.`ST_ID_wasHeldAt`
LEFT JOIN
    `anchors`.`lPR_Program` `s4`
ON
    `s4`.`PR_ID` = `EV`.`PR_ID_wasPlayed`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of EV_Event
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`ic_key_EV_Event_1st` AS
SELECT
    'key_EV_Event_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
        'EV_DAT_Event_Date', CAST(`EV_DAT_Event_Date` AS VARCHAR),
        'wasHeldAt_ST_LOC_Checksum', CAST(`wasHeldAt_ST_LOC_Checksum` AS VARCHAR),
        'wasPlayed_PR_NAM_Program_Name', CAST(`wasPlayed_PR_NAM_Program_Name` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `EV_ID`) AS `Occurrences`
FROM
    `nexuses`.`key_EV_Event_1st`
WHERE
    `EV_DAT_Event_Date` IS NOT NULL
AND
    `wasHeldAt_ST_LOC_Checksum` IS NOT NULL
AND
    `wasPlayed_PR_NAM_Program_Name` IS NOT NULL
GROUP BY
    `EV_DAT_Event_Date`,
    `wasHeldAt_ST_LOC_Checksum`,
    `wasPlayed_PR_NAM_Program_Name`
HAVING
    COUNT(DISTINCT `EV_ID`) > 1
UNION ALL
SELECT
    'key_EV_Event_1st',
    'more than one natural key',
    CAST(json_object(
        'EV_ID', CAST(`EV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `nexuses`.`key_EV_Event_1st`
GROUP BY
    `EV_ID`
HAVING
    COUNT(*) > 1;
-- INTEGRITY CHECKS ---------------------------------------------------------------------------------------------------
--
-- Every table is a Primary Key table, so a key is never stored twice: a row with a key that is there already replaces
-- it. StarRocks does not enforce the unique and foreign keys that the tables declare in their properties, which only tell
-- the optimizer what it may assume. A violation is therefore not an error, but wrong results. A table that declares
-- something that can be broken has a view, ic_<table>, that returns the rows that break it:
--
--   duplicate unique key                          the value of a knot, or the anchor of a tie that is one to one,
--                                                 more than once
--   no row in <table> for <column>                a reference to a row that does not exist
--   restatement                                   in an attribute or a tie that may not store them, a value
--                                                 that is the same as the one before it in changing time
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
-- The checks of a unique key count with a window, not with a GROUP BY. The optimizer takes a declared unique key to be
-- true, so a GROUP BY of it is one row for each group, and COUNT(*) is 1: the check would find nothing, whatever is
-- stored. A window is not changed so, and of each group that is there more than once, the first row is shown.
--
-- PAT_ParentalType integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_PAT_ParentalType` AS
SELECT
    'PAT_ParentalType' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PAT_ParentalType', CAST(d.`PAT_ParentalType` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PAT_ParentalType`,
        COUNT(*) OVER (PARTITION BY `PAT_ParentalType`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PAT_ParentalType` ORDER BY `PAT_ID`) AS `occurrence`
    FROM
        `knots`.`PAT_ParentalType`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- GEN_Gender integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_GEN_Gender` AS
SELECT
    'GEN_Gender' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('GEN_Checksum', CAST(d.`GEN_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `GEN_Checksum`,
        COUNT(*) OVER (PARTITION BY `GEN_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `GEN_Checksum` ORDER BY `GEN_ID`) AS `occurrence`
    FROM
        `knots`.`GEN_Gender`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- PLV_ProfessionalLevel integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_PLV_ProfessionalLevel` AS
SELECT
    'PLV_ProfessionalLevel' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('PLV_Checksum', CAST(d.`PLV_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `PLV_Checksum`,
        COUNT(*) OVER (PARTITION BY `PLV_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PLV_Checksum` ORDER BY `PLV_ID`) AS `occurrence`
    FROM
        `knots`.`PLV_ProfessionalLevel`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- UTL_Utilization integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_UTL_Utilization` AS
SELECT
    'UTL_Utilization' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('UTL_Utilization', CAST(d.`UTL_Utilization` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `UTL_Utilization`,
        COUNT(*) OVER (PARTITION BY `UTL_Utilization`) AS `occurrences`,
        row_number() OVER (PARTITION BY `UTL_Utilization` ORDER BY `UTL_ID`) AS `occurrence`
    FROM
        `knots`.`UTL_Utilization`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- ONG_Ongoing integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_ONG_Ongoing` AS
SELECT
    'ONG_Ongoing' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ONG_Ongoing', CAST(d.`ONG_Ongoing` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ONG_Ongoing`,
        COUNT(*) OVER (PARTITION BY `ONG_Ongoing`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ONG_Ongoing` ORDER BY `ONG_ID`) AS `occurrence`
    FROM
        `knots`.`ONG_Ongoing`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- RAT_Rating integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_RAT_Rating` AS
SELECT
    'RAT_Rating' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('RAT_Checksum', CAST(d.`RAT_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `RAT_Checksum`,
        COUNT(*) OVER (PARTITION BY `RAT_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `RAT_Checksum` ORDER BY `RAT_ID`) AS `occurrence`
    FROM
        `knots`.`RAT_Rating`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- ETY_EventType integrity --------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `knots`.`ic_ETY_EventType` AS
SELECT
    'ETY_EventType' AS `Construct`,
    'duplicate unique key' AS `Violation`,
    CAST(json_object('ETY_Checksum', CAST(d.`ETY_Checksum` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    d.`occurrences` AS `Occurrences`
FROM (
    SELECT
        `ETY_Checksum`,
        COUNT(*) OVER (PARTITION BY `ETY_Checksum`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ETY_Checksum` ORDER BY `ETY_ID`) AS `occurrence`
    FROM
        `knots`.`ETY_EventType`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1;
-- EV_Event integrity -------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`ic_EV_Event` AS
SELECT
    'EV_Event' AS `Construct`,
    'no row in ST_Stage for ST_ID_wasHeldAt' AS `Violation`,
    CAST(json_object('ST_ID_wasHeldAt', CAST(c.`ST_ID_wasHeldAt` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Event` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_ID_wasHeldAt`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_wasHeldAt`
UNION ALL
SELECT
    'EV_Event' AS `Construct`,
    'no row in PR_Program for PR_ID_wasPlayed' AS `Violation`,
    CAST(json_object('PR_ID_wasPlayed', CAST(c.`PR_ID_wasPlayed` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Event` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_ID_wasPlayed`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_wasPlayed`
UNION ALL
SELECT
    'EV_Event' AS `Construct`,
    'no row in ETY_EventType for ETY_ID_of' AS `Violation`,
    CAST(json_object('ETY_ID_of', CAST(c.`ETY_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `nexuses`.`EV_Event` c
LEFT JOIN
    `knots`.`ETY_EventType` p
ON
    p.`ETY_ID` = c.`ETY_ID_of`
WHERE
    p.`ETY_ID` IS NULL
GROUP BY
    c.`ETY_ID_of`
;
-- EV_DAT_Event_Date integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Event_Date` AS
SELECT
    'EV_DAT_Event_Date' AS `Construct`,
    'no row in EV_Event for EV_DAT_EV_ID' AS `Violation`,
    CAST(json_object('EV_DAT_EV_ID', CAST(c.`EV_DAT_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Event_Date` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_DAT_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_DAT_EV_ID`
;
-- EV_AUD_Event_Audience integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Event_Audience` AS
SELECT
    'EV_AUD_Event_Audience' AS `Construct`,
    'no row in EV_Event for EV_AUD_EV_ID' AS `Violation`,
    CAST(json_object('EV_AUD_EV_ID', CAST(c.`EV_AUD_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Event_Audience` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_AUD_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_AUD_EV_ID`
;
-- EV_REV_Event_Revenue integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Event_Revenue` AS
SELECT
    'EV_REV_Event_Revenue' AS `Construct`,
    'no row in EV_Event for EV_REV_EV_ID' AS `Violation`,
    CAST(json_object('EV_REV_EV_ID', CAST(c.`EV_REV_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Event_Revenue` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_REV_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_REV_EV_ID`
;
-- EV_STA_Event_Status integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Event_Status` AS
SELECT
    'EV_STA_Event_Status' AS `Construct`,
    'no row in EV_Event for EV_STA_EV_ID' AS `Violation`,
    CAST(json_object('EV_STA_EV_ID', CAST(c.`EV_STA_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_STA_Event_Status` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_STA_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_STA_EV_ID`
UNION ALL
SELECT
    'EV_STA_Event_Status',
    'restatement',
    CAST(json_object(
        'EV_STA_EV_ID', CAST(`EV_STA_EV_ID` AS VARCHAR),
        'EV_STA_ChangedAt', CAST(`EV_STA_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `EV_STA_EV_ID`,
        `EV_STA_ChangedAt`,
        `EV_STA_Event_Status` AS `compared`,
        LAG(`EV_STA_Event_Status`) OVER (
            PARTITION BY
                `EV_STA_EV_ID`
            ORDER BY
                `EV_STA_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`EV_STA_Event_Status`
) v
WHERE
    v.`compared` = v.`previous`
;
-- EV_UTL_Event_Utilization integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Event_Utilization` AS
SELECT
    'EV_UTL_Event_Utilization' AS `Construct`,
    'no row in EV_Event for EV_UTL_EV_ID' AS `Violation`,
    CAST(json_object('EV_UTL_EV_ID', CAST(c.`EV_UTL_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Event_Utilization` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_UTL_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_UTL_EV_ID`
UNION ALL
SELECT
    'EV_UTL_Event_Utilization',
    'no row in UTL_Utilization for EV_UTL_UTL_ID',
    CAST(json_object('EV_UTL_UTL_ID', CAST(c.`EV_UTL_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Event_Utilization` c
LEFT JOIN
    `knots`.`UTL_Utilization` p
ON
    p.`UTL_ID` = c.`EV_UTL_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_UTL_ID`
;
-- EV_LVL_Event_Level integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Event_Level` AS
SELECT
    'EV_LVL_Event_Level' AS `Construct`,
    'no row in EV_Event for EV_LVL_EV_ID' AS `Violation`,
    CAST(json_object('EV_LVL_EV_ID', CAST(c.`EV_LVL_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_LVL_Event_Level` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_LVL_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_LVL_EV_ID`
UNION ALL
SELECT
    'EV_LVL_Event_Level',
    'no row in PLV_ProfessionalLevel for EV_LVL_PLV_ID',
    CAST(json_object('EV_LVL_PLV_ID', CAST(c.`EV_LVL_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Event_Level` c
LEFT JOIN
    `knots`.`PLV_ProfessionalLevel` p
ON
    p.`PLV_ID` = c.`EV_LVL_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`EV_LVL_PLV_ID`
UNION ALL
SELECT
    'EV_LVL_Event_Level',
    'restatement',
    CAST(json_object(
        'EV_LVL_EV_ID', CAST(`EV_LVL_EV_ID` AS VARCHAR),
        'EV_LVL_ChangedAt', CAST(`EV_LVL_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `EV_LVL_EV_ID`,
        `EV_LVL_ChangedAt`,
        `EV_LVL_PLV_ID` AS `compared`,
        LAG(`EV_LVL_PLV_ID`) OVER (
            PARTITION BY
                `EV_LVL_EV_ID`
            ORDER BY
                `EV_LVL_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`EV_LVL_Event_Level`
) v
WHERE
    v.`compared` = v.`previous`
;
-- ST_NAM_Stage_Name integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Stage_Name` AS
SELECT
    'ST_NAM_Stage_Name' AS `Construct`,
    'no row in ST_Stage for ST_NAM_ST_ID' AS `Violation`,
    CAST(json_object('ST_NAM_ST_ID', CAST(c.`ST_NAM_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_NAM_Stage_Name` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_NAM_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_NAM_ST_ID`
;
-- ST_LOC_Stage_Location integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Stage_Location` AS
SELECT
    'ST_LOC_Stage_Location' AS `Construct`,
    'no row in ST_Stage for ST_LOC_ST_ID' AS `Violation`,
    CAST(json_object('ST_LOC_ST_ID', CAST(c.`ST_LOC_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Stage_Location` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_LOC_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_LOC_ST_ID`
;
-- ST_AVG_Stage_Average integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Stage_Average` AS
SELECT
    'ST_AVG_Stage_Average' AS `Construct`,
    'no row in ST_Stage for ST_AVG_ST_ID' AS `Violation`,
    CAST(json_object('ST_AVG_ST_ID', CAST(c.`ST_AVG_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_AVG_Stage_Average` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_AVG_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_AVG_ST_ID`
UNION ALL
SELECT
    'ST_AVG_Stage_Average',
    'no row in UTL_Utilization for ST_AVG_UTL_ID',
    CAST(json_object('ST_AVG_UTL_ID', CAST(c.`ST_AVG_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Stage_Average` c
LEFT JOIN
    `knots`.`UTL_Utilization` p
ON
    p.`UTL_ID` = c.`ST_AVG_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_AVG_UTL_ID`
UNION ALL
SELECT
    'ST_AVG_Stage_Average',
    'restatement',
    CAST(json_object(
        'ST_AVG_ST_ID', CAST(`ST_AVG_ST_ID` AS VARCHAR),
        'ST_AVG_ChangedAt', CAST(`ST_AVG_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `ST_AVG_ST_ID`,
        `ST_AVG_ChangedAt`,
        `ST_AVG_UTL_ID` AS `compared`,
        LAG(`ST_AVG_UTL_ID`) OVER (
            PARTITION BY
                `ST_AVG_ST_ID`
            ORDER BY
                `ST_AVG_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`ST_AVG_Stage_Average`
) v
WHERE
    v.`compared` = v.`previous`
;
-- ST_MIN_Stage_Minimum integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Stage_Minimum` AS
SELECT
    'ST_MIN_Stage_Minimum' AS `Construct`,
    'no row in ST_Stage for ST_MIN_ST_ID' AS `Violation`,
    CAST(json_object('ST_MIN_ST_ID', CAST(c.`ST_MIN_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Stage_Minimum` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_MIN_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_MIN_ST_ID`
UNION ALL
SELECT
    'ST_MIN_Stage_Minimum',
    'no row in UTL_Utilization for ST_MIN_UTL_ID',
    CAST(json_object('ST_MIN_UTL_ID', CAST(c.`ST_MIN_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Stage_Minimum` c
LEFT JOIN
    `knots`.`UTL_Utilization` p
ON
    p.`UTL_ID` = c.`ST_MIN_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_MIN_UTL_ID`
;
-- AC_NAM_Actor_Name integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Actor_Name` AS
SELECT
    'AC_NAM_Actor_Name' AS `Construct`,
    'no row in AC_Actor for AC_NAM_AC_ID' AS `Violation`,
    CAST(json_object('AC_NAM_AC_ID', CAST(c.`AC_NAM_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_NAM_Actor_Name` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_NAM_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_NAM_AC_ID`
UNION ALL
SELECT
    'AC_NAM_Actor_Name',
    'restatement',
    CAST(json_object(
        'AC_NAM_AC_ID', CAST(`AC_NAM_AC_ID` AS VARCHAR),
        'AC_NAM_ChangedAt', CAST(`AC_NAM_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `AC_NAM_AC_ID`,
        `AC_NAM_ChangedAt`,
        `AC_NAM_Actor_Name` AS `compared`,
        LAG(`AC_NAM_Actor_Name`) OVER (
            PARTITION BY
                `AC_NAM_AC_ID`
            ORDER BY
                `AC_NAM_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`AC_NAM_Actor_Name`
) v
WHERE
    v.`compared` = v.`previous`
;
-- AC_GEN_Actor_Gender integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Actor_Gender` AS
SELECT
    'AC_GEN_Actor_Gender' AS `Construct`,
    'no row in AC_Actor for AC_GEN_AC_ID' AS `Violation`,
    CAST(json_object('AC_GEN_AC_ID', CAST(c.`AC_GEN_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Actor_Gender` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_GEN_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_GEN_AC_ID`
UNION ALL
SELECT
    'AC_GEN_Actor_Gender',
    'no row in GEN_Gender for AC_GEN_GEN_ID',
    CAST(json_object('AC_GEN_GEN_ID', CAST(c.`AC_GEN_GEN_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Actor_Gender` c
LEFT JOIN
    `knots`.`GEN_Gender` p
ON
    p.`GEN_ID` = c.`AC_GEN_GEN_ID`
WHERE
    p.`GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_GEN_ID`
;
-- AC_PLV_Actor_ProfessionalLevel integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel` AS
SELECT
    'AC_PLV_Actor_ProfessionalLevel' AS `Construct`,
    'no row in AC_Actor for AC_PLV_AC_ID' AS `Violation`,
    CAST(json_object('AC_PLV_AC_ID', CAST(c.`AC_PLV_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_PLV_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_PLV_AC_ID`
UNION ALL
SELECT
    'AC_PLV_Actor_ProfessionalLevel',
    'no row in PLV_ProfessionalLevel for AC_PLV_PLV_ID',
    CAST(json_object('AC_PLV_PLV_ID', CAST(c.`AC_PLV_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Actor_ProfessionalLevel` c
LEFT JOIN
    `knots`.`PLV_ProfessionalLevel` p
ON
    p.`PLV_ID` = c.`AC_PLV_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_PLV_ID`
;
-- PR_NAM_Program_Name integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Program_Name` AS
SELECT
    'PR_NAM_Program_Name' AS `Construct`,
    'no row in PR_Program for PR_NAM_PR_ID' AS `Violation`,
    CAST(json_object('PR_NAM_PR_ID', CAST(c.`PR_NAM_PR_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Program_Name` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_NAM_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_NAM_PR_ID`
;
-- PR_LEN_Program_Length integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Program_Length` AS
SELECT
    'PR_LEN_Program_Length' AS `Construct`,
    'no row in PR_Program for PR_LEN_PR_ID' AS `Violation`,
    CAST(json_object('PR_LEN_PR_ID', CAST(c.`PR_LEN_PR_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_LEN_Program_Length` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_LEN_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_LEN_PR_ID`
;
-- AC_partner_AC_with_ONG_currently integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_partner_AC_with_ONG_currently` AS
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in AC_Actor for AC_ID_partner' AS `Violation`,
    CAST(json_object('AC_ID_partner', CAST(c.`AC_ID_partner` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_partner`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_partner`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in AC_Actor for AC_ID_with' AS `Violation`,
    CAST(json_object('AC_ID_with', CAST(c.`AC_ID_with` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_with`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_with`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in ONG_Ongoing for ONG_ID_currently' AS `Violation`,
    CAST(json_object('ONG_ID_currently', CAST(c.`ONG_ID_currently` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `knots`.`ONG_Ongoing` p
ON
    p.`ONG_ID` = c.`ONG_ID_currently`
WHERE
    p.`ONG_ID` IS NULL
GROUP BY
    c.`ONG_ID_currently`
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently',
    'duplicate unique key (AC_partner)',
    CAST(json_object(
        'AC_ID_partner', CAST(d.`AC_ID_partner` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(d.`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `AC_ID_partner`,
        `AC_partner_AC_with_ONG_currently_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `AC_ID_partner`, `AC_partner_AC_with_ONG_currently_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_ID_partner`, `AC_partner_AC_with_ONG_currently_ChangedAt`ORDER BY `AC_ID_partner`) AS `occurrence`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_partner_AC_with_ONG_currently',
    'duplicate unique key (AC_with)',
    CAST(json_object(
        'AC_ID_with', CAST(d.`AC_ID_with` AS VARCHAR),
        'AC_partner_AC_with_ONG_currently_ChangedAt', CAST(d.`AC_partner_AC_with_ONG_currently_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `AC_ID_with`,
        `AC_partner_AC_with_ONG_currently_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `AC_ID_with`, `AC_partner_AC_with_ONG_currently_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_ID_with`, `AC_partner_AC_with_ONG_currently_ChangedAt`ORDER BY `AC_ID_with`) AS `occurrence`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
;
-- AC_subset_PN_of integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_subset_PN_of` AS
SELECT
    'AC_subset_PN_of' AS `Construct`,
    'no row in AC_Actor for AC_ID_subset' AS `Violation`,
    CAST(json_object('AC_ID_subset', CAST(c.`AC_ID_subset` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_subset`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_subset`
UNION ALL
SELECT
    'AC_subset_PN_of' AS `Construct`,
    'no row in PN_Person for PN_ID_of' AS `Violation`,
    CAST(json_object('PN_ID_of', CAST(c.`PN_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of` c
LEFT JOIN
    `anchors`.`PN_Person` p
ON
    p.`PN_ID` = c.`PN_ID_of`
WHERE
    p.`PN_ID` IS NULL
GROUP BY
    c.`PN_ID_of`
UNION ALL
SELECT
    'AC_subset_PN_of',
    'duplicate unique key (AC_subset)',
    CAST(json_object(
        'AC_ID_subset', CAST(d.`AC_ID_subset` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `AC_ID_subset`,
        COUNT(*) OVER (PARTITION BY `AC_ID_subset`) AS `occurrences`,
        row_number() OVER (PARTITION BY `AC_ID_subset`ORDER BY `AC_ID_subset`) AS `occurrence`
    FROM
        `ties`.`AC_subset_PN_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'AC_subset_PN_of',
    'duplicate unique key (PN_of)',
    CAST(json_object(
        'PN_ID_of', CAST(d.`PN_ID_of` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `PN_ID_of`,
        COUNT(*) OVER (PARTITION BY `PN_ID_of`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PN_ID_of`ORDER BY `PN_ID_of`) AS `occurrence`
    FROM
        `ties`.`AC_subset_PN_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
;
-- EV_in_AC_wasCast integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_wasCast` AS
SELECT
    'EV_in_AC_wasCast' AS `Construct`,
    'no row in EV_Event for EV_ID_in' AS `Violation`,
    CAST(json_object('EV_ID_in', CAST(c.`EV_ID_in` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_wasCast` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_ID_in`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_in`
UNION ALL
SELECT
    'EV_in_AC_wasCast' AS `Construct`,
    'no row in AC_Actor for AC_ID_wasCast' AS `Violation`,
    CAST(json_object('AC_ID_wasCast', CAST(c.`AC_ID_wasCast` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_wasCast` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_wasCast`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_wasCast`
;
-- AC_part_PR_in_RAT_got integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_part_PR_in_RAT_got` AS
SELECT
    'AC_part_PR_in_RAT_got' AS `Construct`,
    'no row in AC_Actor for AC_ID_part' AS `Violation`,
    CAST(json_object('AC_ID_part', CAST(c.`AC_ID_part` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_part_PR_in_RAT_got` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_part`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_part`
UNION ALL
SELECT
    'AC_part_PR_in_RAT_got' AS `Construct`,
    'no row in PR_Program for PR_ID_in' AS `Violation`,
    CAST(json_object('PR_ID_in', CAST(c.`PR_ID_in` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_part_PR_in_RAT_got` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_ID_in`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_in`
UNION ALL
SELECT
    'AC_part_PR_in_RAT_got' AS `Construct`,
    'no row in RAT_Rating for RAT_ID_got' AS `Violation`,
    CAST(json_object('RAT_ID_got', CAST(c.`RAT_ID_got` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_part_PR_in_RAT_got` c
LEFT JOIN
    `knots`.`RAT_Rating` p
ON
    p.`RAT_ID` = c.`RAT_ID_got`
WHERE
    p.`RAT_ID` IS NULL
GROUP BY
    c.`RAT_ID_got`
UNION ALL
SELECT
    'AC_part_PR_in_RAT_got',
    'restatement',
    CAST(json_object(
        'AC_ID_part', CAST(`AC_ID_part` AS VARCHAR),
        'PR_ID_in', CAST(`PR_ID_in` AS VARCHAR),
        'AC_part_PR_in_RAT_got_ChangedAt', CAST(`AC_part_PR_in_RAT_got_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    1
FROM (
    SELECT
        `AC_ID_part`,
        `PR_ID_in`,
        `RAT_ID_got`,
        LAG(`RAT_ID_got`) OVER (
            PARTITION BY
                `AC_ID_part`,
                `PR_ID_in`
            ORDER BY
                `AC_part_PR_in_RAT_got_ChangedAt`
        ) AS `previous_RAT_ID_got`,
        `AC_part_PR_in_RAT_got_ChangedAt`
    FROM
        `ties`.`AC_part_PR_in_RAT_got`
) v
WHERE
    v.`RAT_ID_got` = v.`previous_RAT_ID_got`
;
-- ST_at_PR_isPlaying integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_isPlaying` AS
SELECT
    'ST_at_PR_isPlaying' AS `Construct`,
    'no row in ST_Stage for ST_ID_at' AS `Violation`,
    CAST(json_object('ST_ID_at', CAST(c.`ST_ID_at` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_isPlaying` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_ID_at`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_at`
UNION ALL
SELECT
    'ST_at_PR_isPlaying' AS `Construct`,
    'no row in PR_Program for PR_ID_isPlaying' AS `Violation`,
    CAST(json_object('PR_ID_isPlaying', CAST(c.`PR_ID_isPlaying` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_isPlaying` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_ID_isPlaying`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_isPlaying`
;
-- AC_parent_AC_child_PAT_having integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_parent_AC_child_PAT_having` AS
SELECT
    'AC_parent_AC_child_PAT_having' AS `Construct`,
    'no row in AC_Actor for AC_ID_parent' AS `Violation`,
    CAST(json_object('AC_ID_parent', CAST(c.`AC_ID_parent` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_parent_AC_child_PAT_having` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_parent`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_parent`
UNION ALL
SELECT
    'AC_parent_AC_child_PAT_having' AS `Construct`,
    'no row in AC_Actor for AC_ID_child' AS `Violation`,
    CAST(json_object('AC_ID_child', CAST(c.`AC_ID_child` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_parent_AC_child_PAT_having` c
LEFT JOIN
    `anchors`.`AC_Actor` p
ON
    p.`AC_ID` = c.`AC_ID_child`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_child`
UNION ALL
SELECT
    'AC_parent_AC_child_PAT_having' AS `Construct`,
    'no row in PAT_ParentalType for PAT_ID_having' AS `Violation`,
    CAST(json_object('PAT_ID_having', CAST(c.`PAT_ID_having` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_parent_AC_child_PAT_having` c
LEFT JOIN
    `knots`.`PAT_ParentalType` p
ON
    p.`PAT_ID` = c.`PAT_ID_having`
WHERE
    p.`PAT_ID` IS NULL
GROUP BY
    c.`PAT_ID_having`
;
-- PR_content_ST_location_EV_of integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_content_ST_location_EV_of` AS
SELECT
    'PR_content_ST_location_EV_of' AS `Construct`,
    'no row in PR_Program for PR_ID_content' AS `Violation`,
    CAST(json_object('PR_ID_content', CAST(c.`PR_ID_content` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_content_ST_location_EV_of` c
LEFT JOIN
    `anchors`.`PR_Program` p
ON
    p.`PR_ID` = c.`PR_ID_content`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_content`
UNION ALL
SELECT
    'PR_content_ST_location_EV_of' AS `Construct`,
    'no row in ST_Stage for ST_ID_location' AS `Violation`,
    CAST(json_object('ST_ID_location', CAST(c.`ST_ID_location` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_content_ST_location_EV_of` c
LEFT JOIN
    `anchors`.`ST_Stage` p
ON
    p.`ST_ID` = c.`ST_ID_location`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_ID_location`
UNION ALL
SELECT
    'PR_content_ST_location_EV_of' AS `Construct`,
    'no row in EV_Event for EV_ID_of' AS `Violation`,
    CAST(json_object('EV_ID_of', CAST(c.`EV_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_content_ST_location_EV_of` c
LEFT JOIN
    `nexuses`.`EV_Event` p
ON
    p.`EV_ID` = c.`EV_ID_of`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_of`
UNION ALL
SELECT
    'PR_content_ST_location_EV_of',
    'duplicate unique key (PR_content)',
    CAST(json_object(
        'PR_ID_content', CAST(d.`PR_ID_content` AS VARCHAR),
        'PR_content_ST_location_EV_of_ChangedAt', CAST(d.`PR_content_ST_location_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `PR_ID_content`,
        `PR_content_ST_location_EV_of_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `PR_ID_content`, `PR_content_ST_location_EV_of_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_ID_content`, `PR_content_ST_location_EV_of_ChangedAt`ORDER BY `PR_ID_content`) AS `occurrence`
    FROM
        `ties`.`PR_content_ST_location_EV_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_content_ST_location_EV_of',
    'duplicate unique key (ST_location)',
    CAST(json_object(
        'ST_ID_location', CAST(d.`ST_ID_location` AS VARCHAR),
        'PR_content_ST_location_EV_of_ChangedAt', CAST(d.`PR_content_ST_location_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `ST_ID_location`,
        `PR_content_ST_location_EV_of_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `ST_ID_location`, `PR_content_ST_location_EV_of_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_ID_location`, `PR_content_ST_location_EV_of_ChangedAt`ORDER BY `ST_ID_location`) AS `occurrence`
    FROM
        `ties`.`PR_content_ST_location_EV_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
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
UNION ALL SELECT * FROM `knots`.`ic_PAT_ParentalType`
UNION ALL SELECT * FROM `knots`.`ic_GEN_Gender`
UNION ALL SELECT * FROM `knots`.`ic_PLV_ProfessionalLevel`
UNION ALL SELECT * FROM `knots`.`ic_UTL_Utilization`
UNION ALL SELECT * FROM `knots`.`ic_ONG_Ongoing`
UNION ALL SELECT * FROM `knots`.`ic_RAT_Rating`
UNION ALL SELECT * FROM `knots`.`ic_ETY_EventType`
UNION ALL SELECT * FROM `nexuses`.`ic_EV_Event`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Event_Date`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Event_Audience`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Event_Revenue`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Event_Status`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Event_Utilization`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Event_Level`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Stage_Name`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Stage_Location`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Stage_Average`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Stage_Minimum`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Actor_Name`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Actor_Gender`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Actor_ProfessionalLevel`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Program_Name`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Program_Length`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_wasCast`
UNION ALL SELECT * FROM `ties`.`ic_AC_part_PR_in_RAT_got`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_isPlaying`
UNION ALL SELECT * FROM `ties`.`ic_AC_parent_AC_child_PAT_having`
UNION ALL SELECT * FROM `ties`.`ic_PR_content_ST_location_EV_of`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Stage_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Stage_2nd`
UNION ALL SELECT * FROM `anchors`.`ic_key_AC_Actor_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_PR_Program_1st`
UNION ALL SELECT * FROM `nexuses`.`ic_key_EV_Event_1st`
;
