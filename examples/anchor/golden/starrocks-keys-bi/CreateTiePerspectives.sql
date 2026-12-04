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
CREATE OR REPLACE VIEW `public`.`tAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`AC_partner_AC_with_ONG_currently_ID`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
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
            `public`.`AC_partner_AC_with_ONG_currently_Posit` p
        JOIN (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`
            FROM
                `public`.`AC_partner_AC_with_ONG_currently_Annex`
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
    `public`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `public`.`lAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`AC_partner_AC_with_ONG_currently_ID`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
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
            `public`.`AC_partner_AC_with_ONG_currently_Posit` p
        JOIN (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`
            FROM
                `public`.`AC_partner_AC_with_ONG_currently_Annex`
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
    `public`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `public`.`pAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`AC_partner_AC_with_ONG_currently_ID`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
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
            `public`.`AC_partner_AC_with_ONG_currently_Posit` p
        JOIN (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`
            FROM
                `public`.`AC_partner_AC_with_ONG_currently_Annex`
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
    `public`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `public`.`nAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`AC_partner_AC_with_ONG_currently_ID`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Ongoing` AS `currently_ONG_Ongoing`,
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
            `public`.`AC_partner_AC_with_ONG_currently_Posit` p
        JOIN (
            SELECT
                `AC_partner_AC_with_ONG_currently_ID`,
                max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`
            FROM
                `public`.`AC_partner_AC_with_ONG_currently_Annex`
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
    `public`.`ONG_Ongoing` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`latestAC_ID_partner` = 1
AND
    t.`latestAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `public`.`dAC_partner_AC_with_ONG_currently` AS
SELECT
    l.*
FROM
    `public`.`lAC_partner_AC_with_ONG_currently` l
WHERE
    l.`AC_partner_AC_with_ONG_currently_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `public`.`tAC_subset_PN_of` AS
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
            `public`.`AC_subset_PN_of_Posit` p
        JOIN (
            SELECT
                `AC_subset_PN_of_ID`,
                max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`
            FROM
                `public`.`AC_subset_PN_of_Annex`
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
CREATE OR REPLACE VIEW `public`.`lAC_subset_PN_of` AS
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
            `public`.`AC_subset_PN_of_Posit` p
        JOIN (
            SELECT
                `AC_subset_PN_of_ID`,
                max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`
            FROM
                `public`.`AC_subset_PN_of_Annex`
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
CREATE OR REPLACE VIEW `public`.`pAC_subset_PN_of` AS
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
            `public`.`AC_subset_PN_of_Posit` p
        JOIN (
            SELECT
                `AC_subset_PN_of_ID`,
                max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`
            FROM
                `public`.`AC_subset_PN_of_Annex`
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
CREATE OR REPLACE VIEW `public`.`nAC_subset_PN_of` AS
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
            `public`.`AC_subset_PN_of_Posit` p
        JOIN (
            SELECT
                `AC_subset_PN_of_ID`,
                max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`
            FROM
                `public`.`AC_subset_PN_of_Annex`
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
CREATE OR REPLACE VIEW `public`.`tEV_in_AC_wasCast` AS
SELECT
    t.`EV_in_AC_wasCast_ID`,
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_in_AC_wasCast_PositedAt`,
    t.`EV_in_AC_wasCast_Reliability`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_in`,
                x.`AC_ID_wasCast`
            ORDER BY
                x.`EV_in_AC_wasCast_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_EV_in_AC_wasCast`,
            a.`EV_in_AC_wasCast_PositedAt`,
            a.`EV_in_AC_wasCast_Reliability`
        FROM
            `public`.`EV_in_AC_wasCast_Posit` p
        JOIN (
            SELECT
                `EV_in_AC_wasCast_ID`,
                max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
                max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
                max_by(`EV_in_AC_wasCast_Reliability`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Reliability`
            FROM
                `public`.`EV_in_AC_wasCast_Annex`
            WHERE
                `EV_in_AC_wasCast_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `EV_in_AC_wasCast_ID`
        ) a
        ON
            a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
        WHERE
            a.`EV_in_AC_wasCast_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`lEV_in_AC_wasCast` AS
SELECT
    t.`EV_in_AC_wasCast_ID`,
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_in_AC_wasCast_PositedAt`,
    t.`EV_in_AC_wasCast_Reliability`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_in`,
                x.`AC_ID_wasCast`
            ORDER BY
                x.`EV_in_AC_wasCast_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_EV_in_AC_wasCast`,
            a.`EV_in_AC_wasCast_PositedAt`,
            a.`EV_in_AC_wasCast_Reliability`
        FROM
            `public`.`EV_in_AC_wasCast_Posit` p
        JOIN (
            SELECT
                `EV_in_AC_wasCast_ID`,
                max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
                max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
                max_by(`EV_in_AC_wasCast_Reliability`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Reliability`
            FROM
                `public`.`EV_in_AC_wasCast_Annex`
            GROUP BY
                `EV_in_AC_wasCast_ID`
        ) a
        ON
            a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
        WHERE
            a.`EV_in_AC_wasCast_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`pEV_in_AC_wasCast` AS
SELECT
    t.`EV_in_AC_wasCast_ID`,
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_in_AC_wasCast_PositedAt`,
    t.`EV_in_AC_wasCast_Reliability`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_in`,
                x.`AC_ID_wasCast`
            ORDER BY
                x.`EV_in_AC_wasCast_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_EV_in_AC_wasCast`,
            a.`EV_in_AC_wasCast_PositedAt`,
            a.`EV_in_AC_wasCast_Reliability`
        FROM
            `public`.`EV_in_AC_wasCast_Posit` p
        JOIN (
            SELECT
                `EV_in_AC_wasCast_ID`,
                max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
                max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
                max_by(`EV_in_AC_wasCast_Reliability`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Reliability`
            FROM
                `public`.`EV_in_AC_wasCast_Annex`
            GROUP BY
                `EV_in_AC_wasCast_ID`
        ) a
        ON
            a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
        WHERE
            a.`EV_in_AC_wasCast_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`nEV_in_AC_wasCast` AS
SELECT
    t.`EV_in_AC_wasCast_ID`,
    t.`Metadata_EV_in_AC_wasCast`,
    t.`EV_in_AC_wasCast_PositedAt`,
    t.`EV_in_AC_wasCast_Reliability`,
    t.`EV_ID_in`,
    t.`AC_ID_wasCast`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_in`,
                x.`AC_ID_wasCast`
            ORDER BY
                x.`EV_in_AC_wasCast_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_EV_in_AC_wasCast`,
            a.`EV_in_AC_wasCast_PositedAt`,
            a.`EV_in_AC_wasCast_Reliability`
        FROM
            `public`.`EV_in_AC_wasCast_Posit` p
        JOIN (
            SELECT
                `EV_in_AC_wasCast_ID`,
                max(`EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_PositedAt`,
                max_by(`Metadata_EV_in_AC_wasCast`, `EV_in_AC_wasCast_PositedAt`) AS `Metadata_EV_in_AC_wasCast`,
                max_by(`EV_in_AC_wasCast_Reliability`, `EV_in_AC_wasCast_PositedAt`) AS `EV_in_AC_wasCast_Reliability`
            FROM
                `public`.`EV_in_AC_wasCast_Annex`
            GROUP BY
                `EV_in_AC_wasCast_ID`
        ) a
        ON
            a.`EV_in_AC_wasCast_ID` = p.`EV_in_AC_wasCast_ID`
        WHERE
            a.`EV_in_AC_wasCast_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`tAC_part_PR_in_RAT_got` AS
SELECT
    t.`AC_part_PR_in_RAT_got_ID`,
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_part_PR_in_RAT_got_PositedAt`,
    t.`AC_part_PR_in_RAT_got_Reliability`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_part`,
                x.`PR_ID_in`
            ORDER BY
                x.`AC_part_PR_in_RAT_got_ChangedAt` DESC,
                x.`AC_part_PR_in_RAT_got_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_part_PR_in_RAT_got`,
            a.`AC_part_PR_in_RAT_got_PositedAt`,
            a.`AC_part_PR_in_RAT_got_Reliability`
        FROM
            `public`.`AC_part_PR_in_RAT_got_Posit` p
        JOIN (
            SELECT
                `AC_part_PR_in_RAT_got_ID`,
                max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
                max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
                max_by(`AC_part_PR_in_RAT_got_Reliability`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Reliability`
            FROM
                `public`.`AC_part_PR_in_RAT_got_Annex`
            WHERE
                `AC_part_PR_in_RAT_got_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `AC_part_PR_in_RAT_got_ID`
        ) a
        ON
            a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
        WHERE
            a.`AC_part_PR_in_RAT_got_Reliability` = 1
        AND
            p.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
LEFT JOIN
    `public`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`lAC_part_PR_in_RAT_got` AS
SELECT
    t.`AC_part_PR_in_RAT_got_ID`,
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_part_PR_in_RAT_got_PositedAt`,
    t.`AC_part_PR_in_RAT_got_Reliability`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_part`,
                x.`PR_ID_in`
            ORDER BY
                x.`AC_part_PR_in_RAT_got_ChangedAt` DESC,
                x.`AC_part_PR_in_RAT_got_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_part_PR_in_RAT_got`,
            a.`AC_part_PR_in_RAT_got_PositedAt`,
            a.`AC_part_PR_in_RAT_got_Reliability`
        FROM
            `public`.`AC_part_PR_in_RAT_got_Posit` p
        JOIN (
            SELECT
                `AC_part_PR_in_RAT_got_ID`,
                max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
                max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
                max_by(`AC_part_PR_in_RAT_got_Reliability`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Reliability`
            FROM
                `public`.`AC_part_PR_in_RAT_got_Annex`
            GROUP BY
                `AC_part_PR_in_RAT_got_ID`
        ) a
        ON
            a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
        WHERE
            a.`AC_part_PR_in_RAT_got_Reliability` = 1
    ) x
) t
LEFT JOIN
    `public`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`pAC_part_PR_in_RAT_got` AS
SELECT
    t.`AC_part_PR_in_RAT_got_ID`,
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_part_PR_in_RAT_got_PositedAt`,
    t.`AC_part_PR_in_RAT_got_Reliability`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_part`,
                x.`PR_ID_in`
            ORDER BY
                x.`AC_part_PR_in_RAT_got_ChangedAt` DESC,
                x.`AC_part_PR_in_RAT_got_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_part_PR_in_RAT_got`,
            a.`AC_part_PR_in_RAT_got_PositedAt`,
            a.`AC_part_PR_in_RAT_got_Reliability`
        FROM
            `public`.`AC_part_PR_in_RAT_got_Posit` p
        JOIN (
            SELECT
                `AC_part_PR_in_RAT_got_ID`,
                max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
                max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
                max_by(`AC_part_PR_in_RAT_got_Reliability`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Reliability`
            FROM
                `public`.`AC_part_PR_in_RAT_got_Annex`
            GROUP BY
                `AC_part_PR_in_RAT_got_ID`
        ) a
        ON
            a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
        WHERE
            a.`AC_part_PR_in_RAT_got_Reliability` = 1
        AND
            p.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
LEFT JOIN
    `public`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`nAC_part_PR_in_RAT_got` AS
SELECT
    t.`AC_part_PR_in_RAT_got_ID`,
    t.`Metadata_AC_part_PR_in_RAT_got`,
    t.`AC_part_PR_in_RAT_got_ChangedAt`,
    t.`AC_part_PR_in_RAT_got_PositedAt`,
    t.`AC_part_PR_in_RAT_got_Reliability`,
    t.`AC_ID_part`,
    t.`PR_ID_in`,
    `kRAT_got`.`RAT_Rating` AS `got_RAT_Rating`,
    `kRAT_got`.`Metadata_RAT` AS `got_Metadata_RAT`,
    t.`RAT_ID_got`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_part`,
                x.`PR_ID_in`
            ORDER BY
                x.`AC_part_PR_in_RAT_got_ChangedAt` DESC,
                x.`AC_part_PR_in_RAT_got_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_part_PR_in_RAT_got`,
            a.`AC_part_PR_in_RAT_got_PositedAt`,
            a.`AC_part_PR_in_RAT_got_Reliability`
        FROM
            `public`.`AC_part_PR_in_RAT_got_Posit` p
        JOIN (
            SELECT
                `AC_part_PR_in_RAT_got_ID`,
                max(`AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_PositedAt`,
                max_by(`Metadata_AC_part_PR_in_RAT_got`, `AC_part_PR_in_RAT_got_PositedAt`) AS `Metadata_AC_part_PR_in_RAT_got`,
                max_by(`AC_part_PR_in_RAT_got_Reliability`, `AC_part_PR_in_RAT_got_PositedAt`) AS `AC_part_PR_in_RAT_got_Reliability`
            FROM
                `public`.`AC_part_PR_in_RAT_got_Annex`
            GROUP BY
                `AC_part_PR_in_RAT_got_ID`
        ) a
        ON
            a.`AC_part_PR_in_RAT_got_ID` = p.`AC_part_PR_in_RAT_got_ID`
        WHERE
            a.`AC_part_PR_in_RAT_got_Reliability` = 1
        AND
            p.`AC_part_PR_in_RAT_got_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    ) x
) t
LEFT JOIN
    `public`.`RAT_Rating` `kRAT_got`
ON
    `kRAT_got`.`RAT_ID` = t.`RAT_ID_got`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`dAC_part_PR_in_RAT_got` AS
SELECT
    l.*
FROM
    `public`.`lAC_part_PR_in_RAT_got` l
WHERE
    l.`AC_part_PR_in_RAT_got_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `public`.`tST_at_PR_isPlaying` AS
SELECT
    t.`ST_at_PR_isPlaying_ID`,
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_at_PR_isPlaying_PositedAt`,
    t.`ST_at_PR_isPlaying_Reliability`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`ST_ID_at`,
                x.`PR_ID_isPlaying`
            ORDER BY
                x.`ST_at_PR_isPlaying_ChangedAt` DESC,
                x.`ST_at_PR_isPlaying_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_ST_at_PR_isPlaying`,
            a.`ST_at_PR_isPlaying_PositedAt`,
            a.`ST_at_PR_isPlaying_Reliability`
        FROM
            `public`.`ST_at_PR_isPlaying_Posit` p
        JOIN (
            SELECT
                `ST_at_PR_isPlaying_ID`,
                max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
                max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
                max_by(`ST_at_PR_isPlaying_Reliability`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Reliability`
            FROM
                `public`.`ST_at_PR_isPlaying_Annex`
            WHERE
                `ST_at_PR_isPlaying_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `ST_at_PR_isPlaying_ID`
        ) a
        ON
            a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
        WHERE
            a.`ST_at_PR_isPlaying_Reliability` = 1
        AND
            p.`ST_at_PR_isPlaying_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`lST_at_PR_isPlaying` AS
SELECT
    t.`ST_at_PR_isPlaying_ID`,
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_at_PR_isPlaying_PositedAt`,
    t.`ST_at_PR_isPlaying_Reliability`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`ST_ID_at`,
                x.`PR_ID_isPlaying`
            ORDER BY
                x.`ST_at_PR_isPlaying_ChangedAt` DESC,
                x.`ST_at_PR_isPlaying_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_ST_at_PR_isPlaying`,
            a.`ST_at_PR_isPlaying_PositedAt`,
            a.`ST_at_PR_isPlaying_Reliability`
        FROM
            `public`.`ST_at_PR_isPlaying_Posit` p
        JOIN (
            SELECT
                `ST_at_PR_isPlaying_ID`,
                max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
                max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
                max_by(`ST_at_PR_isPlaying_Reliability`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Reliability`
            FROM
                `public`.`ST_at_PR_isPlaying_Annex`
            GROUP BY
                `ST_at_PR_isPlaying_ID`
        ) a
        ON
            a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
        WHERE
            a.`ST_at_PR_isPlaying_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`pST_at_PR_isPlaying` AS
SELECT
    t.`ST_at_PR_isPlaying_ID`,
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_at_PR_isPlaying_PositedAt`,
    t.`ST_at_PR_isPlaying_Reliability`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`ST_ID_at`,
                x.`PR_ID_isPlaying`
            ORDER BY
                x.`ST_at_PR_isPlaying_ChangedAt` DESC,
                x.`ST_at_PR_isPlaying_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_ST_at_PR_isPlaying`,
            a.`ST_at_PR_isPlaying_PositedAt`,
            a.`ST_at_PR_isPlaying_Reliability`
        FROM
            `public`.`ST_at_PR_isPlaying_Posit` p
        JOIN (
            SELECT
                `ST_at_PR_isPlaying_ID`,
                max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
                max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
                max_by(`ST_at_PR_isPlaying_Reliability`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Reliability`
            FROM
                `public`.`ST_at_PR_isPlaying_Annex`
            GROUP BY
                `ST_at_PR_isPlaying_ID`
        ) a
        ON
            a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
        WHERE
            a.`ST_at_PR_isPlaying_Reliability` = 1
        AND
            p.`ST_at_PR_isPlaying_ChangedAt` <= CAST(@changingTimepoint AS datetime)
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`nST_at_PR_isPlaying` AS
SELECT
    t.`ST_at_PR_isPlaying_ID`,
    t.`Metadata_ST_at_PR_isPlaying`,
    t.`ST_at_PR_isPlaying_ChangedAt`,
    t.`ST_at_PR_isPlaying_PositedAt`,
    t.`ST_at_PR_isPlaying_Reliability`,
    t.`ST_ID_at`,
    t.`PR_ID_isPlaying`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`ST_ID_at`,
                x.`PR_ID_isPlaying`
            ORDER BY
                x.`ST_at_PR_isPlaying_ChangedAt` DESC,
                x.`ST_at_PR_isPlaying_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_ST_at_PR_isPlaying`,
            a.`ST_at_PR_isPlaying_PositedAt`,
            a.`ST_at_PR_isPlaying_Reliability`
        FROM
            `public`.`ST_at_PR_isPlaying_Posit` p
        JOIN (
            SELECT
                `ST_at_PR_isPlaying_ID`,
                max(`ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_PositedAt`,
                max_by(`Metadata_ST_at_PR_isPlaying`, `ST_at_PR_isPlaying_PositedAt`) AS `Metadata_ST_at_PR_isPlaying`,
                max_by(`ST_at_PR_isPlaying_Reliability`, `ST_at_PR_isPlaying_PositedAt`) AS `ST_at_PR_isPlaying_Reliability`
            FROM
                `public`.`ST_at_PR_isPlaying_Annex`
            GROUP BY
                `ST_at_PR_isPlaying_ID`
        ) a
        ON
            a.`ST_at_PR_isPlaying_ID` = p.`ST_at_PR_isPlaying_ID`
        WHERE
            a.`ST_at_PR_isPlaying_Reliability` = 1
        AND
            p.`ST_at_PR_isPlaying_ChangedAt` <= CAST(utc_timestamp() AS datetime)
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`dST_at_PR_isPlaying` AS
SELECT
    l.*
FROM
    `public`.`lST_at_PR_isPlaying` l
WHERE
    l.`ST_at_PR_isPlaying_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
;
CREATE OR REPLACE VIEW `public`.`tAC_parent_AC_child_PAT_having` AS
SELECT
    t.`AC_parent_AC_child_PAT_having_ID`,
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_parent_AC_child_PAT_having_PositedAt`,
    t.`AC_parent_AC_child_PAT_having_Reliability`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_parent`,
                x.`AC_ID_child`,
                x.`PAT_ID_having`
            ORDER BY
                x.`AC_parent_AC_child_PAT_having_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_parent_AC_child_PAT_having`,
            a.`AC_parent_AC_child_PAT_having_PositedAt`,
            a.`AC_parent_AC_child_PAT_having_Reliability`
        FROM
            `public`.`AC_parent_AC_child_PAT_having_Posit` p
        JOIN (
            SELECT
                `AC_parent_AC_child_PAT_having_ID`,
                max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
                max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
                max_by(`AC_parent_AC_child_PAT_having_Reliability`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Reliability`
            FROM
                `public`.`AC_parent_AC_child_PAT_having_Annex`
            WHERE
                `AC_parent_AC_child_PAT_having_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `AC_parent_AC_child_PAT_having_ID`
        ) a
        ON
            a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
        WHERE
            a.`AC_parent_AC_child_PAT_having_Reliability` = 1
    ) x
) t
LEFT JOIN
    `public`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`lAC_parent_AC_child_PAT_having` AS
SELECT
    t.`AC_parent_AC_child_PAT_having_ID`,
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_parent_AC_child_PAT_having_PositedAt`,
    t.`AC_parent_AC_child_PAT_having_Reliability`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_parent`,
                x.`AC_ID_child`,
                x.`PAT_ID_having`
            ORDER BY
                x.`AC_parent_AC_child_PAT_having_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_parent_AC_child_PAT_having`,
            a.`AC_parent_AC_child_PAT_having_PositedAt`,
            a.`AC_parent_AC_child_PAT_having_Reliability`
        FROM
            `public`.`AC_parent_AC_child_PAT_having_Posit` p
        JOIN (
            SELECT
                `AC_parent_AC_child_PAT_having_ID`,
                max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
                max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
                max_by(`AC_parent_AC_child_PAT_having_Reliability`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Reliability`
            FROM
                `public`.`AC_parent_AC_child_PAT_having_Annex`
            GROUP BY
                `AC_parent_AC_child_PAT_having_ID`
        ) a
        ON
            a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
        WHERE
            a.`AC_parent_AC_child_PAT_having_Reliability` = 1
    ) x
) t
LEFT JOIN
    `public`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`pAC_parent_AC_child_PAT_having` AS
SELECT
    t.`AC_parent_AC_child_PAT_having_ID`,
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_parent_AC_child_PAT_having_PositedAt`,
    t.`AC_parent_AC_child_PAT_having_Reliability`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_parent`,
                x.`AC_ID_child`,
                x.`PAT_ID_having`
            ORDER BY
                x.`AC_parent_AC_child_PAT_having_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_parent_AC_child_PAT_having`,
            a.`AC_parent_AC_child_PAT_having_PositedAt`,
            a.`AC_parent_AC_child_PAT_having_Reliability`
        FROM
            `public`.`AC_parent_AC_child_PAT_having_Posit` p
        JOIN (
            SELECT
                `AC_parent_AC_child_PAT_having_ID`,
                max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
                max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
                max_by(`AC_parent_AC_child_PAT_having_Reliability`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Reliability`
            FROM
                `public`.`AC_parent_AC_child_PAT_having_Annex`
            GROUP BY
                `AC_parent_AC_child_PAT_having_ID`
        ) a
        ON
            a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
        WHERE
            a.`AC_parent_AC_child_PAT_having_Reliability` = 1
    ) x
) t
LEFT JOIN
    `public`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`nAC_parent_AC_child_PAT_having` AS
SELECT
    t.`AC_parent_AC_child_PAT_having_ID`,
    t.`Metadata_AC_parent_AC_child_PAT_having`,
    t.`AC_parent_AC_child_PAT_having_PositedAt`,
    t.`AC_parent_AC_child_PAT_having_Reliability`,
    t.`AC_ID_parent`,
    t.`AC_ID_child`,
    `kPAT_having`.`PAT_ParentalType` AS `having_PAT_ParentalType`,
    `kPAT_having`.`Metadata_PAT` AS `having_Metadata_PAT`,
    t.`PAT_ID_having`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`AC_ID_parent`,
                x.`AC_ID_child`,
                x.`PAT_ID_having`
            ORDER BY
                x.`AC_parent_AC_child_PAT_having_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_AC_parent_AC_child_PAT_having`,
            a.`AC_parent_AC_child_PAT_having_PositedAt`,
            a.`AC_parent_AC_child_PAT_having_Reliability`
        FROM
            `public`.`AC_parent_AC_child_PAT_having_Posit` p
        JOIN (
            SELECT
                `AC_parent_AC_child_PAT_having_ID`,
                max(`AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_PositedAt`,
                max_by(`Metadata_AC_parent_AC_child_PAT_having`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `Metadata_AC_parent_AC_child_PAT_having`,
                max_by(`AC_parent_AC_child_PAT_having_Reliability`, `AC_parent_AC_child_PAT_having_PositedAt`) AS `AC_parent_AC_child_PAT_having_Reliability`
            FROM
                `public`.`AC_parent_AC_child_PAT_having_Annex`
            GROUP BY
                `AC_parent_AC_child_PAT_having_ID`
        ) a
        ON
            a.`AC_parent_AC_child_PAT_having_ID` = p.`AC_parent_AC_child_PAT_having_ID`
        WHERE
            a.`AC_parent_AC_child_PAT_having_Reliability` = 1
    ) x
) t
LEFT JOIN
    `public`.`PAT_ParentalType` `kPAT_having`
ON
    `kPAT_having`.`PAT_ID` = t.`PAT_ID_having`
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`tPR_content_ST_location_EV_of` AS
SELECT
    t.`PR_content_ST_location_EV_of_ID`,
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_content_ST_location_EV_of_PositedAt`,
    t.`PR_content_ST_location_EV_of_Reliability`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_of`
            ORDER BY
                x.`PR_content_ST_location_EV_of_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_PR_content_ST_location_EV_of`,
            a.`PR_content_ST_location_EV_of_PositedAt`,
            a.`PR_content_ST_location_EV_of_Reliability`
        FROM
            `public`.`PR_content_ST_location_EV_of_Posit` p
        JOIN (
            SELECT
                `PR_content_ST_location_EV_of_ID`,
                max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
                max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
                max_by(`PR_content_ST_location_EV_of_Reliability`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Reliability`
            FROM
                `public`.`PR_content_ST_location_EV_of_Annex`
            WHERE
                `PR_content_ST_location_EV_of_PositedAt` <= CAST(@positingTimepoint AS datetime)
            GROUP BY
                `PR_content_ST_location_EV_of_ID`
        ) a
        ON
            a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
        WHERE
            a.`PR_content_ST_location_EV_of_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`lPR_content_ST_location_EV_of` AS
SELECT
    t.`PR_content_ST_location_EV_of_ID`,
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_content_ST_location_EV_of_PositedAt`,
    t.`PR_content_ST_location_EV_of_Reliability`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_of`
            ORDER BY
                x.`PR_content_ST_location_EV_of_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_PR_content_ST_location_EV_of`,
            a.`PR_content_ST_location_EV_of_PositedAt`,
            a.`PR_content_ST_location_EV_of_Reliability`
        FROM
            `public`.`PR_content_ST_location_EV_of_Posit` p
        JOIN (
            SELECT
                `PR_content_ST_location_EV_of_ID`,
                max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
                max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
                max_by(`PR_content_ST_location_EV_of_Reliability`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Reliability`
            FROM
                `public`.`PR_content_ST_location_EV_of_Annex`
            GROUP BY
                `PR_content_ST_location_EV_of_ID`
        ) a
        ON
            a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
        WHERE
            a.`PR_content_ST_location_EV_of_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`pPR_content_ST_location_EV_of` AS
SELECT
    t.`PR_content_ST_location_EV_of_ID`,
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_content_ST_location_EV_of_PositedAt`,
    t.`PR_content_ST_location_EV_of_Reliability`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_of`
            ORDER BY
                x.`PR_content_ST_location_EV_of_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_PR_content_ST_location_EV_of`,
            a.`PR_content_ST_location_EV_of_PositedAt`,
            a.`PR_content_ST_location_EV_of_Reliability`
        FROM
            `public`.`PR_content_ST_location_EV_of_Posit` p
        JOIN (
            SELECT
                `PR_content_ST_location_EV_of_ID`,
                max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
                max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
                max_by(`PR_content_ST_location_EV_of_Reliability`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Reliability`
            FROM
                `public`.`PR_content_ST_location_EV_of_Annex`
            GROUP BY
                `PR_content_ST_location_EV_of_ID`
        ) a
        ON
            a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
        WHERE
            a.`PR_content_ST_location_EV_of_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
CREATE OR REPLACE VIEW `public`.`nPR_content_ST_location_EV_of` AS
SELECT
    t.`PR_content_ST_location_EV_of_ID`,
    t.`Metadata_PR_content_ST_location_EV_of`,
    t.`PR_content_ST_location_EV_of_PositedAt`,
    t.`PR_content_ST_location_EV_of_Reliability`,
    t.`PR_ID_content`,
    t.`ST_ID_location`,
    t.`EV_ID_of`
FROM (
    -- the posit with the latest changing time, and of those, the one posited last, picked by a window and kept by the
    -- filter outside it
    SELECT
        x.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                x.`EV_ID_of`
            ORDER BY
                x.`PR_content_ST_location_EV_of_PositedAt` DESC
        ) AS `latest`
    FROM (
        -- the posits that are asserted, each with its latest annex row
        SELECT
            p.*,
            a.`Metadata_PR_content_ST_location_EV_of`,
            a.`PR_content_ST_location_EV_of_PositedAt`,
            a.`PR_content_ST_location_EV_of_Reliability`
        FROM
            `public`.`PR_content_ST_location_EV_of_Posit` p
        JOIN (
            SELECT
                `PR_content_ST_location_EV_of_ID`,
                max(`PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_PositedAt`,
                max_by(`Metadata_PR_content_ST_location_EV_of`, `PR_content_ST_location_EV_of_PositedAt`) AS `Metadata_PR_content_ST_location_EV_of`,
                max_by(`PR_content_ST_location_EV_of_Reliability`, `PR_content_ST_location_EV_of_PositedAt`) AS `PR_content_ST_location_EV_of_Reliability`
            FROM
                `public`.`PR_content_ST_location_EV_of_Annex`
            GROUP BY
                `PR_content_ST_location_EV_of_ID`
        ) a
        ON
            a.`PR_content_ST_location_EV_of_ID` = p.`PR_content_ST_location_EV_of_ID`
        WHERE
            a.`PR_content_ST_location_EV_of_Reliability` = 1
    ) x
) t
WHERE
    t.`latest` = 1
;
