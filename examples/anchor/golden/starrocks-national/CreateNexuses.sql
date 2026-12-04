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
