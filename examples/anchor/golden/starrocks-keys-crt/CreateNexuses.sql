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
-- EV_Event table (with 3 attributes and 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `public`.`EV_Event` (
    `EV_ID` int NOT NULL,
    `ST_ID_wasHeldAt` int NOT NULL COMMENT 'The stage at which the event was held.',
    `PR_ID_wasPlayed` int NOT NULL COMMENT 'The program that was played at the event.',
    `ETY_ID_of` smallint NOT NULL COMMENT 'The type of the event.',
    `Metadata_EV` int NOT NULL
)
PRIMARY KEY (`EV_ID`)
COMMENT 'An event, a single performance of a program held at a stage at a specific date and time.'
DISTRIBUTED BY HASH(`EV_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "foreign_key_constraints" = "(ST_ID_wasHeldAt) REFERENCES public.ST_Stage(ST_ID);(PR_ID_wasPlayed) REFERENCES public.PR_Program(PR_ID);(ETY_ID_of) REFERENCES public.ETY_EventType(ETY_ID)"
);
