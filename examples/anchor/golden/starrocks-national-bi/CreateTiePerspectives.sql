-- TIE TEMPORAL PERSPECTIVES ------------------------------------------------------------------------------------------
--
-- Bitemporal tie perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and difference (d), all views.
-- They read the same variables as the anchor perspectives: @changingTimepoint and @positingTimepoint, and @intervalStart
-- and @intervalEnd. Of the posits that are asserted (the latest annex row, up to the positing time, has the reliability
-- 1), a perspective shows for the identifiers of the tie the one with the latest changing time (up to the changing time),
-- and of those at that changing time, the one posited last; a tie without identifiers is one to one, and it shows that
-- for each of its anchors. The difference perspective of a historized tie shows the rows of the latest perspective with
-- a changing time in the interval. A tie perspective is not joined into another view, so the posit is picked with a
-- window here.
--
CREATE OR REPLACE VIEW `ties`.`tAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`AC_partner_AC_with_ONG_currently_ID`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`AC_ID_partner`
            ORDER BY
                x.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                x.`AC_partner_AC_with_ONG_currently_PositedAt` DESC
        ) AS `latestAC_ID_partner`,
        row_number() OVER (
            PARTITION BY x.`AC_ID_with`
            ORDER BY
                x.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                x.`AC_partner_AC_with_ONG_currently_PositedAt` DESC
        ) AS `latestAC_ID_with`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_partner_AC_with_ONG_currently`,
            a.`AC_partner_AC_with_ONG_currently_PositedAt`,
            a.`AC_partner_AC_with_ONG_currently_Reliability`
        FROM
            `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
        JOIN (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Annex`
            WHERE
                `AC_partner_AC_with_ONG_currently_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `AC_partner_AC_with_ONG_currently_ID`
        ) a
        ON
            a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
        WHERE
            a.`AC_partner_AC_with_ONG_currently_Reliability` = 1
        AND
            p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`lAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`AC_partner_AC_with_ONG_currently_ID`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`AC_ID_partner`
            ORDER BY
                x.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                x.`AC_partner_AC_with_ONG_currently_PositedAt` DESC
        ) AS `latestAC_ID_partner`,
        row_number() OVER (
            PARTITION BY x.`AC_ID_with`
            ORDER BY
                x.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                x.`AC_partner_AC_with_ONG_currently_PositedAt` DESC
        ) AS `latestAC_ID_with`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_partner_AC_with_ONG_currently`,
            a.`AC_partner_AC_with_ONG_currently_PositedAt`,
            a.`AC_partner_AC_with_ONG_currently_Reliability`
        FROM
            `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
        JOIN (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Annex`
            GROUP BY
                `AC_partner_AC_with_ONG_currently_ID`
        ) a
        ON
            a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
        WHERE
            a.`AC_partner_AC_with_ONG_currently_Reliability` = 1
    ) x
) t
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`AC_partner_AC_with_ONG_currently_ID`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`AC_ID_partner`
            ORDER BY
                x.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                x.`AC_partner_AC_with_ONG_currently_PositedAt` DESC
        ) AS `latestAC_ID_partner`,
        row_number() OVER (
            PARTITION BY x.`AC_ID_with`
            ORDER BY
                x.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                x.`AC_partner_AC_with_ONG_currently_PositedAt` DESC
        ) AS `latestAC_ID_with`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_partner_AC_with_ONG_currently`,
            a.`AC_partner_AC_with_ONG_currently_PositedAt`,
            a.`AC_partner_AC_with_ONG_currently_Reliability`
        FROM
            `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
        JOIN (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Annex`
            GROUP BY
                `AC_partner_AC_with_ONG_currently_ID`
        ) a
        ON
            a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
        WHERE
            a.`AC_partner_AC_with_ONG_currently_Reliability` = 1
        AND
            p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`AC_partner_AC_with_ONG_currently_ID`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`AC_ID_partner`
            ORDER BY
                x.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                x.`AC_partner_AC_with_ONG_currently_PositedAt` DESC
        ) AS `latestAC_ID_partner`,
        row_number() OVER (
            PARTITION BY x.`AC_ID_with`
            ORDER BY
                x.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                x.`AC_partner_AC_with_ONG_currently_PositedAt` DESC
        ) AS `latestAC_ID_with`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_partner_AC_with_ONG_currently`,
            a.`AC_partner_AC_with_ONG_currently_PositedAt`,
            a.`AC_partner_AC_with_ONG_currently_Reliability`
        FROM
            `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
        JOIN (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Annex`
            GROUP BY
                `AC_partner_AC_with_ONG_currently_ID`
        ) a
        ON
            a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
        WHERE
            a.`AC_partner_AC_with_ONG_currently_Reliability` = 1
        AND
            p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    ) x
) t
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`dAC_partner_AC_with_ONG_currently` AS
SELECT
    l.*
FROM
    `ties`.`lAC_partner_AC_with_ONG_currently` l
WHERE
    l.`AC_partner_AC_with_ONG_currently_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`tAC_subset_PN_of` AS
SELECT
    t.`AC_subset_PN_of_ID`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`AC_ID_subset`
            ORDER BY
                x.`AC_subset_PN_of_PositedAt` DESC
        ) AS `latestAC_ID_subset`,
        row_number() OVER (
            PARTITION BY x.`PN_ID_of`
            ORDER BY
                x.`AC_subset_PN_of_PositedAt` DESC
        ) AS `latestPN_ID_of`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_subset_PN_of`,
            a.`AC_subset_PN_of_PositedAt`,
            a.`AC_subset_PN_of_Reliability`
        FROM
            `ties`.`AC_subset_PN_of_Posit` p
        JOIN (
            SELECT
                `AC_subset_PN_of_ID`,
                max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`
            FROM
                `ties`.`AC_subset_PN_of_Annex`
            WHERE
                `AC_subset_PN_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `AC_subset_PN_of_ID`
        ) a
        ON
            a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        WHERE
            a.`AC_subset_PN_of_Reliability` = 1
    ) x
) t
WHERE
    t.`latestAC_ID_subset` = 1
AND
    t.`latestPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`lAC_subset_PN_of` AS
SELECT
    t.`AC_subset_PN_of_ID`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`AC_ID_subset`
            ORDER BY
                x.`AC_subset_PN_of_PositedAt` DESC
        ) AS `latestAC_ID_subset`,
        row_number() OVER (
            PARTITION BY x.`PN_ID_of`
            ORDER BY
                x.`AC_subset_PN_of_PositedAt` DESC
        ) AS `latestPN_ID_of`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_subset_PN_of`,
            a.`AC_subset_PN_of_PositedAt`,
            a.`AC_subset_PN_of_Reliability`
        FROM
            `ties`.`AC_subset_PN_of_Posit` p
        JOIN (
            SELECT
                `AC_subset_PN_of_ID`,
                max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`
            FROM
                `ties`.`AC_subset_PN_of_Annex`
            GROUP BY
                `AC_subset_PN_of_ID`
        ) a
        ON
            a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        WHERE
            a.`AC_subset_PN_of_Reliability` = 1
    ) x
) t
WHERE
    t.`latestAC_ID_subset` = 1
AND
    t.`latestPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_subset_PN_of` AS
SELECT
    t.`AC_subset_PN_of_ID`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`AC_ID_subset`
            ORDER BY
                x.`AC_subset_PN_of_PositedAt` DESC
        ) AS `latestAC_ID_subset`,
        row_number() OVER (
            PARTITION BY x.`PN_ID_of`
            ORDER BY
                x.`AC_subset_PN_of_PositedAt` DESC
        ) AS `latestPN_ID_of`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_subset_PN_of`,
            a.`AC_subset_PN_of_PositedAt`,
            a.`AC_subset_PN_of_Reliability`
        FROM
            `ties`.`AC_subset_PN_of_Posit` p
        JOIN (
            SELECT
                `AC_subset_PN_of_ID`,
                max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`
            FROM
                `ties`.`AC_subset_PN_of_Annex`
            GROUP BY
                `AC_subset_PN_of_ID`
        ) a
        ON
            a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        WHERE
            a.`AC_subset_PN_of_Reliability` = 1
    ) x
) t
WHERE
    t.`latestAC_ID_subset` = 1
AND
    t.`latestPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_subset_PN_of` AS
SELECT
    t.`AC_subset_PN_of_ID`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`AC_ID_subset`
            ORDER BY
                x.`AC_subset_PN_of_PositedAt` DESC
        ) AS `latestAC_ID_subset`,
        row_number() OVER (
            PARTITION BY x.`PN_ID_of`
            ORDER BY
                x.`AC_subset_PN_of_PositedAt` DESC
        ) AS `latestPN_ID_of`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_subset_PN_of`,
            a.`AC_subset_PN_of_PositedAt`,
            a.`AC_subset_PN_of_Reliability`
        FROM
            `ties`.`AC_subset_PN_of_Posit` p
        JOIN (
            SELECT
                `AC_subset_PN_of_ID`,
                max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`
            FROM
                `ties`.`AC_subset_PN_of_Annex`
            GROUP BY
                `AC_subset_PN_of_ID`
        ) a
        ON
            a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        WHERE
            a.`AC_subset_PN_of_Reliability` = 1
    ) x
) t
WHERE
    t.`latestAC_ID_subset` = 1
AND
    t.`latestPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`tEV_in_AC_rollsattes` AS
SELECT
    t.`EV_in_AC_rollsattes_ID`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_in`,
                x.`AC_ID_rollsattes`
            ORDER BY
                x.`EV_in_AC_rollsattes_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_EV_in_AC_rollsattes`,
            a.`EV_in_AC_rollsattes_PositedAt`,
            a.`EV_in_AC_rollsattes_Reliability`
        FROM
            `ties`.`EV_in_AC_rollsattes_Posit` p
        JOIN (
            SELECT
                `EV_in_AC_rollsattes_ID`,
                max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`
            FROM
                `ties`.`EV_in_AC_rollsattes_Annex`
            WHERE
                `EV_in_AC_rollsattes_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `EV_in_AC_rollsattes_ID`
        ) a
        ON
            a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        WHERE
            a.`EV_in_AC_rollsattes_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`lEV_in_AC_rollsattes` AS
SELECT
    t.`EV_in_AC_rollsattes_ID`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_in`,
                x.`AC_ID_rollsattes`
            ORDER BY
                x.`EV_in_AC_rollsattes_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_EV_in_AC_rollsattes`,
            a.`EV_in_AC_rollsattes_PositedAt`,
            a.`EV_in_AC_rollsattes_Reliability`
        FROM
            `ties`.`EV_in_AC_rollsattes_Posit` p
        JOIN (
            SELECT
                `EV_in_AC_rollsattes_ID`,
                max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`
            FROM
                `ties`.`EV_in_AC_rollsattes_Annex`
            GROUP BY
                `EV_in_AC_rollsattes_ID`
        ) a
        ON
            a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        WHERE
            a.`EV_in_AC_rollsattes_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`pEV_in_AC_rollsattes` AS
SELECT
    t.`EV_in_AC_rollsattes_ID`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_in`,
                x.`AC_ID_rollsattes`
            ORDER BY
                x.`EV_in_AC_rollsattes_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_EV_in_AC_rollsattes`,
            a.`EV_in_AC_rollsattes_PositedAt`,
            a.`EV_in_AC_rollsattes_Reliability`
        FROM
            `ties`.`EV_in_AC_rollsattes_Posit` p
        JOIN (
            SELECT
                `EV_in_AC_rollsattes_ID`,
                max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`
            FROM
                `ties`.`EV_in_AC_rollsattes_Annex`
            GROUP BY
                `EV_in_AC_rollsattes_ID`
        ) a
        ON
            a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        WHERE
            a.`EV_in_AC_rollsattes_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`nEV_in_AC_rollsattes` AS
SELECT
    t.`EV_in_AC_rollsattes_ID`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_in`,
                x.`AC_ID_rollsattes`
            ORDER BY
                x.`EV_in_AC_rollsattes_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_EV_in_AC_rollsattes`,
            a.`EV_in_AC_rollsattes_PositedAt`,
            a.`EV_in_AC_rollsattes_Reliability`
        FROM
            `ties`.`EV_in_AC_rollsattes_Posit` p
        JOIN (
            SELECT
                `EV_in_AC_rollsattes_ID`,
                max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`
            FROM
                `ties`.`EV_in_AC_rollsattes_Annex`
            GROUP BY
                `EV_in_AC_rollsattes_ID`
        ) a
        ON
            a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        WHERE
            a.`EV_in_AC_rollsattes_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`tAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`AC_deltar_PR_in_RAT_fick_ID`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_deltar`,
                x.`PR_ID_in`
            ORDER BY
                x.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                x.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_deltar_PR_in_RAT_fick`,
            a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
            a.`AC_deltar_PR_in_RAT_fick_Reliability`
        FROM
            `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
        JOIN (
            SELECT
                `AC_deltar_PR_in_RAT_fick_ID`,
                max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
            WHERE
                `AC_deltar_PR_in_RAT_fick_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `AC_deltar_PR_in_RAT_fick_ID`
        ) a
        ON
            a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
        WHERE
            a.`AC_deltar_PR_in_RAT_fick_Reliability` = 1
        AND
            p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`lAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`AC_deltar_PR_in_RAT_fick_ID`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_deltar`,
                x.`PR_ID_in`
            ORDER BY
                x.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                x.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_deltar_PR_in_RAT_fick`,
            a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
            a.`AC_deltar_PR_in_RAT_fick_Reliability`
        FROM
            `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
        JOIN (
            SELECT
                `AC_deltar_PR_in_RAT_fick_ID`,
                max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
            GROUP BY
                `AC_deltar_PR_in_RAT_fick_ID`
        ) a
        ON
            a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
        WHERE
            a.`AC_deltar_PR_in_RAT_fick_Reliability` = 1
    ) x
) t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`AC_deltar_PR_in_RAT_fick_ID`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_deltar`,
                x.`PR_ID_in`
            ORDER BY
                x.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                x.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_deltar_PR_in_RAT_fick`,
            a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
            a.`AC_deltar_PR_in_RAT_fick_Reliability`
        FROM
            `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
        JOIN (
            SELECT
                `AC_deltar_PR_in_RAT_fick_ID`,
                max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
            GROUP BY
                `AC_deltar_PR_in_RAT_fick_ID`
        ) a
        ON
            a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
        WHERE
            a.`AC_deltar_PR_in_RAT_fick_Reliability` = 1
        AND
            p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`AC_deltar_PR_in_RAT_fick_ID`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_deltar`,
                x.`PR_ID_in`
            ORDER BY
                x.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                x.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_deltar_PR_in_RAT_fick`,
            a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
            a.`AC_deltar_PR_in_RAT_fick_Reliability`
        FROM
            `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
        JOIN (
            SELECT
                `AC_deltar_PR_in_RAT_fick_ID`,
                max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
            GROUP BY
                `AC_deltar_PR_in_RAT_fick_ID`
        ) a
        ON
            a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
        WHERE
            a.`AC_deltar_PR_in_RAT_fick_Reliability` = 1
        AND
            p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    ) x
) t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`dAC_deltar_PR_in_RAT_fick` AS
SELECT
    l.*
FROM
    `ties`.`lAC_deltar_PR_in_RAT_fick` l
WHERE
    l.`AC_deltar_PR_in_RAT_fick_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`tST_at_PR_spelas` AS
SELECT
    t.`ST_at_PR_spelas_ID`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`ST_ID_at`,
                x.`PR_ID_spelas`
            ORDER BY
                x.`ST_at_PR_spelas_ChangedAt` DESC,
                x.`ST_at_PR_spelas_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_ST_at_PR_spelas`,
            a.`ST_at_PR_spelas_PositedAt`,
            a.`ST_at_PR_spelas_Reliability`
        FROM
            `ties`.`ST_at_PR_spelas_Posit` p
        JOIN (
            SELECT
                `ST_at_PR_spelas_ID`,
                max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`
            FROM
                `ties`.`ST_at_PR_spelas_Annex`
            WHERE
                `ST_at_PR_spelas_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `ST_at_PR_spelas_ID`
        ) a
        ON
            a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
        WHERE
            a.`ST_at_PR_spelas_Reliability` = 1
        AND
            p.`ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`lST_at_PR_spelas` AS
SELECT
    t.`ST_at_PR_spelas_ID`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`ST_ID_at`,
                x.`PR_ID_spelas`
            ORDER BY
                x.`ST_at_PR_spelas_ChangedAt` DESC,
                x.`ST_at_PR_spelas_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_ST_at_PR_spelas`,
            a.`ST_at_PR_spelas_PositedAt`,
            a.`ST_at_PR_spelas_Reliability`
        FROM
            `ties`.`ST_at_PR_spelas_Posit` p
        JOIN (
            SELECT
                `ST_at_PR_spelas_ID`,
                max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`
            FROM
                `ties`.`ST_at_PR_spelas_Annex`
            GROUP BY
                `ST_at_PR_spelas_ID`
        ) a
        ON
            a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
        WHERE
            a.`ST_at_PR_spelas_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`pST_at_PR_spelas` AS
SELECT
    t.`ST_at_PR_spelas_ID`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`ST_ID_at`,
                x.`PR_ID_spelas`
            ORDER BY
                x.`ST_at_PR_spelas_ChangedAt` DESC,
                x.`ST_at_PR_spelas_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_ST_at_PR_spelas`,
            a.`ST_at_PR_spelas_PositedAt`,
            a.`ST_at_PR_spelas_Reliability`
        FROM
            `ties`.`ST_at_PR_spelas_Posit` p
        JOIN (
            SELECT
                `ST_at_PR_spelas_ID`,
                max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`
            FROM
                `ties`.`ST_at_PR_spelas_Annex`
            GROUP BY
                `ST_at_PR_spelas_ID`
        ) a
        ON
            a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
        WHERE
            a.`ST_at_PR_spelas_Reliability` = 1
        AND
            p.`ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`nST_at_PR_spelas` AS
SELECT
    t.`ST_at_PR_spelas_ID`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`ST_ID_at`,
                x.`PR_ID_spelas`
            ORDER BY
                x.`ST_at_PR_spelas_ChangedAt` DESC,
                x.`ST_at_PR_spelas_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_ST_at_PR_spelas`,
            a.`ST_at_PR_spelas_PositedAt`,
            a.`ST_at_PR_spelas_Reliability`
        FROM
            `ties`.`ST_at_PR_spelas_Posit` p
        JOIN (
            SELECT
                `ST_at_PR_spelas_ID`,
                max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`
            FROM
                `ties`.`ST_at_PR_spelas_Annex`
            GROUP BY
                `ST_at_PR_spelas_ID`
        ) a
        ON
            a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
        WHERE
            a.`ST_at_PR_spelas_Reliability` = 1
        AND
            p.`ST_at_PR_spelas_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`dST_at_PR_spelas` AS
SELECT
    l.*
FROM
    `ties`.`lST_at_PR_spelas` l
WHERE
    l.`ST_at_PR_spelas_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `ties`.`tAC_förälder_AC_barn_PAT_har` AS
SELECT
    t.`AC_förälder_AC_barn_PAT_har_ID`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_förälder`,
                x.`AC_ID_barn`,
                x.`PAT_ID_har`
            ORDER BY
                x.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_förälder_AC_barn_PAT_har`,
            a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
            a.`AC_förälder_AC_barn_PAT_har_Reliability`
        FROM
            `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
        JOIN (
            SELECT
                `AC_förälder_AC_barn_PAT_har_ID`,
                max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
            WHERE
                `AC_förälder_AC_barn_PAT_har_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `AC_förälder_AC_barn_PAT_har_ID`
        ) a
        ON
            a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        WHERE
            a.`AC_förälder_AC_barn_PAT_har_Reliability` = 1
    ) x
) t
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`lAC_förälder_AC_barn_PAT_har` AS
SELECT
    t.`AC_förälder_AC_barn_PAT_har_ID`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_förälder`,
                x.`AC_ID_barn`,
                x.`PAT_ID_har`
            ORDER BY
                x.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_förälder_AC_barn_PAT_har`,
            a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
            a.`AC_förälder_AC_barn_PAT_har_Reliability`
        FROM
            `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
        JOIN (
            SELECT
                `AC_förälder_AC_barn_PAT_har_ID`,
                max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
            GROUP BY
                `AC_förälder_AC_barn_PAT_har_ID`
        ) a
        ON
            a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        WHERE
            a.`AC_förälder_AC_barn_PAT_har_Reliability` = 1
    ) x
) t
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_förälder_AC_barn_PAT_har` AS
SELECT
    t.`AC_förälder_AC_barn_PAT_har_ID`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_förälder`,
                x.`AC_ID_barn`,
                x.`PAT_ID_har`
            ORDER BY
                x.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_förälder_AC_barn_PAT_har`,
            a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
            a.`AC_förälder_AC_barn_PAT_har_Reliability`
        FROM
            `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
        JOIN (
            SELECT
                `AC_förälder_AC_barn_PAT_har_ID`,
                max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
            GROUP BY
                `AC_förälder_AC_barn_PAT_har_ID`
        ) a
        ON
            a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        WHERE
            a.`AC_förälder_AC_barn_PAT_har_Reliability` = 1
    ) x
) t
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_förälder_AC_barn_PAT_har` AS
SELECT
    t.`AC_förälder_AC_barn_PAT_har_ID`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_förälder`,
                x.`AC_ID_barn`,
                x.`PAT_ID_har`
            ORDER BY
                x.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_förälder_AC_barn_PAT_har`,
            a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
            a.`AC_förälder_AC_barn_PAT_har_Reliability`
        FROM
            `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
        JOIN (
            SELECT
                `AC_förälder_AC_barn_PAT_har_ID`,
                max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
            GROUP BY
                `AC_förälder_AC_barn_PAT_har_ID`
        ) a
        ON
            a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        WHERE
            a.`AC_förälder_AC_barn_PAT_har_Reliability` = 1
    ) x
) t
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `ties`.`tPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`PR_innehåll_ST_plats_EV_of_ID`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`PR_ID_innehåll`
            ORDER BY
                x.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                x.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC
        ) AS `latestPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY x.`ST_ID_plats`
            ORDER BY
                x.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                x.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC
        ) AS `latestST_ID_plats`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_PR_innehåll_ST_plats_EV_of`,
            a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
            a.`PR_innehåll_ST_plats_EV_of_Reliability`
        FROM
            `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
        JOIN (
            SELECT
                `PR_innehåll_ST_plats_EV_of_ID`,
                max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
            WHERE
                `PR_innehåll_ST_plats_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `PR_innehåll_ST_plats_EV_of_ID`
        ) a
        ON
            a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
        WHERE
            a.`PR_innehåll_ST_plats_EV_of_Reliability` = 1
        AND
            p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
WHERE
    t.`latestPR_ID_innehåll` = 1
AND
    t.`latestST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`lPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`PR_innehåll_ST_plats_EV_of_ID`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`PR_ID_innehåll`
            ORDER BY
                x.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                x.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC
        ) AS `latestPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY x.`ST_ID_plats`
            ORDER BY
                x.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                x.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC
        ) AS `latestST_ID_plats`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_PR_innehåll_ST_plats_EV_of`,
            a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
            a.`PR_innehåll_ST_plats_EV_of_Reliability`
        FROM
            `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
        JOIN (
            SELECT
                `PR_innehåll_ST_plats_EV_of_ID`,
                max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
            GROUP BY
                `PR_innehåll_ST_plats_EV_of_ID`
        ) a
        ON
            a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
        WHERE
            a.`PR_innehåll_ST_plats_EV_of_Reliability` = 1
    ) x
) t
WHERE
    t.`latestPR_ID_innehåll` = 1
AND
    t.`latestST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`pPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`PR_innehåll_ST_plats_EV_of_ID`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`PR_ID_innehåll`
            ORDER BY
                x.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                x.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC
        ) AS `latestPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY x.`ST_ID_plats`
            ORDER BY
                x.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                x.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC
        ) AS `latestST_ID_plats`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_PR_innehåll_ST_plats_EV_of`,
            a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
            a.`PR_innehåll_ST_plats_EV_of_Reliability`
        FROM
            `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
        JOIN (
            SELECT
                `PR_innehåll_ST_plats_EV_of_ID`,
                max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
            GROUP BY
                `PR_innehåll_ST_plats_EV_of_ID`
        ) a
        ON
            a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
        WHERE
            a.`PR_innehåll_ST_plats_EV_of_Reliability` = 1
        AND
            p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
WHERE
    t.`latestPR_ID_innehåll` = 1
AND
    t.`latestST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`nPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`PR_innehåll_ST_plats_EV_of_ID`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY x.`PR_ID_innehåll`
            ORDER BY
                x.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                x.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC
        ) AS `latestPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY x.`ST_ID_plats`
            ORDER BY
                x.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                x.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC
        ) AS `latestST_ID_plats`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_PR_innehåll_ST_plats_EV_of`,
            a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
            a.`PR_innehåll_ST_plats_EV_of_Reliability`
        FROM
            `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
        JOIN (
            SELECT
                `PR_innehåll_ST_plats_EV_of_ID`,
                max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
            GROUP BY
                `PR_innehåll_ST_plats_EV_of_ID`
        ) a
        ON
            a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
        WHERE
            a.`PR_innehåll_ST_plats_EV_of_Reliability` = 1
        AND
            p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    ) x
) t
WHERE
    t.`latestPR_ID_innehåll` = 1
AND
    t.`latestST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`dPR_innehåll_ST_plats_EV_of` AS
SELECT
    l.*
FROM
    `ties`.`lPR_innehåll_ST_plats_EV_of` l
WHERE
    l.`PR_innehåll_ST_plats_EV_of_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
