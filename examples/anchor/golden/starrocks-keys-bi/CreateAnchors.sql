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
CREATE TABLE IF NOT EXISTS `public`.`PN_Person` (
    `PN_ID` int NOT NULL,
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
CREATE TABLE IF NOT EXISTS `public`.`ST_Stage` (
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
CREATE TABLE IF NOT EXISTS `public`.`AC_Actor` (
    `AC_ID` int NOT NULL,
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
CREATE TABLE IF NOT EXISTS `public`.`PR_Program` (
    `PR_ID` int NOT NULL,
    `Metadata_PR` int NOT NULL
)
PRIMARY KEY (`PR_ID`)
COMMENT 'A program, such as a play, show or concert, that can be played on stages.'
DISTRIBUTED BY HASH(`PR_ID`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program"
);
