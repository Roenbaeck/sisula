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
-- Note: the reference of AC_ID_partner to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_with to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of ONG_ID_currently to ONG_Pågående is not declared: a name in it has other characters than letters A-Z, digits and underscores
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
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_partner_AC_with_ONG_currently_ID"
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
-- Note: the reference of AC_ID_subset to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_subset_PN_of_Posit` (
    `AC_ID_subset` smallint NOT NULL COMMENT 'An actor, a person who performs parts in programs and is cast in events.',
    `AC_subset_PN_of_ID` int NOT NULL,
    `PN_ID_of` bigint NOT NULL COMMENT 'The person who is the actor.'
)
PRIMARY KEY (`AC_ID_subset`, `AC_subset_PN_of_ID`)
DISTRIBUTED BY HASH(`AC_ID_subset`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_subset_PN_of_ID",
    "foreign_key_constraints" = "(PN_ID_of) REFERENCES anchors.PN_Person(PN_ID)"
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
-- EV_in_AC_rollsattes_Posit table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of EV_ID_in to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_rollsattes to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`EV_in_AC_rollsattes_Posit` (
    `EV_ID_in` bigint NOT NULL COMMENT 'The event the actor was cast in.',
    `EV_in_AC_rollsattes_ID` int NOT NULL,
    `AC_ID_rollsattes` smallint NOT NULL COMMENT 'An actor cast in the event.'
)
PRIMARY KEY (`EV_ID_in`, `EV_in_AC_rollsattes_ID`)
COMMENT 'The actors that were cast in an event, meaning those who performed at that performance.'
DISTRIBUTED BY HASH(`EV_ID_in`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "EV_Händelse",
    "unique_constraints" = "EV_in_AC_rollsattes_ID"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- EV_in_AC_rollsattes_Annex table (of EV_in_AC_rollsattes_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`EV_in_AC_rollsattes_Annex` (
    `EV_in_AC_rollsattes_ID` int NOT NULL,
    `EV_in_AC_rollsattes_Positor` smallint NOT NULL,
    `EV_in_AC_rollsattes_PositedAt` datetime NOT NULL,
    `EV_in_AC_rollsattes_Reliability` decimal(5,2) NOT NULL,
    `Metadata_EV_in_AC_rollsattes` int NOT NULL,
    `EV_in_AC_rollsattes_Assertion` char(1) AS (
        CASE
            WHEN `EV_in_AC_rollsattes_Reliability` > 0 THEN '+'
            WHEN `EV_in_AC_rollsattes_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`EV_in_AC_rollsattes_ID`, `EV_in_AC_rollsattes_Positor`, `EV_in_AC_rollsattes_PositedAt`)
DISTRIBUTED BY HASH(`EV_in_AC_rollsattes_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(EV_in_AC_rollsattes_ID) REFERENCES ties.EV_in_AC_rollsattes_Posit(EV_in_AC_rollsattes_ID)"
);
-- Knotted historized tie posit table ---------------------------------------------------------------------------------
-- AC_deltar_PR_in_RAT_fick_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_ID_deltar to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PR_ID_in to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_deltar_PR_in_RAT_fick_Posit` (
    `AC_ID_deltar` smallint NOT NULL COMMENT 'The actor having a part in the program.',
    `AC_deltar_PR_in_RAT_fick_ID` int NOT NULL,
    `PR_ID_in` bigint NOT NULL COMMENT 'The program the actor has a part in.',
    `RAT_ID_fick` smallint NOT NULL COMMENT 'The rating the actor got for the part.',
    `AC_deltar_PR_in_RAT_fick_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`AC_ID_deltar`, `AC_deltar_PR_in_RAT_fick_ID`)
COMMENT 'Actors having a part in a program, along with a rating of how well they perform the part. Historized, since the rating may change over time.'
DISTRIBUTED BY HASH(`AC_ID_deltar`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare",
    "unique_constraints" = "AC_deltar_PR_in_RAT_fick_ID",
    "foreign_key_constraints" = "(RAT_ID_fick) REFERENCES knots.RAT_Betyg(RAT_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_deltar_PR_in_RAT_fick_Annex table (of AC_deltar_PR_in_RAT_fick_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`AC_deltar_PR_in_RAT_fick_Annex` (
    `AC_deltar_PR_in_RAT_fick_ID` int NOT NULL,
    `AC_deltar_PR_in_RAT_fick_Positor` smallint NOT NULL,
    `AC_deltar_PR_in_RAT_fick_PositedAt` datetime NOT NULL,
    `AC_deltar_PR_in_RAT_fick_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_deltar_PR_in_RAT_fick` int NOT NULL,
    `AC_deltar_PR_in_RAT_fick_Assertion` char(1) AS (
        CASE
            WHEN `AC_deltar_PR_in_RAT_fick_Reliability` > 0 THEN '+'
            WHEN `AC_deltar_PR_in_RAT_fick_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_deltar_PR_in_RAT_fick_ID`, `AC_deltar_PR_in_RAT_fick_Positor`, `AC_deltar_PR_in_RAT_fick_PositedAt`)
DISTRIBUTED BY HASH(`AC_deltar_PR_in_RAT_fick_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(AC_deltar_PR_in_RAT_fick_ID) REFERENCES ties.AC_deltar_PR_in_RAT_fick_Posit(AC_deltar_PR_in_RAT_fick_ID)"
);
-- Historized tie posit table -----------------------------------------------------------------------------------------
-- ST_at_PR_spelas_Posit table (having 2 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_ID_spelas to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`ST_at_PR_spelas_Posit` (
    `ST_ID_at` int NOT NULL COMMENT 'The stage where the program is playing.',
    `ST_at_PR_spelas_ID` int NOT NULL,
    `PR_ID_spelas` bigint NOT NULL COMMENT 'The program playing at the stage.',
    `ST_at_PR_spelas_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`ST_ID_at`, `ST_at_PR_spelas_ID`)
COMMENT 'Programs that are currently playing at stages, meaning which stage is running which program. Historized over time.'
DISTRIBUTED BY HASH(`ST_ID_at`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "ST_Scen",
    "unique_constraints" = "ST_at_PR_spelas_ID",
    "foreign_key_constraints" = "(ST_ID_at) REFERENCES anchors.ST_Scen(ST_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- ST_at_PR_spelas_Annex table (of ST_at_PR_spelas_Posit)
-----------------------------------------------------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `ties`.`ST_at_PR_spelas_Annex` (
    `ST_at_PR_spelas_ID` int NOT NULL,
    `ST_at_PR_spelas_Positor` smallint NOT NULL,
    `ST_at_PR_spelas_PositedAt` datetime NOT NULL,
    `ST_at_PR_spelas_Reliability` decimal(5,2) NOT NULL,
    `Metadata_ST_at_PR_spelas` int NOT NULL,
    `ST_at_PR_spelas_Assertion` char(1) AS (
        CASE
            WHEN `ST_at_PR_spelas_Reliability` > 0 THEN '+'
            WHEN `ST_at_PR_spelas_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`ST_at_PR_spelas_ID`, `ST_at_PR_spelas_Positor`, `ST_at_PR_spelas_PositedAt`)
DISTRIBUTED BY HASH(`ST_at_PR_spelas_ID`) BUCKETS 8
PROPERTIES (
    "foreign_key_constraints" = "(ST_at_PR_spelas_ID) REFERENCES ties.ST_at_PR_spelas_Posit(ST_at_PR_spelas_ID)"
);
-- Knotted static tie posit table -------------------------------------------------------------------------------------
-- AC_förälder_AC_barn_PAT_har_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: that AC_förälder_AC_barn_PAT_har_ID is unique is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_förälder to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of AC_ID_barn to AC_Skådespelare is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PAT_ID_har to PAT_Föräldratyp is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_förälder_AC_barn_PAT_har_Posit` (
    `AC_ID_förälder` smallint NOT NULL COMMENT 'The actor who is the parent.',
    `AC_förälder_AC_barn_PAT_har_ID` int NOT NULL,
    `AC_ID_barn` smallint NOT NULL COMMENT 'The actor who is the child.',
    `PAT_ID_har` smallint NOT NULL COMMENT 'The type of parental relationship.'
)
PRIMARY KEY (`AC_ID_förälder`, `AC_förälder_AC_barn_PAT_har_ID`)
COMMENT 'Parent-child relationships between actors, along with the type of parental relationship.'
DISTRIBUTED BY HASH(`AC_ID_förälder`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "AC_Skådespelare"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- AC_förälder_AC_barn_PAT_har_Annex table (of AC_förälder_AC_barn_PAT_har_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of AC_förälder_AC_barn_PAT_har_ID to AC_förälder_AC_barn_PAT_har_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`AC_förälder_AC_barn_PAT_har_Annex` (
    `AC_förälder_AC_barn_PAT_har_ID` int NOT NULL,
    `AC_förälder_AC_barn_PAT_har_Positor` smallint NOT NULL,
    `AC_förälder_AC_barn_PAT_har_PositedAt` datetime NOT NULL,
    `AC_förälder_AC_barn_PAT_har_Reliability` decimal(5,2) NOT NULL,
    `Metadata_AC_förälder_AC_barn_PAT_har` int NOT NULL,
    `AC_förälder_AC_barn_PAT_har_Assertion` char(1) AS (
        CASE
            WHEN `AC_förälder_AC_barn_PAT_har_Reliability` > 0 THEN '+'
            WHEN `AC_förälder_AC_barn_PAT_har_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`AC_förälder_AC_barn_PAT_har_ID`, `AC_förälder_AC_barn_PAT_har_Positor`, `AC_förälder_AC_barn_PAT_har_PositedAt`)
DISTRIBUTED BY HASH(`AC_förälder_AC_barn_PAT_har_ID`) BUCKETS 8;
-- Historized tie posit table -----------------------------------------------------------------------------------------
-- PR_innehåll_ST_plats_EV_of_Posit table (having 3 roles)
-----------------------------------------------------------------------------------------------------------------------
-- Note: that PR_innehåll_ST_plats_EV_of_ID is unique is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of PR_ID_innehåll to PR_Föreställning is not declared: a name in it has other characters than letters A-Z, digits and underscores
-- Note: the reference of EV_ID_of to EV_Händelse is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`PR_innehåll_ST_plats_EV_of_Posit` (
    `PR_ID_innehåll` bigint NOT NULL COMMENT 'The program that made up the content of the event.',
    `PR_innehåll_ST_plats_EV_of_ID` int NOT NULL,
    `ST_ID_plats` int NOT NULL COMMENT 'The stage where the event was located.',
    `EV_ID_of` bigint NOT NULL COMMENT 'The event.',
    `PR_innehåll_ST_plats_EV_of_ChangedAt` datetime NOT NULL
)
PRIMARY KEY (`PR_ID_innehåll`, `PR_innehåll_ST_plats_EV_of_ID`)
COMMENT 'The program content and stage location of an event, connecting each event to what was played and where. This deliberately repeats the wasHeldAt and wasPlayed roles of the Event nexus, to show that the same fact can be modeled either as nexus roles or as a tie.'
DISTRIBUTED BY HASH(`PR_ID_innehåll`) BUCKETS 8
PROPERTIES (
    "colocate_with" = "PR_Föreställning",
    "foreign_key_constraints" = "(ST_ID_plats) REFERENCES anchors.ST_Scen(ST_ID)"
);
-- Tie annex table ----------------------------------------------------------------------------------------------------
-- PR_innehåll_ST_plats_EV_of_Annex table (of PR_innehåll_ST_plats_EV_of_Posit)
-----------------------------------------------------------------------------------------------------------------------
-- Note: the reference of PR_innehåll_ST_plats_EV_of_ID to PR_innehåll_ST_plats_EV_of_Posit is not declared: a name in it has other characters than letters A-Z, digits and underscores
CREATE TABLE IF NOT EXISTS `ties`.`PR_innehåll_ST_plats_EV_of_Annex` (
    `PR_innehåll_ST_plats_EV_of_ID` int NOT NULL,
    `PR_innehåll_ST_plats_EV_of_Positor` smallint NOT NULL,
    `PR_innehåll_ST_plats_EV_of_PositedAt` datetime NOT NULL,
    `PR_innehåll_ST_plats_EV_of_Reliability` decimal(5,2) NOT NULL,
    `Metadata_PR_innehåll_ST_plats_EV_of` int NOT NULL,
    `PR_innehåll_ST_plats_EV_of_Assertion` char(1) AS (
        CASE
            WHEN `PR_innehåll_ST_plats_EV_of_Reliability` > 0 THEN '+'
            WHEN `PR_innehåll_ST_plats_EV_of_Reliability` = 0 THEN '?'
            ELSE '-'
        END
    )
)
PRIMARY KEY (`PR_innehåll_ST_plats_EV_of_ID`, `PR_innehåll_ST_plats_EV_of_Positor`, `PR_innehåll_ST_plats_EV_of_PositedAt`)
DISTRIBUTED BY HASH(`PR_innehåll_ST_plats_EV_of_ID`) BUCKETS 8;
