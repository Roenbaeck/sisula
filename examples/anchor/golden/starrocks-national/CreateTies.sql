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
