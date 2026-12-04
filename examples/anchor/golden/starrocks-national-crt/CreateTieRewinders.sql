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
CREATE OR REPLACE VIEW `ties`.`rEV_in_AC_rollsattes_Annex` AS
SELECT
    `Metadata_EV_in_AC_rollsattes`,
    `EV_in_AC_rollsattes_ID`,
    `EV_in_AC_rollsattes_PositedAt`,
    `EV_in_AC_rollsattes_Positor`,
    `EV_in_AC_rollsattes_Reliability`,
    `EV_in_AC_rollsattes_Assertion`
FROM
    `ties`.`EV_in_AC_rollsattes_Annex`
WHERE
    `EV_in_AC_rollsattes_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rEV_in_AC_rollsattes` AS
SELECT
    a.`Metadata_EV_in_AC_rollsattes`,
    p.`EV_in_AC_rollsattes_ID`,
    p.`EV_ID_in`,
    p.`AC_ID_rollsattes`,
    a.`EV_in_AC_rollsattes_PositedAt`,
    a.`EV_in_AC_rollsattes_Positor`,
    a.`EV_in_AC_rollsattes_Reliability`,
    a.`EV_in_AC_rollsattes_Assertion`
FROM
    `ties`.`EV_in_AC_rollsattes_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `EV_in_AC_rollsattes_ID`,
        `EV_in_AC_rollsattes_Positor`,
        max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
        max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
        max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`,
        max_by(`EV_in_AC_rollsattes_Assertion`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Assertion`
    FROM
        `ties`.`EV_in_AC_rollsattes_Annex`
    WHERE
        `EV_in_AC_rollsattes_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `EV_in_AC_rollsattes_Positor` = COALESCE(CAST(@positor AS smallint), `EV_in_AC_rollsattes_Positor`)
    GROUP BY
        `EV_in_AC_rollsattes_ID`,
        `EV_in_AC_rollsattes_Positor`
) a
ON
    a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
;
CREATE OR REPLACE VIEW `ties`.`rAC_deltar_PR_in_RAT_fick_Posit` AS
SELECT
    `AC_deltar_PR_in_RAT_fick_ID`,
    `AC_ID_deltar`,
    `PR_ID_in`,
    `RAT_ID_fick`,
    `AC_deltar_PR_in_RAT_fick_ChangedAt`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit`
WHERE
    `AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_deltar_PR_in_RAT_fick_Posit` AS
SELECT
    `AC_deltar_PR_in_RAT_fick_ID`,
    `AC_ID_deltar`,
    `PR_ID_in`,
    `RAT_ID_fick`,
    `AC_deltar_PR_in_RAT_fick_ChangedAt`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit`
WHERE
    `AC_deltar_PR_in_RAT_fick_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_deltar_PR_in_RAT_fick_Annex` AS
SELECT
    `Metadata_AC_deltar_PR_in_RAT_fick`,
    `AC_deltar_PR_in_RAT_fick_ID`,
    `AC_deltar_PR_in_RAT_fick_PositedAt`,
    `AC_deltar_PR_in_RAT_fick_Positor`,
    `AC_deltar_PR_in_RAT_fick_Reliability`,
    `AC_deltar_PR_in_RAT_fick_Assertion`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
WHERE
    `AC_deltar_PR_in_RAT_fick_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_deltar_PR_in_RAT_fick` AS
SELECT
    a.`Metadata_AC_deltar_PR_in_RAT_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ID`,
    p.`AC_ID_deltar`,
    p.`PR_ID_in`,
    p.`RAT_ID_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    a.`AC_deltar_PR_in_RAT_fick_Positor`,
    a.`AC_deltar_PR_in_RAT_fick_Reliability`,
    a.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_deltar_PR_in_RAT_fick_ID`,
        `AC_deltar_PR_in_RAT_fick_Positor`,
        max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
        max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
        max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
        max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
    WHERE
        `AC_deltar_PR_in_RAT_fick_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_deltar_PR_in_RAT_fick_Positor` = COALESCE(CAST(@positor AS smallint), `AC_deltar_PR_in_RAT_fick_Positor`)
    GROUP BY
        `AC_deltar_PR_in_RAT_fick_ID`,
        `AC_deltar_PR_in_RAT_fick_Positor`
) a
ON
    a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
WHERE
    p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fAC_deltar_PR_in_RAT_fick` AS
SELECT
    a.`Metadata_AC_deltar_PR_in_RAT_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ID`,
    p.`AC_ID_deltar`,
    p.`PR_ID_in`,
    p.`RAT_ID_fick`,
    p.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    a.`AC_deltar_PR_in_RAT_fick_Positor`,
    a.`AC_deltar_PR_in_RAT_fick_Reliability`,
    a.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM
    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_deltar_PR_in_RAT_fick_ID`,
        `AC_deltar_PR_in_RAT_fick_Positor`,
        max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
        max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
        max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
        max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
    WHERE
        `AC_deltar_PR_in_RAT_fick_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_deltar_PR_in_RAT_fick_Positor` = COALESCE(CAST(@positor AS smallint), `AC_deltar_PR_in_RAT_fick_Positor`)
    GROUP BY
        `AC_deltar_PR_in_RAT_fick_ID`,
        `AC_deltar_PR_in_RAT_fick_Positor`
) a
ON
    a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
WHERE
    p.`AC_deltar_PR_in_RAT_fick_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_spelas_Posit` AS
SELECT
    `ST_at_PR_spelas_ID`,
    `ST_ID_at`,
    `PR_ID_spelas`,
    `ST_at_PR_spelas_ChangedAt`
FROM
    `ties`.`ST_at_PR_spelas_Posit`
WHERE
    `ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fST_at_PR_spelas_Posit` AS
SELECT
    `ST_at_PR_spelas_ID`,
    `ST_ID_at`,
    `PR_ID_spelas`,
    `ST_at_PR_spelas_ChangedAt`
FROM
    `ties`.`ST_at_PR_spelas_Posit`
WHERE
    `ST_at_PR_spelas_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_spelas_Annex` AS
SELECT
    `Metadata_ST_at_PR_spelas`,
    `ST_at_PR_spelas_ID`,
    `ST_at_PR_spelas_PositedAt`,
    `ST_at_PR_spelas_Positor`,
    `ST_at_PR_spelas_Reliability`,
    `ST_at_PR_spelas_Assertion`
FROM
    `ties`.`ST_at_PR_spelas_Annex`
WHERE
    `ST_at_PR_spelas_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rST_at_PR_spelas` AS
SELECT
    a.`Metadata_ST_at_PR_spelas`,
    p.`ST_at_PR_spelas_ID`,
    p.`ST_ID_at`,
    p.`PR_ID_spelas`,
    p.`ST_at_PR_spelas_ChangedAt`,
    a.`ST_at_PR_spelas_PositedAt`,
    a.`ST_at_PR_spelas_Positor`,
    a.`ST_at_PR_spelas_Reliability`,
    a.`ST_at_PR_spelas_Assertion`
FROM
    `ties`.`ST_at_PR_spelas_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_at_PR_spelas_ID`,
        `ST_at_PR_spelas_Positor`,
        max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
        max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
        max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
        max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
    FROM
        `ties`.`ST_at_PR_spelas_Annex`
    WHERE
        `ST_at_PR_spelas_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_at_PR_spelas_Positor` = COALESCE(CAST(@positor AS smallint), `ST_at_PR_spelas_Positor`)
    GROUP BY
        `ST_at_PR_spelas_ID`,
        `ST_at_PR_spelas_Positor`
) a
ON
    a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
WHERE
    p.`ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fST_at_PR_spelas` AS
SELECT
    a.`Metadata_ST_at_PR_spelas`,
    p.`ST_at_PR_spelas_ID`,
    p.`ST_ID_at`,
    p.`PR_ID_spelas`,
    p.`ST_at_PR_spelas_ChangedAt`,
    a.`ST_at_PR_spelas_PositedAt`,
    a.`ST_at_PR_spelas_Positor`,
    a.`ST_at_PR_spelas_Reliability`,
    a.`ST_at_PR_spelas_Assertion`
FROM
    `ties`.`ST_at_PR_spelas_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `ST_at_PR_spelas_ID`,
        `ST_at_PR_spelas_Positor`,
        max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
        max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
        max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
        max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
    FROM
        `ties`.`ST_at_PR_spelas_Annex`
    WHERE
        `ST_at_PR_spelas_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `ST_at_PR_spelas_Positor` = COALESCE(CAST(@positor AS smallint), `ST_at_PR_spelas_Positor`)
    GROUP BY
        `ST_at_PR_spelas_ID`,
        `ST_at_PR_spelas_Positor`
) a
ON
    a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
WHERE
    p.`ST_at_PR_spelas_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_förälder_AC_barn_PAT_har_Annex` AS
SELECT
    `Metadata_AC_förälder_AC_barn_PAT_har`,
    `AC_förälder_AC_barn_PAT_har_ID`,
    `AC_förälder_AC_barn_PAT_har_PositedAt`,
    `AC_förälder_AC_barn_PAT_har_Positor`,
    `AC_förälder_AC_barn_PAT_har_Reliability`,
    `AC_förälder_AC_barn_PAT_har_Assertion`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
WHERE
    `AC_förälder_AC_barn_PAT_har_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rAC_förälder_AC_barn_PAT_har` AS
SELECT
    a.`Metadata_AC_förälder_AC_barn_PAT_har`,
    p.`AC_förälder_AC_barn_PAT_har_ID`,
    p.`AC_ID_förälder`,
    p.`AC_ID_barn`,
    p.`PAT_ID_har`,
    a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    a.`AC_förälder_AC_barn_PAT_har_Positor`,
    a.`AC_förälder_AC_barn_PAT_har_Reliability`,
    a.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM
    `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `AC_förälder_AC_barn_PAT_har_ID`,
        `AC_förälder_AC_barn_PAT_har_Positor`,
        max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
        max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
        max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`,
        max_by(`AC_förälder_AC_barn_PAT_har_Assertion`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Assertion`
    FROM
        `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
    WHERE
        `AC_förälder_AC_barn_PAT_har_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `AC_förälder_AC_barn_PAT_har_Positor` = COALESCE(CAST(@positor AS smallint), `AC_förälder_AC_barn_PAT_har_Positor`)
    GROUP BY
        `AC_förälder_AC_barn_PAT_har_ID`,
        `AC_förälder_AC_barn_PAT_har_Positor`
) a
ON
    a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
;
CREATE OR REPLACE VIEW `ties`.`rPR_innehåll_ST_plats_EV_of_Posit` AS
SELECT
    `PR_innehåll_ST_plats_EV_of_ID`,
    `PR_ID_innehåll`,
    `ST_ID_plats`,
    `EV_ID_of`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
WHERE
    `PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fPR_innehåll_ST_plats_EV_of_Posit` AS
SELECT
    `PR_innehåll_ST_plats_EV_of_ID`,
    `PR_ID_innehåll`,
    `ST_ID_plats`,
    `EV_ID_of`,
    `PR_innehåll_ST_plats_EV_of_ChangedAt`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit`
WHERE
    `PR_innehåll_ST_plats_EV_of_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rPR_innehåll_ST_plats_EV_of_Annex` AS
SELECT
    `Metadata_PR_innehåll_ST_plats_EV_of`,
    `PR_innehåll_ST_plats_EV_of_ID`,
    `PR_innehåll_ST_plats_EV_of_PositedAt`,
    `PR_innehåll_ST_plats_EV_of_Positor`,
    `PR_innehåll_ST_plats_EV_of_Reliability`,
    `PR_innehåll_ST_plats_EV_of_Assertion`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
WHERE
    `PR_innehåll_ST_plats_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`rPR_innehåll_ST_plats_EV_of` AS
SELECT
    a.`Metadata_PR_innehåll_ST_plats_EV_of`,
    p.`PR_innehåll_ST_plats_EV_of_ID`,
    p.`PR_ID_innehåll`,
    p.`ST_ID_plats`,
    p.`EV_ID_of`,
    p.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    a.`PR_innehåll_ST_plats_EV_of_Positor`,
    a.`PR_innehåll_ST_plats_EV_of_Reliability`,
    a.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_innehåll_ST_plats_EV_of_ID`,
        `PR_innehåll_ST_plats_EV_of_Positor`,
        max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
        max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
        max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
        max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
    WHERE
        `PR_innehåll_ST_plats_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_innehåll_ST_plats_EV_of_Positor` = COALESCE(CAST(@positor AS smallint), `PR_innehåll_ST_plats_EV_of_Positor`)
    GROUP BY
        `PR_innehåll_ST_plats_EV_of_ID`,
        `PR_innehåll_ST_plats_EV_of_Positor`
) a
ON
    a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
WHERE
    p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`fPR_innehåll_ST_plats_EV_of` AS
SELECT
    a.`Metadata_PR_innehåll_ST_plats_EV_of`,
    p.`PR_innehåll_ST_plats_EV_of_ID`,
    p.`PR_ID_innehåll`,
    p.`ST_ID_plats`,
    p.`EV_ID_of`,
    p.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    a.`PR_innehåll_ST_plats_EV_of_Positor`,
    a.`PR_innehåll_ST_plats_EV_of_Reliability`,
    a.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM
    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
JOIN (
    -- the latest annex row of each posit and positor up to the positing time
    SELECT
        `PR_innehåll_ST_plats_EV_of_ID`,
        `PR_innehåll_ST_plats_EV_of_Positor`,
        max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
        max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
        max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
        max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
    WHERE
        `PR_innehåll_ST_plats_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
    AND
        `PR_innehåll_ST_plats_EV_of_Positor` = COALESCE(CAST(@positor AS smallint), `PR_innehåll_ST_plats_EV_of_Positor`)
    GROUP BY
        `PR_innehåll_ST_plats_EV_of_ID`,
        `PR_innehåll_ST_plats_EV_of_Positor`
) a
ON
    a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
WHERE
    p.`PR_innehåll_ST_plats_EV_of_ChangedAt` > CAST(@changingTimepoint AS datetime)
;
