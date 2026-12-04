-- TIE REWINDERS AND FORWARDERS ---------------------------------------------------------------------------------------
--
-- As for attributes: r<posit table> has the posits up to @changingTimepoint, f<posit table> those after it, r<annex
-- table> the annex rows up to @positingTimepoint, and r<tie> (f<tie>) each posit up to (after) @changingTimepoint with the
-- latest of its annex rows up to @positingTimepoint, of each positor, or of @positor alone when it is set. A static tie
-- has no changing time, so its r<tie> does not read @changingTimepoint, and it has no forwarder.
--
CREATE OR REPLACE VIEW `ties`.`rAC_partner_AC_with_ONG_currently_Fact` AS
SELECT
    `AC_partner_AC_with_ONG_currently_ID`,
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Fact`
WHERE
    `AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_partner_AC_with_ONG_currently_Fact` AS
SELECT
    `AC_partner_AC_with_ONG_currently_ID`,
    `AC_ID_partner`,
    `AC_ID_with`,
    `ONG_ID_currently`,
    `AC_partner_AC_with_ONG_currently_ChangedAt`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Fact`
WHERE
    `AC_partner_AC_with_ONG_currently_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_partner_AC_with_ONG_currently_Meta` AS
SELECT
    `Metadata_AC_partner_AC_with_ONG_currently`,
    `AC_partner_AC_with_ONG_currently_ID`,
    `AC_partner_AC_with_ONG_currently_PositedAt`,
    `AC_partner_AC_with_ONG_currently_Who`,
    `AC_partner_AC_with_ONG_currently_Confidence`,
    `AC_partner_AC_with_ONG_currently_Stance`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Meta`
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
    a.`AC_partner_AC_with_ONG_currently_Who`,
    a.`AC_partner_AC_with_ONG_currently_Confidence`,
    a.`AC_partner_AC_with_ONG_currently_Stance`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Who`,
        max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
        max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
        max_by(`AC_partner_AC_with_ONG_currently_Confidence`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Confidence`,
        max_by(`AC_partner_AC_with_ONG_currently_Stance`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Stance`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently_Meta`
    WHERE
        `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_partner_AC_with_ONG_currently_Who` = COALESCE(CAST(@positor AS smallint), `AC_partner_AC_with_ONG_currently_Who`)
    GROUP BY
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Who`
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
    a.`AC_partner_AC_with_ONG_currently_Who`,
    a.`AC_partner_AC_with_ONG_currently_Confidence`,
    a.`AC_partner_AC_with_ONG_currently_Stance`
FROM
    `ties`.`AC_partner_AC_with_ONG_currently_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Who`,
        max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
        max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
        max_by(`AC_partner_AC_with_ONG_currently_Confidence`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Confidence`,
        max_by(`AC_partner_AC_with_ONG_currently_Stance`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Stance`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently_Meta`
    WHERE
        `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_partner_AC_with_ONG_currently_Who` = COALESCE(CAST(@positor AS smallint), `AC_partner_AC_with_ONG_currently_Who`)
    GROUP BY
        `AC_partner_AC_with_ONG_currently_ID`,
        `AC_partner_AC_with_ONG_currently_Who`
) a
ON
    a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
WHERE
    p.`AC_partner_AC_with_ONG_currently_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_subset_PN_of_Meta` AS
SELECT
    `Metadata_AC_subset_PN_of`,
    `AC_subset_PN_of_ID`,
    `AC_subset_PN_of_PositedAt`,
    `AC_subset_PN_of_Who`,
    `AC_subset_PN_of_Confidence`,
    `AC_subset_PN_of_Stance`
FROM
    `ties`.`AC_subset_PN_of_Meta`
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
    a.`AC_subset_PN_of_Who`,
    a.`AC_subset_PN_of_Confidence`,
    a.`AC_subset_PN_of_Stance`
FROM
    `ties`.`AC_subset_PN_of_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_subset_PN_of_ID`,
        `AC_subset_PN_of_Who`,
        max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
        max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
        max_by(`AC_subset_PN_of_Confidence`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Confidence`,
        max_by(`AC_subset_PN_of_Stance`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Stance`
    FROM
        `ties`.`AC_subset_PN_of_Meta`
    WHERE
        `AC_subset_PN_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_subset_PN_of_Who` = COALESCE(CAST(@positor AS smallint), `AC_subset_PN_of_Who`)
    GROUP BY
        `AC_subset_PN_of_ID`,
        `AC_subset_PN_of_Who`
) a
ON
    a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
;
CREATE OR REPLACE VIEW `ties`.`rEV_in_AC_wasCast_Meta` AS
SELECT
    `Metadata_EV_in_AC_wasCast`,
    `EV_in_AC_wasCast_ID`,
    `EV_in_AC_wasCast_PositedAt`,
    `EV_in_AC_wasCast_Who`,
    `EV_in_AC_wasCast_Confidence`,
    `EV_in_AC_wasCast_Stance`
FROM
    `ties`.`EV_in_AC_wasCast_Meta`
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
    a.`EV_in_AC_wasCast_Who`,
    a.`EV_in_AC_wasCast_Confidence`,
    a.`EV_in_AC_wasCast_Stance`
FROM
    `ties`.`EV_in_AC_wasCast_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_in_AC_wasCast_ID`,
        `EV_in_AC_wasCast_Who`,
        max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
        max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
        max_by(`EV_in_AC_wasCast_Confidence`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Confidence`,
        max_by(`EV_in_AC_wasCast_Stance`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Stance`
    FROM
        `ties`.`EV_in_AC_wasCast_Meta`
    WHERE
        `EV_in_AC_wasCast_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_in_AC_wasCast_Who` = COALESCE(CAST(@positor AS smallint), `EV_in_AC_wasCast_Who`)
    GROUP BY
        `EV_in_AC_wasCast_ID`,
        `EV_in_AC_wasCast_Who`
) a
ON
    a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
;
CREATE OR REPLACE VIEW `ties`.`rAC_part_PR_in_RAT_got_Fact` AS
SELECT
    `AC_part_PR_in_RAT_got_ID`,
    `AC_ID_part`,
    `PR_ID_in`,
    `RAT_ID_got`,
    `AC_part_PR_in_RAT_got_ChangedAt`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Fact`
WHERE
    `AC_part_PR_in_RAT_got_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_part_PR_in_RAT_got_Fact` AS
SELECT
    `AC_part_PR_in_RAT_got_ID`,
    `AC_ID_part`,
    `PR_ID_in`,
    `RAT_ID_got`,
    `AC_part_PR_in_RAT_got_ChangedAt`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Fact`
WHERE
    `AC_part_PR_in_RAT_got_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_part_PR_in_RAT_got_Meta` AS
SELECT
    `Metadata_AC_part_PR_in_RAT_got`,
    `AC_part_PR_in_RAT_got_ID`,
    `AC_part_PR_in_RAT_got_PositedAt`,
    `AC_part_PR_in_RAT_got_Who`,
    `AC_part_PR_in_RAT_got_Confidence`,
    `AC_part_PR_in_RAT_got_Stance`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Meta`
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
    a.`AC_part_PR_in_RAT_got_Who`,
    a.`AC_part_PR_in_RAT_got_Confidence`,
    a.`AC_part_PR_in_RAT_got_Stance`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_part_PR_in_RAT_got_ID`,
        `AC_part_PR_in_RAT_got_Who`,
        max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
        max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
        max_by(`AC_part_PR_in_RAT_got_Confidence`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Confidence`,
        max_by(`AC_part_PR_in_RAT_got_Stance`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Stance`
    FROM
        `ties`.`AC_part_PR_in_RAT_got_Meta`
    WHERE
        `AC_part_PR_in_RAT_got_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_part_PR_in_RAT_got_Who` = COALESCE(CAST(@positor AS smallint), `AC_part_PR_in_RAT_got_Who`)
    GROUP BY
        `AC_part_PR_in_RAT_got_ID`,
        `AC_part_PR_in_RAT_got_Who`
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
    a.`AC_part_PR_in_RAT_got_Who`,
    a.`AC_part_PR_in_RAT_got_Confidence`,
    a.`AC_part_PR_in_RAT_got_Stance`
FROM
    `ties`.`AC_part_PR_in_RAT_got_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_part_PR_in_RAT_got_ID`,
        `AC_part_PR_in_RAT_got_Who`,
        max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
        max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
        max_by(`AC_part_PR_in_RAT_got_Confidence`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Confidence`,
        max_by(`AC_part_PR_in_RAT_got_Stance`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Stance`
    FROM
        `ties`.`AC_part_PR_in_RAT_got_Meta`
    WHERE
        `AC_part_PR_in_RAT_got_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_part_PR_in_RAT_got_Who` = COALESCE(CAST(@positor AS smallint), `AC_part_PR_in_RAT_got_Who`)
    GROUP BY
        `AC_part_PR_in_RAT_got_ID`,
        `AC_part_PR_in_RAT_got_Who`
) a
ON
    a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
WHERE
    p.`AC_part_PR_in_RAT_got_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_isPlaying_Fact` AS
SELECT
    `ST_at_PR_isPlaying_ID`,
    `ST_ID_at`,
    `PR_ID_isPlaying`,
    `ST_at_PR_isPlaying_ChangedAt`
FROM
    `ties`.`ST_at_PR_isPlaying_Fact`
WHERE
    `ST_at_PR_isPlaying_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fST_at_PR_isPlaying_Fact` AS
SELECT
    `ST_at_PR_isPlaying_ID`,
    `ST_ID_at`,
    `PR_ID_isPlaying`,
    `ST_at_PR_isPlaying_ChangedAt`
FROM
    `ties`.`ST_at_PR_isPlaying_Fact`
WHERE
    `ST_at_PR_isPlaying_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_isPlaying_Meta` AS
SELECT
    `Metadata_ST_at_PR_isPlaying`,
    `ST_at_PR_isPlaying_ID`,
    `ST_at_PR_isPlaying_PositedAt`,
    `ST_at_PR_isPlaying_Who`,
    `ST_at_PR_isPlaying_Confidence`,
    `ST_at_PR_isPlaying_Stance`
FROM
    `ties`.`ST_at_PR_isPlaying_Meta`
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
    a.`ST_at_PR_isPlaying_Who`,
    a.`ST_at_PR_isPlaying_Confidence`,
    a.`ST_at_PR_isPlaying_Stance`
FROM
    `ties`.`ST_at_PR_isPlaying_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_at_PR_isPlaying_ID`,
        `ST_at_PR_isPlaying_Who`,
        max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
        max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
        max_by(`ST_at_PR_isPlaying_Confidence`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Confidence`,
        max_by(`ST_at_PR_isPlaying_Stance`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Stance`
    FROM
        `ties`.`ST_at_PR_isPlaying_Meta`
    WHERE
        `ST_at_PR_isPlaying_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_at_PR_isPlaying_Who` = COALESCE(CAST(@positor AS smallint), `ST_at_PR_isPlaying_Who`)
    GROUP BY
        `ST_at_PR_isPlaying_ID`,
        `ST_at_PR_isPlaying_Who`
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
    a.`ST_at_PR_isPlaying_Who`,
    a.`ST_at_PR_isPlaying_Confidence`,
    a.`ST_at_PR_isPlaying_Stance`
FROM
    `ties`.`ST_at_PR_isPlaying_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_at_PR_isPlaying_ID`,
        `ST_at_PR_isPlaying_Who`,
        max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
        max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
        max_by(`ST_at_PR_isPlaying_Confidence`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Confidence`,
        max_by(`ST_at_PR_isPlaying_Stance`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Stance`
    FROM
        `ties`.`ST_at_PR_isPlaying_Meta`
    WHERE
        `ST_at_PR_isPlaying_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_at_PR_isPlaying_Who` = COALESCE(CAST(@positor AS smallint), `ST_at_PR_isPlaying_Who`)
    GROUP BY
        `ST_at_PR_isPlaying_ID`,
        `ST_at_PR_isPlaying_Who`
) a
ON
    a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
WHERE
    p.`ST_at_PR_isPlaying_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_parent_AC_child_PAT_having_Meta` AS
SELECT
    `Metadata_AC_parent_AC_child_PAT_having`,
    `AC_parent_AC_child_PAT_having_ID`,
    `AC_parent_AC_child_PAT_having_PositedAt`,
    `AC_parent_AC_child_PAT_having_Who`,
    `AC_parent_AC_child_PAT_having_Confidence`,
    `AC_parent_AC_child_PAT_having_Stance`
FROM
    `ties`.`AC_parent_AC_child_PAT_having_Meta`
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
    a.`AC_parent_AC_child_PAT_having_Who`,
    a.`AC_parent_AC_child_PAT_having_Confidence`,
    a.`AC_parent_AC_child_PAT_having_Stance`
FROM
    `ties`.`AC_parent_AC_child_PAT_having_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_parent_AC_child_PAT_having_ID`,
        `AC_parent_AC_child_PAT_having_Who`,
        max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
        max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
        max_by(`AC_parent_AC_child_PAT_having_Confidence`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Confidence`,
        max_by(`AC_parent_AC_child_PAT_having_Stance`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Stance`
    FROM
        `ties`.`AC_parent_AC_child_PAT_having_Meta`
    WHERE
        `AC_parent_AC_child_PAT_having_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_parent_AC_child_PAT_having_Who` = COALESCE(CAST(@positor AS smallint), `AC_parent_AC_child_PAT_having_Who`)
    GROUP BY
        `AC_parent_AC_child_PAT_having_ID`,
        `AC_parent_AC_child_PAT_having_Who`
) a
ON
    a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
;
CREATE OR REPLACE VIEW `ties`.`rPR_content_ST_location_EV_of_Fact` AS
SELECT
    `PR_content_ST_location_EV_of_ID`,
    `PR_ID_content`,
    `ST_ID_location`,
    `EV_ID_of`,
    `PR_content_ST_location_EV_of_ChangedAt`
FROM
    `ties`.`PR_content_ST_location_EV_of_Fact`
WHERE
    `PR_content_ST_location_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fPR_content_ST_location_EV_of_Fact` AS
SELECT
    `PR_content_ST_location_EV_of_ID`,
    `PR_ID_content`,
    `ST_ID_location`,
    `EV_ID_of`,
    `PR_content_ST_location_EV_of_ChangedAt`
FROM
    `ties`.`PR_content_ST_location_EV_of_Fact`
WHERE
    `PR_content_ST_location_EV_of_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rPR_content_ST_location_EV_of_Meta` AS
SELECT
    `Metadata_PR_content_ST_location_EV_of`,
    `PR_content_ST_location_EV_of_ID`,
    `PR_content_ST_location_EV_of_PositedAt`,
    `PR_content_ST_location_EV_of_Who`,
    `PR_content_ST_location_EV_of_Confidence`,
    `PR_content_ST_location_EV_of_Stance`
FROM
    `ties`.`PR_content_ST_location_EV_of_Meta`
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
    a.`PR_content_ST_location_EV_of_Who`,
    a.`PR_content_ST_location_EV_of_Confidence`,
    a.`PR_content_ST_location_EV_of_Stance`
FROM
    `ties`.`PR_content_ST_location_EV_of_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_content_ST_location_EV_of_ID`,
        `PR_content_ST_location_EV_of_Who`,
        max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
        max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
        max_by(`PR_content_ST_location_EV_of_Confidence`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Confidence`,
        max_by(`PR_content_ST_location_EV_of_Stance`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Stance`
    FROM
        `ties`.`PR_content_ST_location_EV_of_Meta`
    WHERE
        `PR_content_ST_location_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_content_ST_location_EV_of_Who` = COALESCE(CAST(@positor AS smallint), `PR_content_ST_location_EV_of_Who`)
    GROUP BY
        `PR_content_ST_location_EV_of_ID`,
        `PR_content_ST_location_EV_of_Who`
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
    a.`PR_content_ST_location_EV_of_Who`,
    a.`PR_content_ST_location_EV_of_Confidence`,
    a.`PR_content_ST_location_EV_of_Stance`
FROM
    `ties`.`PR_content_ST_location_EV_of_Fact` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_content_ST_location_EV_of_ID`,
        `PR_content_ST_location_EV_of_Who`,
        max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
        max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
        max_by(`PR_content_ST_location_EV_of_Confidence`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Confidence`,
        max_by(`PR_content_ST_location_EV_of_Stance`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Stance`
    FROM
        `ties`.`PR_content_ST_location_EV_of_Meta`
    WHERE
        `PR_content_ST_location_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_content_ST_location_EV_of_Who` = COALESCE(CAST(@positor AS smallint), `PR_content_ST_location_EV_of_Who`)
    GROUP BY
        `PR_content_ST_location_EV_of_ID`,
        `PR_content_ST_location_EV_of_Who`
) a
ON
    a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
WHERE
    p.`PR_content_ST_location_EV_of_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
