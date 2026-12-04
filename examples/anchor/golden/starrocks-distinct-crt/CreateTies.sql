-- TIES ---------------------------------------------------------------------------------------------------------------
--
-- Ties are used to represent relationships between entities.
-- They come in four flavors: static, historized, knotted static, and knotted historized.
-- Ties have cardinality, constraining how members may participate in the relationship.
-- Every entity that is a member in a tie has a specified role in the relationship.
-- Ties must have at least two anchor roles and zero or more knot roles.
--
-- In a concurrent-reliance-temporal model a tie is two tables, as an attribute is. The posit table holds the roles, and
-- the changing time if the tie is historized, under an identity of the posit's own, given by the load; the annex table
-- holds who said it (the positor), when, how reliable the positor thinks it is, and the assertion that is computed from
-- that (+, ? or -, as for attributes). The posit table is hashed on the first role of the tie's
-- key that is an anchor or a nexus, in that one's colocation group, as the tie of uni is, and its primary key is that
-- role and the posit's identity: a Primary Key table is distributed by key columns, which come first. The annex is hashed
-- on the posit's identity, in no group. Keys and references are declared, not enforced: the integrity checks find what
-- breaks them.
--
-- Knotted historized tie posit table ---------------------------------------------------------------------------------
-- AC_partner_AC_with_ONG_currently_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_partner_AC_with_ONG_currently_Posit` (
    `AC_ID_partner` smallint NOT NULL COMMENT 'One of the actors in the partnership.',
    `AC_partner_AC_with_ONG_currently_ID` int NOT NULL,
    `AC_ID_with` smallint NOT NULL COMMENT 'The other actor in the partnership.',
    `ONG_ID_currently` smallint NOT NULL COMMENT 'Whether the partnership is still ongoing (Yes) or has ended (No).',
    `AC_partner_AC_with_ONG_currently_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`AC_ID_partner`, `AC_partner_AC_with_ONG_currently_ID`)
COMMENT 'Marriage or domestic partnership between two actors. This is a one-to-one relationship, since an actor can have at most one partner at any point in time. History is never deleted, so the end of a partnership is recorded by changing its ongoing status to No.'
DISTRIBUTED BY HASH(`AC_ID_partner`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "unique_constraints" = "AC_partner_AC_with_ONG_currently_ID",
    "foreign_key_constraints" = "(AC_ID_partner) REFERENCES anchors.AC_Actor(AC_ID);(AC_ID_with) REFERENCES anchors.AC_Actor(AC_ID);(ONG_ID_currently) REFERENCES knots.ONG_Ongoing(ONG_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_partner_AC_with_ONG_currently_Annex table (of AC_partner_AC_with_ONG_currently_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_partner_AC_with_ONG_currently_Annex` (
    `AC_partner_AC_with_ONG_currently_ID` int NOT NULL,
    `AC_partner_AC_with_ONG_currently_Positor` smallint NOT NULL,
    `AC_partner_AC_with_ONG_currently_PositedAt` datetime NOT NULL,
    `AC_partner_AC_with_ONG_currently_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_partner_AC_with_ONG_currently` int NOT NULL,
    `AC_partner_AC_with_ONG_currently_Assertion` char(1) AS (
        CASE
            WHEN `AC_partner_AC_with_ONG_currently_Reliability` > 0 THEN '+'
            WHEN `AC_partner_AC_with_ONG_currently_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_partner_AC_with_ONG_currently_ID`, `AC_partner_AC_with_ONG_currently_Positor`, `AC_partner_AC_with_ONG_currently_PositedAt`)
DISTRIBUTED BY HASH(`AC_partner_AC_with_ONG_currently_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_partner_AC_with_ONG_currently_ID) REFERENCES ties.AC_partner_AC_with_ONG_currently_Posit(AC_partner_AC_with_ONG_currently_ID)"
);
-- Static tie posit table ---------------------------------------------------------------------------------------------
-- AC_subset_PN_of_Posit table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_subset_PN_of_Posit` (
    `AC_ID_subset` smallint NOT NULL COMMENT 'An actor, a person who performs parts in programs and is cast in events.',
    `AC_subset_PN_of_ID` int NOT NULL,
    `PN_ID_of` bigint NOT NULL COMMENT 'The person who is the actor.'
)
PRIMARY KEY (`AC_ID_subset`, `AC_subset_PN_of_ID`)
DISTRIBUTED BY HASH(`AC_ID_subset`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "unique_constraints" = "AC_subset_PN_of_ID",
    "foreign_key_constraints" = "(AC_ID_subset) REFERENCES anchors.AC_Actor(AC_ID);(PN_ID_of) REFERENCES anchors.PN_Person(PN_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_subset_PN_of_Annex table (of AC_subset_PN_of_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_subset_PN_of_Annex` (
    `AC_subset_PN_of_ID` int NOT NULL,
    `AC_subset_PN_of_Positor` smallint NOT NULL,
    `AC_subset_PN_of_PositedAt` datetime NOT NULL,
    `AC_subset_PN_of_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_subset_PN_of` int NOT NULL,
    `AC_subset_PN_of_Assertion` char(1) AS (
        CASE
            WHEN `AC_subset_PN_of_Reliability` > 0 THEN '+'
            WHEN `AC_subset_PN_of_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_subset_PN_of_ID`, `AC_subset_PN_of_Positor`, `AC_subset_PN_of_PositedAt`)
DISTRIBUTED BY HASH(`AC_subset_PN_of_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_subset_PN_of_ID) REFERENCES ties.AC_subset_PN_of_Posit(AC_subset_PN_of_ID)"
);
-- Static tie posit table ---------------------------------------------------------------------------------------------
-- EV_in_AC_wasCast_Posit table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`EV_in_AC_wasCast_Posit` (
    `EV_ID_in` bigint NOT NULL COMMENT 'The event the actor was cast in.',
    `EV_in_AC_wasCast_ID` int NOT NULL,
    `AC_ID_wasCast` smallint NOT NULL COMMENT 'An actor cast in the event.'
)
PRIMARY KEY (`EV_ID_in`, `EV_in_AC_wasCast_ID`)
COMMENT 'The actors that were cast in an event, meaning those who performed at that performance.'
DISTRIBUTED BY HASH(`EV_ID_in`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Event",
    "unique_constraints" = "EV_in_AC_wasCast_ID",
    "foreign_key_constraints" = "(EV_ID_in) REFERENCES nexuses.EV_Event(EV_ID);(AC_ID_wasCast) REFERENCES anchors.AC_Actor(AC_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- EV_in_AC_wasCast_Annex table (of EV_in_AC_wasCast_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`EV_in_AC_wasCast_Annex` (
    `EV_in_AC_wasCast_ID` int NOT NULL,
    `EV_in_AC_wasCast_Positor` smallint NOT NULL,
    `EV_in_AC_wasCast_PositedAt` datetime NOT NULL,
    `EV_in_AC_wasCast_Reliability` decimal(5,2) NOT NULL,
    `Metadata_EV_in_AC_wasCast` int NOT NULL,
    `EV_in_AC_wasCast_Assertion` char(1) AS (
        CASE
            WHEN `EV_in_AC_wasCast_Reliability` > 0 THEN '+'
            WHEN `EV_in_AC_wasCast_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_in_AC_wasCast_ID`, `EV_in_AC_wasCast_Positor`, `EV_in_AC_wasCast_PositedAt`)
DISTRIBUTED BY HASH(`EV_in_AC_wasCast_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(EV_in_AC_wasCast_ID) REFERENCES ties.EV_in_AC_wasCast_Posit(EV_in_AC_wasCast_ID)"
);
-- Knotted historized tie posit table ---------------------------------------------------------------------------------
-- AC_part_PR_in_RAT_got_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_part_PR_in_RAT_got_Posit` (
    `AC_ID_part` smallint NOT NULL COMMENT 'The actor having a part in the program.',
    `AC_part_PR_in_RAT_got_ID` int NOT NULL,
    `PR_ID_in` bigint NOT NULL COMMENT 'The program the actor has a part in.',
    `RAT_ID_got` smallint NOT NULL COMMENT 'The rating the actor got for the part.',
    `AC_part_PR_in_RAT_got_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`AC_ID_part`, `AC_part_PR_in_RAT_got_ID`)
COMMENT 'Actors having a part in a program, along with a rating of how well they perform the part. Historized, since the rating may change over time.'
DISTRIBUTED BY HASH(`AC_ID_part`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "unique_constraints" = "AC_part_PR_in_RAT_got_ID",
    "foreign_key_constraints" = "(AC_ID_part) REFERENCES anchors.AC_Actor(AC_ID);(PR_ID_in) REFERENCES anchors.PR_Program(PR_ID);(RAT_ID_got) REFERENCES knots.RAT_Rating(RAT_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_part_PR_in_RAT_got_Annex table (of AC_part_PR_in_RAT_got_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_part_PR_in_RAT_got_Annex` (
    `AC_part_PR_in_RAT_got_ID` int NOT NULL,
    `AC_part_PR_in_RAT_got_Positor` smallint NOT NULL,
    `AC_part_PR_in_RAT_got_PositedAt` datetime NOT NULL,
    `AC_part_PR_in_RAT_got_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_part_PR_in_RAT_got` int NOT NULL,
    `AC_part_PR_in_RAT_got_Assertion` char(1) AS (
        CASE
            WHEN `AC_part_PR_in_RAT_got_Reliability` > 0 THEN '+'
            WHEN `AC_part_PR_in_RAT_got_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_part_PR_in_RAT_got_ID`, `AC_part_PR_in_RAT_got_Positor`, `AC_part_PR_in_RAT_got_PositedAt`)
DISTRIBUTED BY HASH(`AC_part_PR_in_RAT_got_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_part_PR_in_RAT_got_ID) REFERENCES ties.AC_part_PR_in_RAT_got_Posit(AC_part_PR_in_RAT_got_ID)"
);
-- Historized tie posit table -----------------------------------------------------------------------------------------
-- ST_at_PR_isPlaying_Posit table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`ST_at_PR_isPlaying_Posit` (
    `ST_ID_at` int NOT NULL COMMENT 'The stage where the program is playing.',
    `ST_at_PR_isPlaying_ID` int NOT NULL,
    `PR_ID_isPlaying` bigint NOT NULL COMMENT 'The program playing at the stage.',
    `ST_at_PR_isPlaying_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`ST_ID_at`, `ST_at_PR_isPlaying_ID`)
COMMENT 'Programs that are currently playing at stages, meaning which stage is running which program. Historized over time.'
DISTRIBUTED BY HASH(`ST_ID_at`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Stage",
    "unique_constraints" = "ST_at_PR_isPlaying_ID",
    "foreign_key_constraints" = "(ST_ID_at) REFERENCES anchors.ST_Stage(ST_ID);(PR_ID_isPlaying) REFERENCES anchors.PR_Program(PR_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- ST_at_PR_isPlaying_Annex table (of ST_at_PR_isPlaying_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`ST_at_PR_isPlaying_Annex` (
    `ST_at_PR_isPlaying_ID` int NOT NULL,
    `ST_at_PR_isPlaying_Positor` smallint NOT NULL,
    `ST_at_PR_isPlaying_PositedAt` datetime NOT NULL,
    `ST_at_PR_isPlaying_Reliability` decimal(5,2) NOT NULL,
    `Metadata_ST_at_PR_isPlaying` int NOT NULL,
    `ST_at_PR_isPlaying_Assertion` char(1) AS (
        CASE
            WHEN `ST_at_PR_isPlaying_Reliability` > 0 THEN '+'
            WHEN `ST_at_PR_isPlaying_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_at_PR_isPlaying_ID`, `ST_at_PR_isPlaying_Positor`, `ST_at_PR_isPlaying_PositedAt`)
DISTRIBUTED BY HASH(`ST_at_PR_isPlaying_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_at_PR_isPlaying_ID) REFERENCES ties.ST_at_PR_isPlaying_Posit(ST_at_PR_isPlaying_ID)"
);
-- Knotted static tie posit table -------------------------------------------------------------------------------------
-- AC_parent_AC_child_PAT_having_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_parent_AC_child_PAT_having_Posit` (
    `AC_ID_parent` smallint NOT NULL COMMENT 'The actor who is the parent.',
    `AC_parent_AC_child_PAT_having_ID` int NOT NULL,
    `AC_ID_child` smallint NOT NULL COMMENT 'The actor who is the child.',
    `PAT_ID_having` smallint NOT NULL COMMENT 'The type of parental relationship.'
)
PRIMARY KEY (`AC_ID_parent`, `AC_parent_AC_child_PAT_having_ID`)
COMMENT 'Parent-child relationships between actors, along with the type of parental relationship.'
DISTRIBUTED BY HASH(`AC_ID_parent`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Actor",
    "unique_constraints" = "AC_parent_AC_child_PAT_having_ID",
    "foreign_key_constraints" = "(AC_ID_parent) REFERENCES anchors.AC_Actor(AC_ID);(AC_ID_child) REFERENCES anchors.AC_Actor(AC_ID);(PAT_ID_having) REFERENCES knots.PAT_ParentalType(PAT_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_parent_AC_child_PAT_having_Annex table (of AC_parent_AC_child_PAT_having_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_parent_AC_child_PAT_having_Annex` (
    `AC_parent_AC_child_PAT_having_ID` int NOT NULL,
    `AC_parent_AC_child_PAT_having_Positor` smallint NOT NULL,
    `AC_parent_AC_child_PAT_having_PositedAt` datetime NOT NULL,
    `AC_parent_AC_child_PAT_having_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_parent_AC_child_PAT_having` int NOT NULL,
    `AC_parent_AC_child_PAT_having_Assertion` char(1) AS (
        CASE
            WHEN `AC_parent_AC_child_PAT_having_Reliability` > 0 THEN '+'
            WHEN `AC_parent_AC_child_PAT_having_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_parent_AC_child_PAT_having_ID`, `AC_parent_AC_child_PAT_having_Positor`, `AC_parent_AC_child_PAT_having_PositedAt`)
DISTRIBUTED BY HASH(`AC_parent_AC_child_PAT_having_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_parent_AC_child_PAT_having_ID) REFERENCES ties.AC_parent_AC_child_PAT_having_Posit(AC_parent_AC_child_PAT_having_ID)"
);
-- Historized tie posit table -----------------------------------------------------------------------------------------
-- PR_content_ST_location_EV_of_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`PR_content_ST_location_EV_of_Posit` (
    `PR_ID_content` bigint NOT NULL COMMENT 'The program that made up the content of the event.',
    `PR_content_ST_location_EV_of_ID` int NOT NULL,
    `ST_ID_location` int NOT NULL COMMENT 'The stage where the event was located.',
    `EV_ID_of` bigint NOT NULL COMMENT 'The event.',
    `PR_content_ST_location_EV_of_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`PR_ID_content`, `PR_content_ST_location_EV_of_ID`)
COMMENT 'The program content and stage location of an event, connecting each event to what was played and where. This deliberately repeats the wasHeldAt and wasPlayed roles of the Event nexus, to show that the same fact can be modeled either as nexus roles or as a tie.'
DISTRIBUTED BY HASH(`PR_ID_content`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Program",
    "unique_constraints" = "PR_content_ST_location_EV_of_ID",
    "foreign_key_constraints" = "(PR_ID_content) REFERENCES anchors.PR_Program(PR_ID);(ST_ID_location) REFERENCES anchors.ST_Stage(ST_ID);(EV_ID_of) REFERENCES nexuses.EV_Event(EV_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- PR_content_ST_location_EV_of_Annex table (of PR_content_ST_location_EV_of_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`PR_content_ST_location_EV_of_Annex` (
    `PR_content_ST_location_EV_of_ID` int NOT NULL,
    `PR_content_ST_location_EV_of_Positor` smallint NOT NULL,
    `PR_content_ST_location_EV_of_PositedAt` datetime NOT NULL,
    `PR_content_ST_location_EV_of_Reliability` decimal(5,2) NOT NULL,
    `Metadata_PR_content_ST_location_EV_of` int NOT NULL,
    `PR_content_ST_location_EV_of_Assertion` char(1) AS (
        CASE
            WHEN `PR_content_ST_location_EV_of_Reliability` > 0 THEN '+'
            WHEN `PR_content_ST_location_EV_of_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`PR_content_ST_location_EV_of_ID`, `PR_content_ST_location_EV_of_Positor`, `PR_content_ST_location_EV_of_PositedAt`)
DISTRIBUTED BY HASH(`PR_content_ST_location_EV_of_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(PR_content_ST_location_EV_of_ID) REFERENCES ties.PR_content_ST_location_EV_of_Posit(PR_content_ST_location_EV_of_ID)"
);
