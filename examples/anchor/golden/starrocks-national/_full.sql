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
-- Note: the reference of AC_ID_partner to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_with to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of ONG_ID_currently to ONG_Pågående is not declared: a name in it has other characters than letters A-Z, digits and underscores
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
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_ID_partner,AC_partner_AC_with_ONG_currently_ChangedAt;AC_ID_with,AC_partner_AC_with_ONG_currently_ChangedAt"
);
-- Static tie table ---------------------------------------------------------------------------------------------------
-- AC_subset_PN_of table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_ID_subset to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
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
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_ID_subset;PN_ID_of",
    "foreign_key_constraints" = "(PN_ID_of) REFERENCES anchors.PN_Person(PN_ID)"
);
-- Static tie table ---------------------------------------------------------------------------------------------------
-- EV_in_AC_rollsattes table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_ID_in to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_rollsattes to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`EV_in_AC_rollsattes` (
    `EV_ID_in` bigint NOT NULL COMMENT 'The event the actor was cast in.',
    `AC_ID_rollsattes` smallint NOT NULL COMMENT 'An actor cast in the event.',
    `Metadata_EV_in_AC_rollsattes` int NOT NULL
)
PRIMARY KEY (
    `EV_ID_in`,
    `AC_ID_rollsattes`
)
COMMENT 'The actors that were cast in an event, meaning those who performed at that performance.'
DISTRIBUTED BY HASH(`EV_ID_in`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse"
);
-- Knotted historized tie table ---------------------------------------------------------------------------------------
-- AC_deltar_PR_in_RAT_fick table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_ID_deltar to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PR_ID_in to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_deltar_PR_in_RAT_fick` (
    `AC_ID_deltar` smallint NOT NULL COMMENT 'The actor having a part in the program.',
    `PR_ID_in` bigint NOT NULL COMMENT 'The program the actor has a part in.',
    `AC_deltar_PR_in_RAT_fick_ChangedAt` datetime NOT NULL,
    `RAT_ID_fick` smallint NOT NULL COMMENT 'The rating the actor got for the part.',
    `Metadata_AC_deltar_PR_in_RAT_fick` int NOT NULL
)
PRIMARY KEY (
    `AC_ID_deltar`,
    `PR_ID_in`,
    `AC_deltar_PR_in_RAT_fick_ChangedAt`
)
COMMENT 'Actors having a part in a program, along with a rating of how well they perform the part. Historized, since the rating may change over time.'
DISTRIBUTED BY HASH(`AC_ID_deltar`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare",
    "foreign_key_constraints" = "(RAT_ID_fick) REFERENCES knots.RAT_Betyg(RAT_ID)"
);
-- Historized tie table -----------------------------------------------------------------------------------------------
-- ST_at_PR_spelas table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_ID_spelas to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`ST_at_PR_spelas` (
    `ST_ID_at` int NOT NULL COMMENT 'The stage where the program is playing.',
    `PR_ID_spelas` bigint NOT NULL COMMENT 'The program playing at the stage.',
    `ST_at_PR_spelas_ChangedAt` datetime NOT NULL,
    `Metadata_ST_at_PR_spelas` int NOT NULL
)
PRIMARY KEY (
    `ST_ID_at`,
    `PR_ID_spelas`,
    `ST_at_PR_spelas_ChangedAt`
)
COMMENT 'Programs that are currently playing at stages, meaning which stage is running which program. Historized over time.'
DISTRIBUTED BY HASH(`ST_ID_at`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "foreign_key_constraints" = "(ST_ID_at) REFERENCES anchors.ST_Scen(ST_ID)"
);
-- Knotted static tie table -------------------------------------------------------------------------------------------
-- AC_förälder_AC_barn_PAT_har table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_ID_förälder to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_barn to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PAT_ID_har to PAT_Föräldratyp is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_förälder_AC_barn_PAT_har` (
    `AC_ID_förälder` smallint NOT NULL COMMENT 'The actor who is the parent.',
    `AC_ID_barn` smallint NOT NULL COMMENT 'The actor who is the child.',
    `PAT_ID_har` smallint NOT NULL COMMENT 'The type of parental relationship.',
    `Metadata_AC_förälder_AC_barn_PAT_har` int NOT NULL
)
PRIMARY KEY (
    `AC_ID_förälder`,
    `AC_ID_barn`,
    `PAT_ID_har`
)
COMMENT 'Parent-child relationships between actors, along with the type of parental relationship.'
DISTRIBUTED BY HASH(`AC_ID_förälder`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare"
);
-- Historized tie table -----------------------------------------------------------------------------------------------
-- PR_innehåll_ST_plats_EV_of table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: that PR_ID_innehåll, PR_innehåll_ST_plats_EV_of_ChangedAt is unique is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: that ST_ID_plats, PR_innehåll_ST_plats_EV_of_ChangedAt is unique is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PR_ID_innehåll to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of EV_ID_of to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`PR_innehåll_ST_plats_EV_of` (
    `PR_ID_innehåll` bigint NOT NULL COMMENT 'The program that made up the content of the event.',
    `ST_ID_plats` int NOT NULL COMMENT 'The stage where the event was located.',
    `EV_ID_of` bigint NOT NULL COMMENT 'The event.',
    `PR_innehåll_ST_plats_EV_of_ChangedAt` datetime NOT NULL,
    `Metadata_PR_innehåll_ST_plats_EV_of` int NOT NULL
)
PRIMARY KEY (
    `PR_ID_innehåll`,
    `ST_ID_plats`,
    `EV_ID_of`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
)
COMMENT 'The program content and stage location of an event, connecting each event to what was played and where. This deliberately repeats the wasHeldAt and wasPlayed roles of the Event nexus, to show that the same fact can be modeled either as nexus roles or as a tie.'
DISTRIBUTED BY HASH(`PR_ID_innehåll`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Föreställning",
    "foreign_key_constraints" = "(ST_ID_plats) REFERENCES anchors.ST_Scen(ST_ID)"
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
CREATE OR REPLACE VIEW `attributes`.`rEV_STA_Händelse_Status` AS
SELECT
    `Metadata_EV_STA`,
    `EV_STA_EV_ID`,
    `EV_STA_Händelse_Status`,
    `EV_STA_ChangedAt`
FROM
    `attributes`.`EV_STA_Händelse_Status`
WHERE
    `EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rEV_LVL_Händelse_Level` AS
SELECT
    `Metadata_EV_LVL`,
    `EV_LVL_EV_ID`,
    `EV_LVL_PLV_ID`,
    `EV_LVL_ChangedAt`
FROM
    `attributes`.`EV_LVL_Händelse_Level`
WHERE
    `EV_LVL_ChangedAt` <= CAST(@changingTimepoint AS date)
;
CREATE OR REPLACE VIEW `attributes`.`rST_NAM_Scen_Namn` AS
SELECT
    `Metadata_ST_NAM`,
    `ST_NAM_ST_ID`,
    `ST_NAM_Scen_Namn`,
    `ST_NAM_ChangedAt`
FROM
    `attributes`.`ST_NAM_Scen_Namn`
WHERE
    `ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rST_AVG_Scen_Medel` AS
SELECT
    `Metadata_ST_AVG`,
    `ST_AVG_ST_ID`,
    `ST_AVG_UTL_ID`,
    `ST_AVG_ChangedAt`
FROM
    `attributes`.`ST_AVG_Scen_Medel`
WHERE
    `ST_AVG_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_NAM_Skådespelare_Namn` AS
SELECT
    `Metadata_AC_NAM`,
    `AC_NAM_AC_ID`,
    `AC_NAM_Skådespelare_Namn`,
    `AC_NAM_ChangedAt`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn`
WHERE
    `AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rAC_PLV_Skådespelare_Yrkesnivå` AS
SELECT
    `Metadata_AC_PLV`,
    `AC_PLV_AC_ID`,
    `AC_PLV_PLV_ID`,
    `AC_PLV_ChangedAt`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå`
WHERE
    `AC_PLV_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `attributes`.`rPR_LEN_Föreställning_Längd` AS
SELECT
    `Metadata_PR_LEN`,
    `PR_LEN_PR_ID`,
    `PR_LEN_Föreställning_Längd`,
    `PR_LEN_ChangedAt`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd`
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
CREATE OR REPLACE VIEW `anchors`.`lST_Scen` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utnyttjande` AS `ST_MIN_UTL_Utnyttjande`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_NAM_ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`Metadata_ST_NAM`, h.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(h.`ST_NAM_Scen_Namn`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Scen_Namn`
    FROM
        `attributes`.`ST_NAM_Scen_Namn` h
    GROUP BY
        h.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_LOC_Scen_Plats` `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_AVG_ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(h.`Metadata_ST_AVG`, h.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(k.`UTL_Utnyttjande`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(h.`ST_AVG_UTL_ID`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM
        `attributes`.`ST_AVG_Scen_Medel` h
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
    ON
        k.`UTL_ID` = h.`ST_AVG_UTL_ID`
    GROUP BY
        h.`ST_AVG_ST_ID`
) `AVG`
ON
    `AVG`.`ST_AVG_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_MIN_Scen_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`pST_Scen` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utnyttjande` AS `ST_MIN_UTL_Utnyttjande`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_NAM_ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`Metadata_ST_NAM`, h.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(h.`ST_NAM_Scen_Namn`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Scen_Namn`
    FROM
        `attributes`.`ST_NAM_Scen_Namn` h
    WHERE
        h.`ST_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    GROUP BY
        h.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_LOC_Scen_Plats` `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_AVG_ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(h.`Metadata_ST_AVG`, h.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(k.`UTL_Utnyttjande`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(h.`ST_AVG_UTL_ID`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM
        `attributes`.`ST_AVG_Scen_Medel` h
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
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
    `attributes`.`ST_MIN_Scen_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nST_Scen` AS
SELECT
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `AVG`.`ST_AVG_UTL_Utnyttjande`,
    `AVG`.`ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utnyttjande` AS `ST_MIN_UTL_Utnyttjande`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM
    `anchors`.`ST_Scen` `ST`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_NAM_ST_ID`,
        max(h.`ST_NAM_ChangedAt`) AS `ST_NAM_ChangedAt`,
        max_by(h.`Metadata_ST_NAM`, h.`ST_NAM_ChangedAt`) AS `Metadata_ST_NAM`,
        max_by(h.`ST_NAM_Scen_Namn`, h.`ST_NAM_ChangedAt`) AS `ST_NAM_Scen_Namn`
    FROM
        `attributes`.`ST_NAM_Scen_Namn` h
    WHERE
        h.`ST_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`ST_NAM_ST_ID`
) `NAM`
ON
    `NAM`.`ST_NAM_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `attributes`.`ST_LOC_Scen_Plats` `LOC`
ON
    `LOC`.`ST_LOC_ST_ID` = `ST`.`ST_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`ST_AVG_ST_ID`,
        max(h.`ST_AVG_ChangedAt`) AS `ST_AVG_ChangedAt`,
        max_by(h.`Metadata_ST_AVG`, h.`ST_AVG_ChangedAt`) AS `Metadata_ST_AVG`,
        max_by(k.`UTL_Utnyttjande`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_Utnyttjande`,
        max_by(k.`Metadata_UTL`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_Metadata_UTL`,
        max_by(h.`ST_AVG_UTL_ID`, h.`ST_AVG_ChangedAt`) AS `ST_AVG_UTL_ID`
    FROM
        `attributes`.`ST_AVG_Scen_Medel` h
    LEFT JOIN
        `knots`.`UTL_Utnyttjande` k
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
    `attributes`.`ST_MIN_Scen_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
-- the difference perspective: each change in the interval, with the values in effect then, every version joined with the
-- time until which it holds, when the next one does
CREATE OR REPLACE VIEW `anchors`.`dST_Scen` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `ST`.`ST_ID`,
    `ST`.`Metadata_ST`,
    `NAM`.`ST_NAM_ST_ID`,
    `NAM`.`Metadata_ST_NAM`,
    `NAM`.`ST_NAM_ChangedAt`,
    `NAM`.`ST_NAM_Scen_Namn`,
    `LOC`.`ST_LOC_ST_ID`,
    `LOC`.`Metadata_ST_LOC`,
    `LOC`.`ST_LOC_Checksum`,
    `LOC`.`ST_LOC_Scen_Plats`,
    `AVG`.`ST_AVG_ST_ID`,
    `AVG`.`Metadata_ST_AVG`,
    `AVG`.`ST_AVG_ChangedAt`,
    `kAVG`.`UTL_Utnyttjande` AS `ST_AVG_UTL_Utnyttjande`,
    `kAVG`.`Metadata_UTL` AS `ST_AVG_Metadata_UTL`,
    `AVG`.`ST_AVG_UTL_ID`,
    `MIN`.`ST_MIN_ST_ID`,
    `MIN`.`Metadata_ST_MIN`,
    `kMIN`.`UTL_Utnyttjande` AS `ST_MIN_UTL_Utnyttjande`,
    `kMIN`.`Metadata_UTL` AS `ST_MIN_Metadata_UTL`,
    `MIN`.`ST_MIN_UTL_ID`
FROM (
    SELECT DISTINCT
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
JOIN
    `anchors`.`ST_Scen` `ST`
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
        `attributes`.`ST_NAM_Scen_Namn` h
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
    `attributes`.`ST_LOC_Scen_Plats` `LOC`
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
        `attributes`.`ST_AVG_Scen_Medel` h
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
    `knots`.`UTL_Utnyttjande` `kAVG`
ON
    `kAVG`.`UTL_ID` = `AVG`.`ST_AVG_UTL_ID`
LEFT JOIN
    `attributes`.`ST_MIN_Scen_Minimum` `MIN`
ON
    `MIN`.`ST_MIN_ST_ID` = `ST`.`ST_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kMIN`
ON
    `kMIN`.`UTL_ID` = `MIN`.`ST_MIN_UTL_ID`
;
CREATE OR REPLACE VIEW `anchors`.`lAC_Skådespelare` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Kön` AS `AC_GEN_GEN_Kön`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_NAM_AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`Metadata_AC_NAM`, h.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(h.`AC_NAM_Skådespelare_Namn`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Skådespelare_Namn`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn` h
    GROUP BY
        h.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `attributes`.`AC_GEN_Skådespelare_Kön` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Kön` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_PLV_AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(h.`Metadata_AC_PLV`, h.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(h.`AC_PLV_PLV_ID`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = h.`AC_PLV_PLV_ID`
    GROUP BY
        h.`AC_PLV_AC_ID`
) `PLV`
ON
    `PLV`.`AC_PLV_AC_ID` = `AC`.`AC_ID`
;
CREATE OR REPLACE VIEW `anchors`.`pAC_Skådespelare` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Kön` AS `AC_GEN_GEN_Kön`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_NAM_AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`Metadata_AC_NAM`, h.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(h.`AC_NAM_Skådespelare_Namn`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Skådespelare_Namn`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn` h
    WHERE
        h.`AC_NAM_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    GROUP BY
        h.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `attributes`.`AC_GEN_Skådespelare_Kön` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Kön` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_PLV_AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(h.`Metadata_AC_PLV`, h.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(h.`AC_PLV_PLV_ID`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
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
CREATE OR REPLACE VIEW `anchors`.`nAC_Skådespelare` AS
SELECT
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Kön` AS `AC_GEN_GEN_Kön`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `PLV`.`AC_PLV_PLV_Checksum`,
    `PLV`.`AC_PLV_PLV_Yrkesnivå`,
    `PLV`.`AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM
    `anchors`.`AC_Skådespelare` `AC`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_NAM_AC_ID`,
        max(h.`AC_NAM_ChangedAt`) AS `AC_NAM_ChangedAt`,
        max_by(h.`Metadata_AC_NAM`, h.`AC_NAM_ChangedAt`) AS `Metadata_AC_NAM`,
        max_by(h.`AC_NAM_Skådespelare_Namn`, h.`AC_NAM_ChangedAt`) AS `AC_NAM_Skådespelare_Namn`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn` h
    WHERE
        h.`AC_NAM_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`AC_NAM_AC_ID`
) `NAM`
ON
    `NAM`.`AC_NAM_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `attributes`.`AC_GEN_Skådespelare_Kön` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Kön` `kGEN`
ON
    `kGEN`.`GEN_ID` = `GEN`.`AC_GEN_GEN_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`AC_PLV_AC_ID`,
        max(h.`AC_PLV_ChangedAt`) AS `AC_PLV_ChangedAt`,
        max_by(h.`Metadata_AC_PLV`, h.`AC_PLV_ChangedAt`) AS `Metadata_AC_PLV`,
        max_by(k.`PLV_Checksum`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_Metadata_PLV`,
        max_by(h.`AC_PLV_PLV_ID`, h.`AC_PLV_ChangedAt`) AS `AC_PLV_PLV_ID`
    FROM
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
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
CREATE OR REPLACE VIEW `anchors`.`dAC_Skådespelare` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `AC`.`AC_ID`,
    `AC`.`Metadata_AC`,
    `NAM`.`AC_NAM_AC_ID`,
    `NAM`.`Metadata_AC_NAM`,
    `NAM`.`AC_NAM_ChangedAt`,
    `NAM`.`AC_NAM_Skådespelare_Namn`,
    `GEN`.`AC_GEN_AC_ID`,
    `GEN`.`Metadata_AC_GEN`,
    `kGEN`.`GEN_Checksum` AS `AC_GEN_GEN_Checksum`,
    `kGEN`.`GEN_Kön` AS `AC_GEN_GEN_Kön`,
    `kGEN`.`Metadata_GEN` AS `AC_GEN_Metadata_GEN`,
    `GEN`.`AC_GEN_GEN_ID`,
    `PLV`.`AC_PLV_AC_ID`,
    `PLV`.`Metadata_AC_PLV`,
    `PLV`.`AC_PLV_ChangedAt`,
    `kPLV`.`PLV_Checksum` AS `AC_PLV_PLV_Checksum`,
    `kPLV`.`PLV_Yrkesnivå` AS `AC_PLV_PLV_Yrkesnivå`,
    `kPLV`.`Metadata_PLV` AS `AC_PLV_Metadata_PLV`,
    `PLV`.`AC_PLV_PLV_ID`
FROM (
    SELECT DISTINCT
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
JOIN
    `anchors`.`AC_Skådespelare` `AC`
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
        `attributes`.`AC_NAM_Skådespelare_Namn` h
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
    `attributes`.`AC_GEN_Skådespelare_Kön` `GEN`
ON
    `GEN`.`AC_GEN_AC_ID` = `AC`.`AC_ID`
LEFT JOIN
    `knots`.`GEN_Kön` `kGEN`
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
        `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` h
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
    `knots`.`PLV_Yrkesnivå` `kPLV`
ON
    `kPLV`.`PLV_ID` = `PLV`.`AC_PLV_PLV_ID`
;
CREATE OR REPLACE VIEW `anchors`.`lPR_Föreställning` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
LEFT JOIN
    `attributes`.`PR_NAM_Föreställning_Namn` `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_LEN_PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`Metadata_PR_LEN`, h.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(h.`PR_LEN_Föreställning_Längd`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Föreställning_Längd`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd` h
    GROUP BY
        h.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
CREATE OR REPLACE VIEW `anchors`.`pPR_Föreställning` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
LEFT JOIN
    `attributes`.`PR_NAM_Föreställning_Namn` `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_LEN_PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`Metadata_PR_LEN`, h.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(h.`PR_LEN_Föreställning_Längd`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Föreställning_Längd`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd` h
    WHERE
        h.`PR_LEN_ChangedAt` <= CAST(@changingTimepoint AS date)
    GROUP BY
        h.`PR_LEN_PR_ID`
) `LEN`
ON
    `LEN`.`PR_LEN_PR_ID` = `PR`.`PR_ID`
;
CREATE OR REPLACE VIEW `anchors`.`nPR_Föreställning` AS
SELECT
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM
    `anchors`.`PR_Föreställning` `PR`
LEFT JOIN
    `attributes`.`PR_NAM_Föreställning_Namn` `NAM`
ON
    `NAM`.`PR_NAM_PR_ID` = `PR`.`PR_ID`
LEFT JOIN (
    -- the latest version for each anchor, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`PR_LEN_PR_ID`,
        max(h.`PR_LEN_ChangedAt`) AS `PR_LEN_ChangedAt`,
        max_by(h.`Metadata_PR_LEN`, h.`PR_LEN_ChangedAt`) AS `Metadata_PR_LEN`,
        max_by(h.`PR_LEN_Föreställning_Längd`, h.`PR_LEN_ChangedAt`) AS `PR_LEN_Föreställning_Längd`
    FROM
        `attributes`.`PR_LEN_Föreställning_Längd` h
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
CREATE OR REPLACE VIEW `anchors`.`dPR_Föreställning` AS
SELECT
    timepoints.`inspectedTimepoint`,
    timepoints.`mnemonic`,
    `PR`.`PR_ID`,
    `PR`.`Metadata_PR`,
    `NAM`.`PR_NAM_PR_ID`,
    `NAM`.`Metadata_PR_NAM`,
    `NAM`.`PR_NAM_Föreställning_Namn`,
    `LEN`.`PR_LEN_PR_ID`,
    `LEN`.`Metadata_PR_LEN`,
    `LEN`.`PR_LEN_ChangedAt`,
    `LEN`.`PR_LEN_Föreställning_Längd`
FROM (
    SELECT DISTINCT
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
JOIN
    `anchors`.`PR_Föreställning` `PR`
ON
    `PR`.`PR_ID` = timepoints.`PR_ID`
LEFT JOIN
    `attributes`.`PR_NAM_Föreställning_Namn` `NAM`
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
        `attributes`.`PR_LEN_Föreställning_Längd` h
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
CREATE OR REPLACE VIEW `nexuses`.`lEV_Händelse` AS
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
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_STA_EV_ID`,
        max(h.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(h.`Metadata_EV_STA`, h.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(h.`EV_STA_Händelse_Status`, h.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM
        `attributes`.`EV_STA_Händelse_Status` h
    GROUP BY
        h.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_LVL_EV_ID`,
        max(h.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(h.`Metadata_EV_LVL`, h.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(k.`PLV_Checksum`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(h.`EV_LVL_PLV_ID`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM
        `attributes`.`EV_LVL_Händelse_Level` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
    ON
        k.`PLV_ID` = h.`EV_LVL_PLV_ID`
    GROUP BY
        h.`EV_LVL_EV_ID`
) `LVL`
ON
    `LVL`.`EV_LVL_EV_ID` = `EV`.`EV_ID`
;
CREATE OR REPLACE VIEW `nexuses`.`pEV_Händelse` AS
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
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_STA_EV_ID`,
        max(h.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(h.`Metadata_EV_STA`, h.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(h.`EV_STA_Händelse_Status`, h.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM
        `attributes`.`EV_STA_Händelse_Status` h
    WHERE
        h.`EV_STA_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    GROUP BY
        h.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_LVL_EV_ID`,
        max(h.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(h.`Metadata_EV_LVL`, h.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(k.`PLV_Checksum`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(h.`EV_LVL_PLV_ID`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM
        `attributes`.`EV_LVL_Händelse_Level` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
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
CREATE OR REPLACE VIEW `nexuses`.`nEV_Händelse` AS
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
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
    `LVL`.`EV_LVL_PLV_Checksum`,
    `LVL`.`EV_LVL_PLV_Yrkesnivå`,
    `LVL`.`EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM
    `nexuses`.`EV_Händelse` `EV`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt` `REV`
ON
    `REV`.`EV_REV_EV_ID` = `EV`.`EV_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_STA_EV_ID`,
        max(h.`EV_STA_ChangedAt`) AS `EV_STA_ChangedAt`,
        max_by(h.`Metadata_EV_STA`, h.`EV_STA_ChangedAt`) AS `Metadata_EV_STA`,
        max_by(h.`EV_STA_Händelse_Status`, h.`EV_STA_ChangedAt`) AS `EV_STA_Händelse_Status`
    FROM
        `attributes`.`EV_STA_Händelse_Status` h
    WHERE
        h.`EV_STA_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    GROUP BY
        h.`EV_STA_EV_ID`
) `STA`
ON
    `STA`.`EV_STA_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_UTL_Händelse_Utnyttjande` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
ON
    `kUTL`.`UTL_ID` = `UTL`.`EV_UTL_UTL_ID`
LEFT JOIN (
    -- the latest version for each nexus, one row for each, so that a query that does not use it does not read it
    SELECT
        h.`EV_LVL_EV_ID`,
        max(h.`EV_LVL_ChangedAt`) AS `EV_LVL_ChangedAt`,
        max_by(h.`Metadata_EV_LVL`, h.`EV_LVL_ChangedAt`) AS `Metadata_EV_LVL`,
        max_by(k.`PLV_Checksum`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Checksum`,
        max_by(k.`PLV_Yrkesnivå`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_Yrkesnivå`,
        max_by(k.`Metadata_PLV`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_Metadata_PLV`,
        max_by(h.`EV_LVL_PLV_ID`, h.`EV_LVL_ChangedAt`) AS `EV_LVL_PLV_ID`
    FROM
        `attributes`.`EV_LVL_Händelse_Level` h
    LEFT JOIN
        `knots`.`PLV_Yrkesnivå` k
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
CREATE OR REPLACE VIEW `nexuses`.`dEV_Händelse` AS
SELECT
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
    `DAT`.`EV_DAT_Händelse_Datum`,
    `AUD`.`EV_AUD_EV_ID`,
    `AUD`.`Metadata_EV_AUD`,
    `AUD`.`EV_AUD_Händelse_Publik`,
    `REV`.`EV_REV_EV_ID`,
    `REV`.`Metadata_EV_REV`,
    `REV`.`EV_REV_Händelse_Intäkt`,
    `STA`.`EV_STA_EV_ID`,
    `STA`.`Metadata_EV_STA`,
    `STA`.`EV_STA_ChangedAt`,
    `STA`.`EV_STA_Händelse_Status`,
    `UTL`.`EV_UTL_EV_ID`,
    `UTL`.`Metadata_EV_UTL`,
    `kUTL`.`UTL_Utnyttjande` AS `EV_UTL_UTL_Utnyttjande`,
    `kUTL`.`Metadata_UTL` AS `EV_UTL_Metadata_UTL`,
    `UTL`.`EV_UTL_UTL_ID`,
    `LVL`.`EV_LVL_EV_ID`,
    `LVL`.`Metadata_EV_LVL`,
    `LVL`.`EV_LVL_ChangedAt`,
    `kLVL`.`PLV_Checksum` AS `EV_LVL_PLV_Checksum`,
    `kLVL`.`PLV_Yrkesnivå` AS `EV_LVL_PLV_Yrkesnivå`,
    `kLVL`.`Metadata_PLV` AS `EV_LVL_Metadata_PLV`,
    `LVL`.`EV_LVL_PLV_ID`
FROM (
    SELECT DISTINCT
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
JOIN
    `nexuses`.`EV_Händelse` `EV`
ON
    `EV`.`EV_ID` = timepoints.`EV_ID`
LEFT JOIN
    `knots`.`ETY_Händelsetyp` `kETY_of`
ON
    `kETY_of`.`ETY_ID` = `EV`.`ETY_ID_of`
LEFT JOIN
    `attributes`.`EV_DAT_Händelse_Datum` `DAT`
ON
    `DAT`.`EV_DAT_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_AUD_Händelse_Publik` `AUD`
ON
    `AUD`.`EV_AUD_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `attributes`.`EV_REV_Händelse_Intäkt` `REV`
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
        `attributes`.`EV_STA_Händelse_Status` h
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
    `attributes`.`EV_UTL_Händelse_Utnyttjande` `UTL`
ON
    `UTL`.`EV_UTL_EV_ID` = `EV`.`EV_ID`
LEFT JOIN
    `knots`.`UTL_Utnyttjande` `kUTL`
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
        `attributes`.`EV_LVL_Händelse_Level` h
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
    `knots`.`PLV_Yrkesnivå` `kLVL`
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
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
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
    `knots`.`ONG_Pågående` `kONG_currently`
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
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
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
    `knots`.`ONG_Pågående` `kONG_currently`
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
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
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
    `knots`.`ONG_Pågående` `kONG_currently`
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
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` t
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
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
CREATE OR REPLACE VIEW `ties`.`lEV_in_AC_rollsattes` AS
SELECT
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`
FROM
    `ties`.`EV_in_AC_rollsattes` t
;
CREATE OR REPLACE VIEW `ties`.`pEV_in_AC_rollsattes` AS
SELECT
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`
FROM
    `ties`.`EV_in_AC_rollsattes` t
;
CREATE OR REPLACE VIEW `ties`.`nEV_in_AC_rollsattes` AS
SELECT
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`
FROM
    `ties`.`EV_in_AC_rollsattes` t
;
CREATE OR REPLACE VIEW `ties`.`lAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`AC_ID_deltar`,
                r.`PR_ID_in`
            ORDER BY
                r.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick` r
) t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`AC_ID_deltar`,
                r.`PR_ID_in`
            ORDER BY
                r.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick` r
    WHERE
        r.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
) t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`AC_ID_deltar`,
                r.`PR_ID_in`
            ORDER BY
                r.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick` r
    WHERE
        r.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(utc_timestamp() AS datetime)
) t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`dAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick` t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`lST_at_PR_spelas` AS
SELECT
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`ST_ID_at`,
                r.`PR_ID_spelas`
            ORDER BY
                r.`ST_at_PR_spelas_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`ST_at_PR_spelas` r
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`pST_at_PR_spelas` AS
SELECT
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`ST_ID_at`,
                r.`PR_ID_spelas`
            ORDER BY
                r.`ST_at_PR_spelas_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`ST_at_PR_spelas` r
    WHERE
        r.`ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`nST_at_PR_spelas` AS
SELECT
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- the latest version for the identifiers
        row_number() OVER (
            PARTITION BY
                r.`ST_ID_at`,
                r.`PR_ID_spelas`
            ORDER BY
                r.`ST_at_PR_spelas_ChangedAt` DESC
        ) AS `latest`
    FROM
        `ties`.`ST_at_PR_spelas` r
    WHERE
        r.`ST_at_PR_spelas_ChangedAt` <= CAST(utc_timestamp() AS datetime)
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`dST_at_PR_spelas` AS
SELECT
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`
FROM
    `ties`.`ST_at_PR_spelas` t
WHERE
    t.`ST_at_PR_spelas_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`lAC_förälder_AC_barn_PAT_har` AS
SELECT
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har` t
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
;
CREATE OR REPLACE VIEW `ties`.`pAC_förälder_AC_barn_PAT_har` AS
SELECT
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har` t
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
;
CREATE OR REPLACE VIEW `ties`.`nAC_förälder_AC_barn_PAT_har` AS
SELECT
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har` t
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
;
CREATE OR REPLACE VIEW `ties`.`lPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- a tie without identifiers is one to one: the latest version for each of its anchors
        row_number() OVER (
            PARTITION BY r.`PR_ID_innehåll`
            ORDER BY
                r.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC
        ) AS `latestPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY r.`ST_ID_plats`
            ORDER BY
                r.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC
        ) AS `latestST_ID_plats`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of` r
) t
WHERE
    t.`latestPR_ID_innehåll` = 1
AND
    t.`latestST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`pPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- a tie without identifiers is one to one: the latest version for each of its anchors
        row_number() OVER (
            PARTITION BY r.`PR_ID_innehåll`
            ORDER BY
                r.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC
        ) AS `latestPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY r.`ST_ID_plats`
            ORDER BY
                r.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC
        ) AS `latestST_ID_plats`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of` r
    WHERE
        r.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
) t
WHERE
    t.`latestPR_ID_innehåll` = 1
AND
    t.`latestST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`nPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`
FROM
(
    -- the latest version, picked by a window and kept by the filter outside it
    SELECT
        r.*,
        -- a tie without identifiers is one to one: the latest version for each of its anchors
        row_number() OVER (
            PARTITION BY r.`PR_ID_innehåll`
            ORDER BY
                r.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC
        ) AS `latestPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY r.`ST_ID_plats`
            ORDER BY
                r.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC
        ) AS `latestST_ID_plats`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of` r
    WHERE
        r.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(utc_timestamp() AS datetime)
) t
WHERE
    t.`latestPR_ID_innehåll` = 1
AND
    t.`latestST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`dPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of` t
WHERE
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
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
-- 1st key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_ST_Scen_1st` AS
SELECT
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
        'ST_LOC_Checksum', CAST(`ST_LOC_Checksum` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `anchors`.`key_ST_Scen_1st`
WHERE
    `ST_LOC_Checksum` IS NOT NULL
GROUP BY
    `ST_LOC_Checksum`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Scen_1st',
    'more than one natural key',
    CAST(json_object(
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_ST_Scen_1st`
GROUP BY
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 2nd key of ST_Scen
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_ST_Scen_2nd` AS
SELECT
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
        'ST_NAM_Scen_Namn', CAST(`ST_NAM_Scen_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `ST_ID`) AS `Occurrences`
FROM
    `anchors`.`key_ST_Scen_2nd`
WHERE
    `ST_NAM_Scen_Namn` IS NOT NULL
GROUP BY
    `ST_NAM_Scen_Namn`
HAVING
    COUNT(DISTINCT `ST_ID`) > 1
UNION ALL
SELECT
    'key_ST_Scen_2nd',
    'more than one natural key',
    CAST(json_object(
        'ST_ID', CAST(`ST_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_ST_Scen_2nd`
GROUP BY
    `ST_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of AC_Skådespelare
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_AC_Skådespelare_1st` AS
SELECT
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
        'AC_NAM_Skådespelare_Namn', CAST(`AC_NAM_Skådespelare_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `AC_ID`) AS `Occurrences`
FROM
    `anchors`.`key_AC_Skådespelare_1st`
WHERE
    `AC_NAM_Skådespelare_Namn` IS NOT NULL
GROUP BY
    `AC_NAM_Skådespelare_Namn`
HAVING
    COUNT(DISTINCT `AC_ID`) > 1
UNION ALL
SELECT
    'key_AC_Skådespelare_1st',
    'more than one natural key',
    CAST(json_object(
        'AC_ID', CAST(`AC_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_AC_Skådespelare_1st`
GROUP BY
    `AC_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of PR_Föreställning
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `anchors`.`key_PR_Föreställning_1st` AS
SELECT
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
        'PR_NAM_Föreställning_Namn', CAST(`PR_NAM_Föreställning_Namn` AS VARCHAR)
    ) AS VARCHAR) AS `ViolationKey`,
    COUNT(DISTINCT `PR_ID`) AS `Occurrences`
FROM
    `anchors`.`key_PR_Föreställning_1st`
WHERE
    `PR_NAM_Föreställning_Namn` IS NOT NULL
GROUP BY
    `PR_NAM_Föreställning_Namn`
HAVING
    COUNT(DISTINCT `PR_ID`) > 1
UNION ALL
SELECT
    'key_PR_Föreställning_1st',
    'more than one natural key',
    CAST(json_object(
        'PR_ID', CAST(`PR_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `anchors`.`key_PR_Föreställning_1st`
GROUP BY
    `PR_ID`
HAVING
    COUNT(*) > 1;
-- Key view -----------------------------------------------------------------------------------------------------------
-- 1st key of EV_Händelse
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`key_EV_Händelse_1st` AS
SELECT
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
LEFT JOIN
    `anchors`.`lPR_Föreställning` `s4`
ON
    `s4`.`PR_ID` = `EV`.`PR_ID_spelades`
;
-- Key integrity ------------------------------------------------------------------------------------------------------
-- 1st key of EV_Händelse
-----------------------------------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `nexuses`.`ic_key_EV_Händelse_1st` AS
SELECT
    'key_EV_Händelse_1st' AS `Construct`,
    'duplicate natural key' AS `Violation`,
    CAST(json_object(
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
        'EV_ID', CAST(`EV_ID` AS VARCHAR)
    ) AS VARCHAR),
    COUNT(*)
FROM
    `nexuses`.`key_EV_Händelse_1st`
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
-- EV_DAT_Händelse_Datum integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_DAT_Händelse_Datum` AS
SELECT
    'EV_DAT_Händelse_Datum' AS `Construct`,
    'no row in EV_Händelse for EV_DAT_EV_ID' AS `Violation`,
    CAST(json_object('EV_DAT_EV_ID', CAST(c.`EV_DAT_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_DAT_Händelse_Datum` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_DAT_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_DAT_EV_ID`
;
-- EV_AUD_Händelse_Publik integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_AUD_Händelse_Publik` AS
SELECT
    'EV_AUD_Händelse_Publik' AS `Construct`,
    'no row in EV_Händelse for EV_AUD_EV_ID' AS `Violation`,
    CAST(json_object('EV_AUD_EV_ID', CAST(c.`EV_AUD_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_AUD_Händelse_Publik` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_AUD_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_AUD_EV_ID`
;
-- EV_REV_Händelse_Intäkt integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_REV_Händelse_Intäkt` AS
SELECT
    'EV_REV_Händelse_Intäkt' AS `Construct`,
    'no row in EV_Händelse for EV_REV_EV_ID' AS `Violation`,
    CAST(json_object('EV_REV_EV_ID', CAST(c.`EV_REV_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_REV_Händelse_Intäkt` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_REV_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_REV_EV_ID`
;
-- EV_STA_Händelse_Status integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_STA_Händelse_Status` AS
SELECT
    'EV_STA_Händelse_Status' AS `Construct`,
    'no row in EV_Händelse for EV_STA_EV_ID' AS `Violation`,
    CAST(json_object('EV_STA_EV_ID', CAST(c.`EV_STA_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_STA_Händelse_Status` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_STA_EV_ID`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_STA_EV_ID`
;
-- EV_UTL_Händelse_Utnyttjande integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_UTL_Händelse_Utnyttjande` AS
SELECT
    'EV_UTL_Händelse_Utnyttjande' AS `Construct`,
    'no row in EV_Händelse for EV_UTL_EV_ID' AS `Violation`,
    CAST(json_object('EV_UTL_EV_ID', CAST(c.`EV_UTL_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande` c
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
    'EV_UTL_Händelse_Utnyttjande',
    'no row in UTL_Utnyttjande for EV_UTL_UTL_ID',
    CAST(json_object('EV_UTL_UTL_ID', CAST(c.`EV_UTL_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_UTL_Händelse_Utnyttjande` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`EV_UTL_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`EV_UTL_UTL_ID`
;
-- EV_LVL_Händelse_Level integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_EV_LVL_Händelse_Level` AS
SELECT
    'EV_LVL_Händelse_Level' AS `Construct`,
    'no row in EV_Händelse for EV_LVL_EV_ID' AS `Violation`,
    CAST(json_object('EV_LVL_EV_ID', CAST(c.`EV_LVL_EV_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`EV_LVL_Händelse_Level` c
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
    'EV_LVL_Händelse_Level',
    'no row in PLV_Yrkesnivå for EV_LVL_PLV_ID',
    CAST(json_object('EV_LVL_PLV_ID', CAST(c.`EV_LVL_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`EV_LVL_Händelse_Level` c
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` p
ON
    p.`PLV_ID` = c.`EV_LVL_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`EV_LVL_PLV_ID`
;
-- ST_NAM_Scen_Namn integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_NAM_Scen_Namn` AS
SELECT
    'ST_NAM_Scen_Namn' AS `Construct`,
    'no row in ST_Scen for ST_NAM_ST_ID' AS `Violation`,
    CAST(json_object('ST_NAM_ST_ID', CAST(c.`ST_NAM_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_NAM_Scen_Namn` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_NAM_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_NAM_ST_ID`
;
-- ST_LOC_Scen_Plats integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_LOC_Scen_Plats` AS
SELECT
    'ST_LOC_Scen_Plats' AS `Construct`,
    'no row in ST_Scen for ST_LOC_ST_ID' AS `Violation`,
    CAST(json_object('ST_LOC_ST_ID', CAST(c.`ST_LOC_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_LOC_Scen_Plats` c
LEFT JOIN
    `anchors`.`ST_Scen` p
ON
    p.`ST_ID` = c.`ST_LOC_ST_ID`
WHERE
    p.`ST_ID` IS NULL
GROUP BY
    c.`ST_LOC_ST_ID`
;
-- ST_AVG_Scen_Medel integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_AVG_Scen_Medel` AS
SELECT
    'ST_AVG_Scen_Medel' AS `Construct`,
    'no row in ST_Scen for ST_AVG_ST_ID' AS `Violation`,
    CAST(json_object('ST_AVG_ST_ID', CAST(c.`ST_AVG_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_AVG_Scen_Medel` c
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
    'ST_AVG_Scen_Medel',
    'no row in UTL_Utnyttjande for ST_AVG_UTL_ID',
    CAST(json_object('ST_AVG_UTL_ID', CAST(c.`ST_AVG_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_AVG_Scen_Medel` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`ST_AVG_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_AVG_UTL_ID`
UNION ALL
SELECT
    'ST_AVG_Scen_Medel',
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
        `attributes`.`ST_AVG_Scen_Medel`
) v
WHERE
    v.`compared` = v.`previous`
;
-- ST_MIN_Scen_Minimum integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_ST_MIN_Scen_Minimum` AS
SELECT
    'ST_MIN_Scen_Minimum' AS `Construct`,
    'no row in ST_Scen for ST_MIN_ST_ID' AS `Violation`,
    CAST(json_object('ST_MIN_ST_ID', CAST(c.`ST_MIN_ST_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`ST_MIN_Scen_Minimum` c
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
    'ST_MIN_Scen_Minimum',
    'no row in UTL_Utnyttjande for ST_MIN_UTL_ID',
    CAST(json_object('ST_MIN_UTL_ID', CAST(c.`ST_MIN_UTL_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`ST_MIN_Scen_Minimum` c
LEFT JOIN
    `knots`.`UTL_Utnyttjande` p
ON
    p.`UTL_ID` = c.`ST_MIN_UTL_ID`
WHERE
    p.`UTL_ID` IS NULL
GROUP BY
    c.`ST_MIN_UTL_ID`
;
-- AC_NAM_Skådespelare_Namn integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_NAM_Skådespelare_Namn` AS
SELECT
    'AC_NAM_Skådespelare_Namn' AS `Construct`,
    'no row in AC_Skådespelare for AC_NAM_AC_ID' AS `Violation`,
    CAST(json_object('AC_NAM_AC_ID', CAST(c.`AC_NAM_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_NAM_Skådespelare_Namn` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_NAM_AC_ID`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_NAM_AC_ID`
UNION ALL
SELECT
    'AC_NAM_Skådespelare_Namn',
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
        `AC_NAM_Skådespelare_Namn` AS `compared`,
        LAG(`AC_NAM_Skådespelare_Namn`) OVER (
            PARTITION BY
                `AC_NAM_AC_ID`
            ORDER BY
                `AC_NAM_ChangedAt`
        ) AS `previous`
    FROM
        `attributes`.`AC_NAM_Skådespelare_Namn`
) v
WHERE
    v.`compared` = v.`previous`
;
-- AC_GEN_Skådespelare_Kön integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_GEN_Skådespelare_Kön` AS
SELECT
    'AC_GEN_Skådespelare_Kön' AS `Construct`,
    'no row in AC_Skådespelare for AC_GEN_AC_ID' AS `Violation`,
    CAST(json_object('AC_GEN_AC_ID', CAST(c.`AC_GEN_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön` c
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
    'AC_GEN_Skådespelare_Kön',
    'no row in GEN_Kön for AC_GEN_GEN_ID',
    CAST(json_object('AC_GEN_GEN_ID', CAST(c.`AC_GEN_GEN_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_GEN_Skådespelare_Kön` c
LEFT JOIN
    `knots`.`GEN_Kön` p
ON
    p.`GEN_ID` = c.`AC_GEN_GEN_ID`
WHERE
    p.`GEN_ID` IS NULL
GROUP BY
    c.`AC_GEN_GEN_ID`
;
-- AC_PLV_Skådespelare_Yrkesnivå integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå` AS
SELECT
    'AC_PLV_Skådespelare_Yrkesnivå' AS `Construct`,
    'no row in AC_Skådespelare for AC_PLV_AC_ID' AS `Violation`,
    CAST(json_object('AC_PLV_AC_ID', CAST(c.`AC_PLV_AC_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` c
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
    'AC_PLV_Skådespelare_Yrkesnivå',
    'no row in PLV_Yrkesnivå for AC_PLV_PLV_ID',
    CAST(json_object('AC_PLV_PLV_ID', CAST(c.`AC_PLV_PLV_ID` AS VARCHAR)) AS VARCHAR),
    COUNT(*)
FROM
    `attributes`.`AC_PLV_Skådespelare_Yrkesnivå` c
LEFT JOIN
    `knots`.`PLV_Yrkesnivå` p
ON
    p.`PLV_ID` = c.`AC_PLV_PLV_ID`
WHERE
    p.`PLV_ID` IS NULL
GROUP BY
    c.`AC_PLV_PLV_ID`
;
-- PR_NAM_Föreställning_Namn integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_NAM_Föreställning_Namn` AS
SELECT
    'PR_NAM_Föreställning_Namn' AS `Construct`,
    'no row in PR_Föreställning for PR_NAM_PR_ID' AS `Violation`,
    CAST(json_object('PR_NAM_PR_ID', CAST(c.`PR_NAM_PR_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_NAM_Föreställning_Namn` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_NAM_PR_ID`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_NAM_PR_ID`
;
-- PR_LEN_Föreställning_Längd integrity ---------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `attributes`.`ic_PR_LEN_Föreställning_Längd` AS
SELECT
    'PR_LEN_Föreställning_Längd' AS `Construct`,
    'no row in PR_Föreställning for PR_LEN_PR_ID' AS `Violation`,
    CAST(json_object('PR_LEN_PR_ID', CAST(c.`PR_LEN_PR_ID` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `attributes`.`PR_LEN_Föreställning_Längd` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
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
    'no row in AC_Skådespelare for AC_ID_partner' AS `Violation`,
    CAST(json_object('AC_ID_partner', CAST(c.`AC_ID_partner` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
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
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_with' AS `Violation`,
    CAST(json_object('AC_ID_with', CAST(c.`AC_ID_with` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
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
    'AC_partner_AC_with_ONG_currently' AS `Construct`,
    'no row in ONG_Pågående for ONG_ID_currently' AS `Violation`,
    CAST(json_object('ONG_ID_currently', CAST(c.`ONG_ID_currently` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently` c
LEFT JOIN
    `knots`.`ONG_Pågående` p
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
    'no row in AC_Skådespelare for AC_ID_subset' AS `Violation`,
    CAST(json_object('AC_ID_subset', CAST(c.`AC_ID_subset` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_subset_PN_of` c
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
-- EV_in_AC_rollsattes integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_EV_in_AC_rollsattes` AS
SELECT
    'EV_in_AC_rollsattes' AS `Construct`,
    'no row in EV_Händelse for EV_ID_in' AS `Violation`,
    CAST(json_object('EV_ID_in', CAST(c.`EV_ID_in` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_rollsattes` c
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
    'EV_in_AC_rollsattes' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_rollsattes' AS `Violation`,
    CAST(json_object('AC_ID_rollsattes', CAST(c.`AC_ID_rollsattes` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`EV_in_AC_rollsattes` c
LEFT JOIN
    `anchors`.`AC_Skådespelare` p
ON
    p.`AC_ID` = c.`AC_ID_rollsattes`
WHERE
    p.`AC_ID` IS NULL
GROUP BY
    c.`AC_ID_rollsattes`
;
-- AC_deltar_PR_in_RAT_fick integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_deltar_PR_in_RAT_fick` AS
SELECT
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_deltar' AS `Violation`,
    CAST(json_object('AC_ID_deltar', CAST(c.`AC_ID_deltar` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick` c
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
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'no row in PR_Föreställning for PR_ID_in' AS `Violation`,
    CAST(json_object('PR_ID_in', CAST(c.`PR_ID_in` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick` c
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
    'AC_deltar_PR_in_RAT_fick' AS `Construct`,
    'no row in RAT_Betyg for RAT_ID_fick' AS `Violation`,
    CAST(json_object('RAT_ID_fick', CAST(c.`RAT_ID_fick` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick` c
LEFT JOIN
    `knots`.`RAT_Betyg` p
ON
    p.`RAT_ID` = c.`RAT_ID_fick`
WHERE
    p.`RAT_ID` IS NULL
GROUP BY
    c.`RAT_ID_fick`
;
-- ST_at_PR_spelas integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_ST_at_PR_spelas` AS
SELECT
    'ST_at_PR_spelas' AS `Construct`,
    'no row in ST_Scen for ST_ID_at' AS `Violation`,
    CAST(json_object('ST_ID_at', CAST(c.`ST_ID_at` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_spelas` c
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
    'ST_at_PR_spelas' AS `Construct`,
    'no row in PR_Föreställning for PR_ID_spelas' AS `Violation`,
    CAST(json_object('PR_ID_spelas', CAST(c.`PR_ID_spelas` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`ST_at_PR_spelas` c
LEFT JOIN
    `anchors`.`PR_Föreställning` p
ON
    p.`PR_ID` = c.`PR_ID_spelas`
WHERE
    p.`PR_ID` IS NULL
GROUP BY
    c.`PR_ID_spelas`
;
-- AC_förälder_AC_barn_PAT_har integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_AC_förälder_AC_barn_PAT_har` AS
SELECT
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_förälder' AS `Violation`,
    CAST(json_object('AC_ID_förälder', CAST(c.`AC_ID_förälder` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har` c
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
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'no row in AC_Skådespelare for AC_ID_barn' AS `Violation`,
    CAST(json_object('AC_ID_barn', CAST(c.`AC_ID_barn` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har` c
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
    'AC_förälder_AC_barn_PAT_har' AS `Construct`,
    'no row in PAT_Föräldratyp for PAT_ID_har' AS `Violation`,
    CAST(json_object('PAT_ID_har', CAST(c.`PAT_ID_har` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har` c
LEFT JOIN
    `knots`.`PAT_Föräldratyp` p
ON
    p.`PAT_ID` = c.`PAT_ID_har`
WHERE
    p.`PAT_ID` IS NULL
GROUP BY
    c.`PAT_ID_har`
;
-- PR_innehåll_ST_plats_EV_of integrity ---------------------------------------------------------------------------------------------
CREATE OR REPLACE VIEW `ties`.`ic_PR_innehåll_ST_plats_EV_of` AS
SELECT
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'no row in PR_Föreställning for PR_ID_innehåll' AS `Violation`,
    CAST(json_object('PR_ID_innehåll', CAST(c.`PR_ID_innehåll` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of` c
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
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'no row in ST_Scen for ST_ID_plats' AS `Violation`,
    CAST(json_object('ST_ID_plats', CAST(c.`ST_ID_plats` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of` c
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
    'PR_innehåll_ST_plats_EV_of' AS `Construct`,
    'no row in EV_Händelse for EV_ID_of' AS `Violation`,
    CAST(json_object('EV_ID_of', CAST(c.`EV_ID_of` AS VARCHAR)) AS VARCHAR) AS `ViolationKey`,
    COUNT(*) AS `Occurrences`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of` c
LEFT JOIN
    `nexuses`.`EV_Händelse` p
ON
    p.`EV_ID` = c.`EV_ID_of`
WHERE
    p.`EV_ID` IS NULL
GROUP BY
    c.`EV_ID_of`
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of',
    'duplicate unique key (PR_innehåll)',
    CAST(json_object(
        'PR_ID_innehåll', CAST(d.`PR_ID_innehåll` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(d.`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `PR_ID_innehåll`,
        `PR_innehåll_ST_plats_EV_of_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `PR_ID_innehåll`, `PR_innehåll_ST_plats_EV_of_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `PR_ID_innehåll`, `PR_innehåll_ST_plats_EV_of_ChangedAt`ORDER BY `PR_ID_innehåll`) AS `occurrence`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of`
) d
WHERE
    d.`occurrences` > 1
AND
    d.`occurrence` = 1
UNION ALL
SELECT
    'PR_innehåll_ST_plats_EV_of',
    'duplicate unique key (ST_plats)',
    CAST(json_object(
        'ST_ID_plats', CAST(d.`ST_ID_plats` AS VARCHAR),
        'PR_innehåll_ST_plats_EV_of_ChangedAt', CAST(d.`PR_innehåll_ST_plats_EV_of_ChangedAt` AS VARCHAR)
    ) AS VARCHAR),
    d.`occurrences`
FROM (
    SELECT
        `ST_ID_plats`,
        `PR_innehåll_ST_plats_EV_of_ChangedAt`,
        COUNT(*) OVER (PARTITION BY `ST_ID_plats`, `PR_innehåll_ST_plats_EV_of_ChangedAt`) AS `occurrences`,
        row_number() OVER (PARTITION BY `ST_ID_plats`, `PR_innehåll_ST_plats_EV_of_ChangedAt`ORDER BY `ST_ID_plats`) AS `occurrence`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of`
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
UNION ALL SELECT * FROM `knots`.`ic_PAT_Föräldratyp`
UNION ALL SELECT * FROM `knots`.`ic_GEN_Kön`
UNION ALL SELECT * FROM `knots`.`ic_PLV_Yrkesnivå`
UNION ALL SELECT * FROM `knots`.`ic_UTL_Utnyttjande`
UNION ALL SELECT * FROM `knots`.`ic_ONG_Pågående`
UNION ALL SELECT * FROM `knots`.`ic_RAT_Betyg`
UNION ALL SELECT * FROM `knots`.`ic_ETY_Händelsetyp`
UNION ALL SELECT * FROM `nexuses`.`ic_EV_Händelse`
UNION ALL SELECT * FROM `attributes`.`ic_EV_DAT_Händelse_Datum`
UNION ALL SELECT * FROM `attributes`.`ic_EV_AUD_Händelse_Publik`
UNION ALL SELECT * FROM `attributes`.`ic_EV_REV_Händelse_Intäkt`
UNION ALL SELECT * FROM `attributes`.`ic_EV_STA_Händelse_Status`
UNION ALL SELECT * FROM `attributes`.`ic_EV_UTL_Händelse_Utnyttjande`
UNION ALL SELECT * FROM `attributes`.`ic_EV_LVL_Händelse_Level`
UNION ALL SELECT * FROM `attributes`.`ic_ST_NAM_Scen_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_ST_LOC_Scen_Plats`
UNION ALL SELECT * FROM `attributes`.`ic_ST_AVG_Scen_Medel`
UNION ALL SELECT * FROM `attributes`.`ic_ST_MIN_Scen_Minimum`
UNION ALL SELECT * FROM `attributes`.`ic_AC_NAM_Skådespelare_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_AC_GEN_Skådespelare_Kön`
UNION ALL SELECT * FROM `attributes`.`ic_AC_PLV_Skådespelare_Yrkesnivå`
UNION ALL SELECT * FROM `attributes`.`ic_PR_NAM_Föreställning_Namn`
UNION ALL SELECT * FROM `attributes`.`ic_PR_LEN_Föreställning_Längd`
UNION ALL SELECT * FROM `ties`.`ic_AC_partner_AC_with_ONG_currently`
UNION ALL SELECT * FROM `ties`.`ic_AC_subset_PN_of`
UNION ALL SELECT * FROM `ties`.`ic_EV_in_AC_rollsattes`
UNION ALL SELECT * FROM `ties`.`ic_AC_deltar_PR_in_RAT_fick`
UNION ALL SELECT * FROM `ties`.`ic_ST_at_PR_spelas`
UNION ALL SELECT * FROM `ties`.`ic_AC_förälder_AC_barn_PAT_har`
UNION ALL SELECT * FROM `ties`.`ic_PR_innehåll_ST_plats_EV_of`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Scen_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_ST_Scen_2nd`
UNION ALL SELECT * FROM `anchors`.`ic_key_AC_Skådespelare_1st`
UNION ALL SELECT * FROM `anchors`.`ic_key_PR_Föreställning_1st`
UNION ALL SELECT * FROM `nexuses`.`ic_key_EV_Händelse_1st`
;
