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
    `Metadata_AC_partner_AC_with_ONG_currently` bigint NOT NULL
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
    `Metadata_AC_subset_PN_of` bigint NOT NULL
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
    `Metadata_EV_in_AC_wasCast` bigint NOT NULL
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
    `Metadata_AC_part_PR_in_RAT_got` bigint NOT NULL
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
    `Metadata_ST_at_PR_isPlaying` bigint NOT NULL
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
    `Metadata_AC_parent_AC_child_PAT_having` bigint NOT NULL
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
    `Metadata_PR_content_ST_location_EV_of` bigint NOT NULL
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
