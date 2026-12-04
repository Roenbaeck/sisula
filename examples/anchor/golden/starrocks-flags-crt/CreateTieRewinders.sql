-- TIE REWINDERS AND FORWARDERS ---------------------------------------------------------------------------------------
--
-- As for attributes: r<posit table> has the posits up to @changingTimepoint, f<posit table> those after it, r<annex
-- table> the annex rows up to @positingTimepoint, and r<tie> (f<tie>) each posit up to (after) @changingTimepoint with the
-- latest of its annex rows up to @positingTimepoint, of each positor, or of @positor alone when it is set. A static tie
-- has no changing time, so its r<tie> does not read @changingTimepoint, and it has no forwarder.
--
CREATE OR REPLACE VIEW `ties`.`rAC_partner_AC_with_ONG_currently_Posit` AS
SELECT
    `AC_partner_AC_with_ONG_currently_ID`,
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
WHERE
    `AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_partner_AC_with_ONG_currently_Posit` AS
SELECT
    `AC_partner_AC_with_ONG_currently_ID`,
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit`
WHERE
    `AC_partner_AC_with_ONG_currently_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_partner_AC_with_ONG_currently_Annex` AS
SELECT
    `Metadata_AC_partner_AC_with_ONG_currently`,
    `AC_partner_AC_with_ONG_currently_ID`,
    `AC_partner_AC_with_ONG_currently_PositedAt`,
    `AC_partner_AC_with_ONG_currently_Positor`,
    `AC_partner_AC_with_ONG_currently_Reliability`,
    `AC_partner_AC_with_ONG_currently_Assertion`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Annex`
WHERE
    `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_partner_AC_with_ONG_currently` AS
SELECT
    a.`Metadata_AC_partner_AC_with_ONG_currently`,
    p.`AC_partner_AC_with_ONG_currently_ID`,
    p.`AC_ID_partner`,
    p.`AC_ID_with`,
    p.`ONG_ID_currently`,
    p.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    a.`AC_partner_AC_with_ONG_currently_PositedAt`,
    a.`AC_partner_AC_with_ONG_currently_Positor`,
    a.`AC_partner_AC_with_ONG_currently_Reliability`,
    a.`AC_partner_AC_with_ONG_currently_Assertion`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Positor`,
        max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
        max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
        max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
        max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently_Annex`
    WHERE
        `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_partner_AC_with_ONG_currently_Positor` = COALESCE(CAST(@positor AS smallint), `AC_partner_AC_with_ONG_currently_Positor`)
    GROUP BY
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Positor`
) a
ON
    a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
WHERE
    p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_partner_AC_with_ONG_currently` AS
SELECT
    a.`Metadata_AC_partner_AC_with_ONG_currently`,
    p.`AC_partner_AC_with_ONG_currently_ID`,
    p.`AC_ID_partner`,
    p.`AC_ID_with`,
    p.`ONG_ID_currently`,
    p.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    a.`AC_partner_AC_with_ONG_currently_PositedAt`,
    a.`AC_partner_AC_with_ONG_currently_Positor`,
    a.`AC_partner_AC_with_ONG_currently_Reliability`,
    a.`AC_partner_AC_with_ONG_currently_Assertion`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Positor`,
        max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
        max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
        max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
        max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently_Annex`
    WHERE
        `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_partner_AC_with_ONG_currently_Positor` = COALESCE(CAST(@positor AS smallint), `AC_partner_AC_with_ONG_currently_Positor`)
    GROUP BY
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Positor`
) a
ON
    a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
WHERE
    p.`AC_partner_AC_with_ONG_currently_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_subset_PN_of_Annex` AS
SELECT
    `Metadata_AC_subset_PN_of`,
    `AC_subset_PN_of_ID`,
    `AC_subset_PN_of_PositedAt`,
    `AC_subset_PN_of_Positor`,
    `AC_subset_PN_of_Reliability`,
    `AC_subset_PN_of_Assertion`
FROM
    `ties`.`AC_subset_PN_of_Annex`
WHERE
    `AC_subset_PN_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_subset_PN_of` AS
SELECT
    a.`Metadata_AC_subset_PN_of`,
    p.`AC_subset_PN_of_ID`,
    p.`AC_ID_subset`,
    p.`PN_ID_of`,
    a.`AC_subset_PN_of_PositedAt`,
    a.`AC_subset_PN_of_Positor`,
    a.`AC_subset_PN_of_Reliability`,
    a.`AC_subset_PN_of_Assertion`
FROM
    `ties`.`AC_subset_PN_of_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_subset_PN_of_ID`,
        `AC_subset_PN_of_Positor`,
        max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
        max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
        max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`,
        max_by(`AC_subset_PN_of_Assertion`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Assertion`
    FROM
        `ties`.`AC_subset_PN_of_Annex`
    WHERE
        `AC_subset_PN_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_subset_PN_of_Positor` = COALESCE(CAST(@positor AS smallint), `AC_subset_PN_of_Positor`)
    GROUP BY
        `AC_subset_PN_of_ID`,
        `AC_subset_PN_of_Positor`
) a
ON
    a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
;
CREATE OR REPLACE VIEW `ties`.`rEV_in_AC_wasCast_Annex` AS
SELECT
    `Metadata_EV_in_AC_wasCast`,
    `EV_in_AC_wasCast_ID`,
    `EV_in_AC_wasCast_PositedAt`,
    `EV_in_AC_wasCast_Positor`,
    `EV_in_AC_wasCast_Reliability`,
    `EV_in_AC_wasCast_Assertion`
FROM
    `ties`.`EV_in_AC_wasCast_Annex`
WHERE
    `EV_in_AC_wasCast_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rEV_in_AC_wasCast` AS
SELECT
    a.`Metadata_EV_in_AC_wasCast`,
    p.`EV_in_AC_wasCast_ID`,
    p.`EV_ID_in`,
    p.`AC_ID_wasCast`,
    a.`EV_in_AC_wasCast_PositedAt`,
    a.`EV_in_AC_wasCast_Positor`,
    a.`EV_in_AC_wasCast_Reliability`,
    a.`EV_in_AC_wasCast_Assertion`
FROM
    `ties`.`EV_in_AC_wasCast_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_in_AC_wasCast_ID`,
        `EV_in_AC_wasCast_Positor`,
        max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
        max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
        max_by(`EV_in_AC_wasCast_Reliability`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Reliability`,
        max_by(`EV_in_AC_wasCast_Assertion`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Assertion`
    FROM
        `ties`.`EV_in_AC_wasCast_Annex`
    WHERE
        `EV_in_AC_wasCast_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_in_AC_wasCast_Positor` = COALESCE(CAST(@positor AS smallint), `EV_in_AC_wasCast_Positor`)
    GROUP BY
        `EV_in_AC_wasCast_ID`,
        `EV_in_AC_wasCast_Positor`
) a
ON
    a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
;
CREATE OR REPLACE VIEW `ties`.`rAC_part_PR_in_RAT_got_Posit` AS
SELECT
    `AC_part_PR_in_RAT_got_ID`,
    `AC_ID_part`,
    `PR_ID_in`,
    `RAT_ID_got`,
    `AC_part_PR_in_RAT_got_ChangedAt`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Posit`
WHERE
    `AC_part_PR_in_RAT_got_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_part_PR_in_RAT_got_Posit` AS
SELECT
    `AC_part_PR_in_RAT_got_ID`,
    `AC_ID_part`,
    `PR_ID_in`,
    `RAT_ID_got`,
    `AC_part_PR_in_RAT_got_ChangedAt`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Posit`
WHERE
    `AC_part_PR_in_RAT_got_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_part_PR_in_RAT_got_Annex` AS
SELECT
    `Metadata_AC_part_PR_in_RAT_got`,
    `AC_part_PR_in_RAT_got_ID`,
    `AC_part_PR_in_RAT_got_PositedAt`,
    `AC_part_PR_in_RAT_got_Positor`,
    `AC_part_PR_in_RAT_got_Reliability`,
    `AC_part_PR_in_RAT_got_Assertion`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Annex`
WHERE
    `AC_part_PR_in_RAT_got_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_part_PR_in_RAT_got` AS
SELECT
    a.`Metadata_AC_part_PR_in_RAT_got`,
    p.`AC_part_PR_in_RAT_got_ID`,
    p.`AC_ID_part`,
    p.`PR_ID_in`,
    p.`RAT_ID_got`,
    p.`AC_part_PR_in_RAT_got_ChangedAt`,
    a.`AC_part_PR_in_RAT_got_PositedAt`,
    a.`AC_part_PR_in_RAT_got_Positor`,
    a.`AC_part_PR_in_RAT_got_Reliability`,
    a.`AC_part_PR_in_RAT_got_Assertion`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_part_PR_in_RAT_got_ID`,
        `AC_part_PR_in_RAT_got_Positor`,
        max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
        max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
        max_by(`AC_part_PR_in_RAT_got_Reliability`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Reliability`,
        max_by(`AC_part_PR_in_RAT_got_Assertion`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Assertion`
    FROM
        `ties`.`AC_part_PR_in_RAT_got_Annex`
    WHERE
        `AC_part_PR_in_RAT_got_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_part_PR_in_RAT_got_Positor` = COALESCE(CAST(@positor AS smallint), `AC_part_PR_in_RAT_got_Positor`)
    GROUP BY
        `AC_part_PR_in_RAT_got_ID`,
        `AC_part_PR_in_RAT_got_Positor`
) a
ON
    a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
WHERE
    p.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_part_PR_in_RAT_got` AS
SELECT
    a.`Metadata_AC_part_PR_in_RAT_got`,
    p.`AC_part_PR_in_RAT_got_ID`,
    p.`AC_ID_part`,
    p.`PR_ID_in`,
    p.`RAT_ID_got`,
    p.`AC_part_PR_in_RAT_got_ChangedAt`,
    a.`AC_part_PR_in_RAT_got_PositedAt`,
    a.`AC_part_PR_in_RAT_got_Positor`,
    a.`AC_part_PR_in_RAT_got_Reliability`,
    a.`AC_part_PR_in_RAT_got_Assertion`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_part_PR_in_RAT_got_ID`,
        `AC_part_PR_in_RAT_got_Positor`,
        max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
        max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
        max_by(`AC_part_PR_in_RAT_got_Reliability`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Reliability`,
        max_by(`AC_part_PR_in_RAT_got_Assertion`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Assertion`
    FROM
        `ties`.`AC_part_PR_in_RAT_got_Annex`
    WHERE
        `AC_part_PR_in_RAT_got_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_part_PR_in_RAT_got_Positor` = COALESCE(CAST(@positor AS smallint), `AC_part_PR_in_RAT_got_Positor`)
    GROUP BY
        `AC_part_PR_in_RAT_got_ID`,
        `AC_part_PR_in_RAT_got_Positor`
) a
ON
    a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
WHERE
    p.`AC_part_PR_in_RAT_got_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_isPlaying_Posit` AS
SELECT
    `ST_at_PR_isPlaying_ID`,
    `ST_ID_at`,
    `PR_ID_isPlaying`,
    `ST_at_PR_isPlaying_ChangedAt`
FROM
    `ties`.`ST_at_PR_isPlaying_Posit`
WHERE
    `ST_at_PR_isPlaying_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fST_at_PR_isPlaying_Posit` AS
SELECT
    `ST_at_PR_isPlaying_ID`,
    `ST_ID_at`,
    `PR_ID_isPlaying`,
    `ST_at_PR_isPlaying_ChangedAt`
FROM
    `ties`.`ST_at_PR_isPlaying_Posit`
WHERE
    `ST_at_PR_isPlaying_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_isPlaying_Annex` AS
SELECT
    `Metadata_ST_at_PR_isPlaying`,
    `ST_at_PR_isPlaying_ID`,
    `ST_at_PR_isPlaying_PositedAt`,
    `ST_at_PR_isPlaying_Positor`,
    `ST_at_PR_isPlaying_Reliability`,
    `ST_at_PR_isPlaying_Assertion`
FROM
    `ties`.`ST_at_PR_isPlaying_Annex`
WHERE
    `ST_at_PR_isPlaying_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_isPlaying` AS
SELECT
    a.`Metadata_ST_at_PR_isPlaying`,
    p.`ST_at_PR_isPlaying_ID`,
    p.`ST_ID_at`,
    p.`PR_ID_isPlaying`,
    p.`ST_at_PR_isPlaying_ChangedAt`,
    a.`ST_at_PR_isPlaying_PositedAt`,
    a.`ST_at_PR_isPlaying_Positor`,
    a.`ST_at_PR_isPlaying_Reliability`,
    a.`ST_at_PR_isPlaying_Assertion`
FROM
    `ties`.`ST_at_PR_isPlaying_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_at_PR_isPlaying_ID`,
        `ST_at_PR_isPlaying_Positor`,
        max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
        max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
        max_by(`ST_at_PR_isPlaying_Reliability`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Reliability`,
        max_by(`ST_at_PR_isPlaying_Assertion`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Assertion`
    FROM
        `ties`.`ST_at_PR_isPlaying_Annex`
    WHERE
        `ST_at_PR_isPlaying_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_at_PR_isPlaying_Positor` = COALESCE(CAST(@positor AS smallint), `ST_at_PR_isPlaying_Positor`)
    GROUP BY
        `ST_at_PR_isPlaying_ID`,
        `ST_at_PR_isPlaying_Positor`
) a
ON
    a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
WHERE
    p.`ST_at_PR_isPlaying_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fST_at_PR_isPlaying` AS
SELECT
    a.`Metadata_ST_at_PR_isPlaying`,
    p.`ST_at_PR_isPlaying_ID`,
    p.`ST_ID_at`,
    p.`PR_ID_isPlaying`,
    p.`ST_at_PR_isPlaying_ChangedAt`,
    a.`ST_at_PR_isPlaying_PositedAt`,
    a.`ST_at_PR_isPlaying_Positor`,
    a.`ST_at_PR_isPlaying_Reliability`,
    a.`ST_at_PR_isPlaying_Assertion`
FROM
    `ties`.`ST_at_PR_isPlaying_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_at_PR_isPlaying_ID`,
        `ST_at_PR_isPlaying_Positor`,
        max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
        max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
        max_by(`ST_at_PR_isPlaying_Reliability`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Reliability`,
        max_by(`ST_at_PR_isPlaying_Assertion`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Assertion`
    FROM
        `ties`.`ST_at_PR_isPlaying_Annex`
    WHERE
        `ST_at_PR_isPlaying_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_at_PR_isPlaying_Positor` = COALESCE(CAST(@positor AS smallint), `ST_at_PR_isPlaying_Positor`)
    GROUP BY
        `ST_at_PR_isPlaying_ID`,
        `ST_at_PR_isPlaying_Positor`
) a
ON
    a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
WHERE
    p.`ST_at_PR_isPlaying_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_parent_AC_child_PAT_having_Annex` AS
SELECT
    `Metadata_AC_parent_AC_child_PAT_having`,
    `AC_parent_AC_child_PAT_having_ID`,
    `AC_parent_AC_child_PAT_having_PositedAt`,
    `AC_parent_AC_child_PAT_having_Positor`,
    `AC_parent_AC_child_PAT_having_Reliability`,
    `AC_parent_AC_child_PAT_having_Assertion`
FROM
    `ties`.`AC_parent_AC_child_PAT_having_Annex`
WHERE
    `AC_parent_AC_child_PAT_having_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_parent_AC_child_PAT_having` AS
SELECT
    a.`Metadata_AC_parent_AC_child_PAT_having`,
    p.`AC_parent_AC_child_PAT_having_ID`,
    p.`AC_ID_parent`,
    p.`AC_ID_child`,
    p.`PAT_ID_having`,
    a.`AC_parent_AC_child_PAT_having_PositedAt`,
    a.`AC_parent_AC_child_PAT_having_Positor`,
    a.`AC_parent_AC_child_PAT_having_Reliability`,
    a.`AC_parent_AC_child_PAT_having_Assertion`
FROM
    `ties`.`AC_parent_AC_child_PAT_having_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_parent_AC_child_PAT_having_ID`,
        `AC_parent_AC_child_PAT_having_Positor`,
        max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
        max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
        max_by(`AC_parent_AC_child_PAT_having_Reliability`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Reliability`,
        max_by(`AC_parent_AC_child_PAT_having_Assertion`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Assertion`
    FROM
        `ties`.`AC_parent_AC_child_PAT_having_Annex`
    WHERE
        `AC_parent_AC_child_PAT_having_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_parent_AC_child_PAT_having_Positor` = COALESCE(CAST(@positor AS smallint), `AC_parent_AC_child_PAT_having_Positor`)
    GROUP BY
        `AC_parent_AC_child_PAT_having_ID`,
        `AC_parent_AC_child_PAT_having_Positor`
) a
ON
    a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
;
CREATE OR REPLACE VIEW `ties`.`rPR_content_ST_location_EV_of_Posit` AS
SELECT
    `PR_content_ST_location_EV_of_ID`,
    `PR_ID_content`,
    `ST_ID_location`,
    `EV_ID_of`,
    `PR_content_ST_location_EV_of_ChangedAt`
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit`
WHERE
    `PR_content_ST_location_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fPR_content_ST_location_EV_of_Posit` AS
SELECT
    `PR_content_ST_location_EV_of_ID`,
    `PR_ID_content`,
    `ST_ID_location`,
    `EV_ID_of`,
    `PR_content_ST_location_EV_of_ChangedAt`
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit`
WHERE
    `PR_content_ST_location_EV_of_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rPR_content_ST_location_EV_of_Annex` AS
SELECT
    `Metadata_PR_content_ST_location_EV_of`,
    `PR_content_ST_location_EV_of_ID`,
    `PR_content_ST_location_EV_of_PositedAt`,
    `PR_content_ST_location_EV_of_Positor`,
    `PR_content_ST_location_EV_of_Reliability`,
    `PR_content_ST_location_EV_of_Assertion`
FROM
    `ties`.`PR_content_ST_location_EV_of_Annex`
WHERE
    `PR_content_ST_location_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rPR_content_ST_location_EV_of` AS
SELECT
    a.`Metadata_PR_content_ST_location_EV_of`,
    p.`PR_content_ST_location_EV_of_ID`,
    p.`PR_ID_content`,
    p.`ST_ID_location`,
    p.`EV_ID_of`,
    p.`PR_content_ST_location_EV_of_ChangedAt`,
    a.`PR_content_ST_location_EV_of_PositedAt`,
    a.`PR_content_ST_location_EV_of_Positor`,
    a.`PR_content_ST_location_EV_of_Reliability`,
    a.`PR_content_ST_location_EV_of_Assertion`
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_content_ST_location_EV_of_ID`,
        `PR_content_ST_location_EV_of_Positor`,
        max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
        max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
        max_by(`PR_content_ST_location_EV_of_Reliability`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Reliability`,
        max_by(`PR_content_ST_location_EV_of_Assertion`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Assertion`
    FROM
        `ties`.`PR_content_ST_location_EV_of_Annex`
    WHERE
        `PR_content_ST_location_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_content_ST_location_EV_of_Positor` = COALESCE(CAST(@positor AS smallint), `PR_content_ST_location_EV_of_Positor`)
    GROUP BY
        `PR_content_ST_location_EV_of_ID`,
        `PR_content_ST_location_EV_of_Positor`
) a
ON
    a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
WHERE
    p.`PR_content_ST_location_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fPR_content_ST_location_EV_of` AS
SELECT
    a.`Metadata_PR_content_ST_location_EV_of`,
    p.`PR_content_ST_location_EV_of_ID`,
    p.`PR_ID_content`,
    p.`ST_ID_location`,
    p.`EV_ID_of`,
    p.`PR_content_ST_location_EV_of_ChangedAt`,
    a.`PR_content_ST_location_EV_of_PositedAt`,
    a.`PR_content_ST_location_EV_of_Positor`,
    a.`PR_content_ST_location_EV_of_Reliability`,
    a.`PR_content_ST_location_EV_of_Assertion`
FROM
    `ties`.`PR_content_ST_location_EV_of_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_content_ST_location_EV_of_ID`,
        `PR_content_ST_location_EV_of_Positor`,
        max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
        max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
        max_by(`PR_content_ST_location_EV_of_Reliability`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Reliability`,
        max_by(`PR_content_ST_location_EV_of_Assertion`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Assertion`
    FROM
        `ties`.`PR_content_ST_location_EV_of_Annex`
    WHERE
        `PR_content_ST_location_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_content_ST_location_EV_of_Positor` = COALESCE(CAST(@positor AS smallint), `PR_content_ST_location_EV_of_Positor`)
    GROUP BY
        `PR_content_ST_location_EV_of_ID`,
        `PR_content_ST_location_EV_of_Positor`
) a
ON
    a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
WHERE
    p.`PR_content_ST_location_EV_of_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
