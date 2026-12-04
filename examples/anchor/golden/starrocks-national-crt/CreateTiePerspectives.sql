-- TIE TEMPORAL PERSPECTIVES ------------------------------------------------------------------------------------------
--
-- Concurrent-reliance-temporal tie perspectives: time traveling (t), latest (l), point-in-time (p), now (n) and
-- difference (d), all views. They read the same variables as the anchor perspectives: @positor, @changingTimepoint,
-- @positingTimepoint and @assertion, and @intervalStart and @intervalEnd. For each positor and the identifiers of the tie
-- (each of its anchors, for a tie without identifiers, which is one to one) a perspective shows, of the latest annex row
-- of each posit (up to the positing time), the assertion asked for at the latest changing time (up to the changing time)
-- that has an assertion which is not a retraction, and of those the one posited last, the most reliable, and the posit
-- with the highest identity. The time-traveling perspective shows the view of @positor; the others show the view of every
-- positor in the table of positors, and the positive assertions. The difference perspective of a historized tie shows,
-- for each changing time in the interval, the posits in effect then as they are known now. A tie perspective is not
-- joined into another view, so the posit is picked with a window here.
--
CREATE OR REPLACE VIEW `ties`.`tAC_partner_AC_with_ONG_currently` AS
SELECT
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Positor`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Positor`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Reliability`,
                a.`AC_partner_AC_with_ONG_currently_Assertion`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
            JOIN (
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
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            WHERE
                p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Assertion` = COALESCE(@assertion, s.`AC_partner_AC_with_ONG_currently_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
AND
    t.`AC_partner_AC_with_ONG_currently_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_partner_AC_with_ONG_currently` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Positor`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Positor`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Reliability`,
                a.`AC_partner_AC_with_ONG_currently_Assertion`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
                    max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Annex`
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Assertion` = COALESCE('+', s.`AC_partner_AC_with_ONG_currently_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_partner_AC_with_ONG_currently_Positor`
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_partner_AC_with_ONG_currently` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Positor`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Positor`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Reliability`,
                a.`AC_partner_AC_with_ONG_currently_Assertion`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
                    max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Annex`
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            WHERE
                p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Assertion` = COALESCE('+', s.`AC_partner_AC_with_ONG_currently_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_partner_AC_with_ONG_currently_Positor`
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_partner_AC_with_ONG_currently` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_partner`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_partner`,
        row_number() OVER (
            PARTITION BY s.`AC_partner_AC_with_ONG_currently_Positor`, s.`AC_ID_with`
            ORDER BY
                s.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                s.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                s.`AC_partner_AC_with_ONG_currently_ID` DESC
        ) AS `shownAC_ID_with`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?', r.`AC_partner_AC_with_ONG_currently_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_partner_AC_with_ONG_currently_Positor`,
                    r.`AC_ID_partner`,
                    r.`AC_ID_with`,
                    r.`ONG_ID_currently`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_partner_AC_with_ONG_currently`,
                a.`AC_partner_AC_with_ONG_currently_Positor`,
                a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                a.`AC_partner_AC_with_ONG_currently_Reliability`,
                a.`AC_partner_AC_with_ONG_currently_Assertion`
            FROM
                `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
            JOIN (
                SELECT
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`,
                    max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                    max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                    max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
                    max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Annex`
                GROUP BY
                    `AC_partner_AC_with_ONG_currently_ID`,
                    `AC_partner_AC_with_ONG_currently_Positor`
            ) a
            ON
                a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            WHERE
                p.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_partner_AC_with_ONG_currently_Assertion` = COALESCE('+', s.`AC_partner_AC_with_ONG_currently_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_partner_AC_with_ONG_currently_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_partner_AC_with_ONG_currently_Positor`
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
WHERE
    t.`shownAC_ID_partner` = 1
AND
    t.`shownAC_ID_with` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dAC_partner_AC_with_ONG_currently` AS
SELECT
    d.`Positor`,
    d.`inspectedTimepoint`,
    d.`Metadata_AC_partner_AC_with_ONG_currently`,
    d.`AC_ID_partner`,
    d.`AC_ID_with`,
    d.`currently_ONG_Pågående`,
    d.`currently_Metadata_ONG`,
    d.`ONG_ID_currently`,
    d.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    d.`AC_partner_AC_with_ONG_currently_PositedAt`,
    d.`AC_partner_AC_with_ONG_currently_Positor`,
    d.`AC_partner_AC_with_ONG_currently_Reliability`,
    d.`AC_partner_AC_with_ONG_currently_Assertion`
FROM (
SELECT
    positors.`Positor`,
    tp.`inspectedTimepoint`,
    t.`Metadata_AC_partner_AC_with_ONG_currently`,
    t.`AC_ID_partner`,
    t.`AC_ID_with`,
    `kONG_currently`.`ONG_Pågående` AS `currently_ONG_Pågående`,
    `kONG_currently`.`Metadata_ONG` AS `currently_Metadata_ONG`,
    t.`ONG_ID_currently`,
    t.`AC_partner_AC_with_ONG_currently_ChangedAt`,
    t.`AC_partner_AC_with_ONG_currently_PositedAt`,
    t.`AC_partner_AC_with_ONG_currently_Positor`,
    t.`AC_partner_AC_with_ONG_currently_Reliability`,
    t.`AC_partner_AC_with_ONG_currently_Assertion`,
    -- a tie without identifiers is one to one: of the posits shown at the time, the latest for each of its anchors
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`AC_ID_partner`
        ORDER BY
            t.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
            t.`AC_partner_AC_with_ONG_currently_ID` DESC
    ) AS `shownAC_ID_partner`,
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`AC_ID_with`
        ORDER BY
            t.`AC_partner_AC_with_ONG_currently_ChangedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
            t.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
            t.`AC_partner_AC_with_ONG_currently_ID` DESC
    ) AS `shownAC_ID_with`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        `AC_partner_AC_with_ONG_currently_Positor` AS `positor`,
        CAST(`AC_partner_AC_with_ONG_currently_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`AC_partner_AC_with_ONG_currently`
    WHERE
        `AC_partner_AC_with_ONG_currently_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Positor`
JOIN (
    SELECT
        y.*,
        lead(y.`AC_partner_AC_with_ONG_currently_ChangedAt`) OVER (
            PARTITION BY
                y.`AC_partner_AC_with_ONG_currently_Positor`,
                y.`AC_ID_partner`,
                y.`AC_ID_with`,
                y.`ONG_ID_currently`
            ORDER BY y.`AC_partner_AC_with_ONG_currently_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY
                        r.`AC_partner_AC_with_ONG_currently_Positor`,
                        r.`AC_ID_partner`,
                        r.`AC_ID_with`,
                        r.`ONG_ID_currently`,
                        r.`AC_partner_AC_with_ONG_currently_ChangedAt`
                    ORDER BY
                        IF(r.`AC_partner_AC_with_ONG_currently_Assertion` = '+', 0, 1),
                        r.`AC_partner_AC_with_ONG_currently_PositedAt` DESC,
                        r.`AC_partner_AC_with_ONG_currently_Reliability` DESC,
                        r.`AC_partner_AC_with_ONG_currently_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_AC_partner_AC_with_ONG_currently`,
                    a.`AC_partner_AC_with_ONG_currently_Positor`,
                    a.`AC_partner_AC_with_ONG_currently_PositedAt`,
                    a.`AC_partner_AC_with_ONG_currently_Reliability`,
                    a.`AC_partner_AC_with_ONG_currently_Assertion`
                FROM
                    `ties`.`AC_partner_AC_with_ONG_currently_Posit` p
                JOIN (
                    SELECT
                        `AC_partner_AC_with_ONG_currently_ID`,
                        `AC_partner_AC_with_ONG_currently_Positor`,
                        max(`AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_PositedAt`,
                        max_by(`Metadata_AC_partner_AC_with_ONG_currently`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `Metadata_AC_partner_AC_with_ONG_currently`,
                        max_by(`AC_partner_AC_with_ONG_currently_Reliability`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Reliability`,
                        max_by(`AC_partner_AC_with_ONG_currently_Assertion`, `AC_partner_AC_with_ONG_currently_PositedAt`) AS `AC_partner_AC_with_ONG_currently_Assertion`
                    FROM
                        `ties`.`AC_partner_AC_with_ONG_currently_Annex`
                    GROUP BY
                        `AC_partner_AC_with_ONG_currently_ID`,
                        `AC_partner_AC_with_ONG_currently_Positor`
                ) a
                ON
                    a.`AC_partner_AC_with_ONG_currently_ID` = p.`AC_partner_AC_with_ONG_currently_ID`
            ) r
            WHERE
                r.`AC_partner_AC_with_ONG_currently_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`AC_partner_AC_with_ONG_currently_Positor` = tp.`positor`
AND
    t.`AC_partner_AC_with_ONG_currently_Assertion` = '+'
AND
    t.`AC_partner_AC_with_ONG_currently_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`ONG_Pågående` `kONG_currently`
ON
    `kONG_currently`.`ONG_ID` = t.`ONG_ID_currently`
) d
WHERE
    d.`shownAC_ID_partner` = 1
AND
    d.`shownAC_ID_with` = 1
;
CREATE OR REPLACE VIEW `ties`.`tAC_subset_PN_of` AS
SELECT
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Positor`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_subset_PN_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Positor`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Reliability`,
                a.`AC_subset_PN_of_Assertion`
            FROM
                `ties`.`AC_subset_PN_of_Posit` p
            JOIN (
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
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Assertion` = COALESCE(@assertion, s.`AC_subset_PN_of_Assertion`)
) t
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
AND
    t.`AC_subset_PN_of_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_subset_PN_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Positor`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_subset_PN_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Positor`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Reliability`,
                a.`AC_subset_PN_of_Assertion`
            FROM
                `ties`.`AC_subset_PN_of_Posit` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`,
                    max_by(`AC_subset_PN_of_Assertion`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Assertion`
                FROM
                    `ties`.`AC_subset_PN_of_Annex`
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Assertion` = COALESCE('+', s.`AC_subset_PN_of_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_subset_PN_of_Positor`
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_subset_PN_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Positor`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_subset_PN_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Positor`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Reliability`,
                a.`AC_subset_PN_of_Assertion`
            FROM
                `ties`.`AC_subset_PN_of_Posit` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`,
                    max_by(`AC_subset_PN_of_Assertion`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Assertion`
                FROM
                    `ties`.`AC_subset_PN_of_Annex`
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Assertion` = COALESCE('+', s.`AC_subset_PN_of_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_subset_PN_of_Positor`
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_subset_PN_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_subset_PN_of`,
    t.`AC_ID_subset`,
    t.`PN_ID_of`,
    t.`AC_subset_PN_of_PositedAt`,
    t.`AC_subset_PN_of_Positor`,
    t.`AC_subset_PN_of_Reliability`,
    t.`AC_subset_PN_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`AC_ID_subset`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownAC_ID_subset`,
        row_number() OVER (
            PARTITION BY s.`AC_subset_PN_of_Positor`, s.`PN_ID_of`
            ORDER BY
                s.`AC_subset_PN_of_PositedAt` DESC,
                s.`AC_subset_PN_of_Reliability` DESC,
                s.`AC_subset_PN_of_ID` DESC
        ) AS `shownPN_ID_of`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_subset_PN_of`,
                a.`AC_subset_PN_of_Positor`,
                a.`AC_subset_PN_of_PositedAt`,
                a.`AC_subset_PN_of_Reliability`,
                a.`AC_subset_PN_of_Assertion`
            FROM
                `ties`.`AC_subset_PN_of_Posit` p
            JOIN (
                SELECT
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`,
                    max(`AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_PositedAt`,
                    max_by(`Metadata_AC_subset_PN_of`, `AC_subset_PN_of_PositedAt`) AS `Metadata_AC_subset_PN_of`,
                    max_by(`AC_subset_PN_of_Reliability`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Reliability`,
                    max_by(`AC_subset_PN_of_Assertion`, `AC_subset_PN_of_PositedAt`) AS `AC_subset_PN_of_Assertion`
                FROM
                    `ties`.`AC_subset_PN_of_Annex`
                GROUP BY
                    `AC_subset_PN_of_ID`,
                    `AC_subset_PN_of_Positor`
            ) a
            ON
                a.`AC_subset_PN_of_ID` = p.`AC_subset_PN_of_ID`
        ) r
    ) s
    WHERE
        s.`AC_subset_PN_of_Assertion` = COALESCE('+', s.`AC_subset_PN_of_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_subset_PN_of_Positor`
WHERE
    t.`shownAC_ID_subset` = 1
AND
    t.`shownPN_ID_of` = 1
;
CREATE OR REPLACE VIEW `ties`.`tEV_in_AC_rollsattes` AS
SELECT
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Positor`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_in_AC_rollsattes_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_rollsattes_Positor`,
                s.`EV_ID_in`,
                s.`AC_ID_rollsattes`
            ORDER BY
                s.`EV_in_AC_rollsattes_PositedAt` DESC,
                s.`EV_in_AC_rollsattes_Reliability` DESC,
                s.`EV_in_AC_rollsattes_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_rollsattes`,
                a.`EV_in_AC_rollsattes_Positor`,
                a.`EV_in_AC_rollsattes_PositedAt`,
                a.`EV_in_AC_rollsattes_Reliability`,
                a.`EV_in_AC_rollsattes_Assertion`
            FROM
                `ties`.`EV_in_AC_rollsattes_Posit` p
            JOIN (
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
                GROUP BY
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`
            ) a
            ON
                a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_rollsattes_Assertion` = COALESCE(@assertion, s.`EV_in_AC_rollsattes_Assertion`)
) t
WHERE
    t.`shown` = 1
AND
    t.`EV_in_AC_rollsattes_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lEV_in_AC_rollsattes` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Positor`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_in_AC_rollsattes_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_rollsattes_Positor`,
                s.`EV_ID_in`,
                s.`AC_ID_rollsattes`
            ORDER BY
                s.`EV_in_AC_rollsattes_PositedAt` DESC,
                s.`EV_in_AC_rollsattes_Reliability` DESC,
                s.`EV_in_AC_rollsattes_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_rollsattes`,
                a.`EV_in_AC_rollsattes_Positor`,
                a.`EV_in_AC_rollsattes_PositedAt`,
                a.`EV_in_AC_rollsattes_Reliability`,
                a.`EV_in_AC_rollsattes_Assertion`
            FROM
                `ties`.`EV_in_AC_rollsattes_Posit` p
            JOIN (
                SELECT
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`,
                    max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                    max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                    max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`,
                    max_by(`EV_in_AC_rollsattes_Assertion`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Assertion`
                FROM
                    `ties`.`EV_in_AC_rollsattes_Annex`
                GROUP BY
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`
            ) a
            ON
                a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_rollsattes_Assertion` = COALESCE('+', s.`EV_in_AC_rollsattes_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`EV_in_AC_rollsattes_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pEV_in_AC_rollsattes` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Positor`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_in_AC_rollsattes_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_rollsattes_Positor`,
                s.`EV_ID_in`,
                s.`AC_ID_rollsattes`
            ORDER BY
                s.`EV_in_AC_rollsattes_PositedAt` DESC,
                s.`EV_in_AC_rollsattes_Reliability` DESC,
                s.`EV_in_AC_rollsattes_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_rollsattes`,
                a.`EV_in_AC_rollsattes_Positor`,
                a.`EV_in_AC_rollsattes_PositedAt`,
                a.`EV_in_AC_rollsattes_Reliability`,
                a.`EV_in_AC_rollsattes_Assertion`
            FROM
                `ties`.`EV_in_AC_rollsattes_Posit` p
            JOIN (
                SELECT
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`,
                    max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                    max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                    max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`,
                    max_by(`EV_in_AC_rollsattes_Assertion`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Assertion`
                FROM
                    `ties`.`EV_in_AC_rollsattes_Annex`
                GROUP BY
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`
            ) a
            ON
                a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_rollsattes_Assertion` = COALESCE('+', s.`EV_in_AC_rollsattes_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`EV_in_AC_rollsattes_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nEV_in_AC_rollsattes` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_EV_in_AC_rollsattes`,
    t.`EV_ID_in`,
    t.`AC_ID_rollsattes`,
    t.`EV_in_AC_rollsattes_PositedAt`,
    t.`EV_in_AC_rollsattes_Positor`,
    t.`EV_in_AC_rollsattes_Reliability`,
    t.`EV_in_AC_rollsattes_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`EV_in_AC_rollsattes_Positor`,
                s.`EV_ID_in`,
                s.`AC_ID_rollsattes`
            ORDER BY
                s.`EV_in_AC_rollsattes_PositedAt` DESC,
                s.`EV_in_AC_rollsattes_Reliability` DESC,
                s.`EV_in_AC_rollsattes_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_EV_in_AC_rollsattes`,
                a.`EV_in_AC_rollsattes_Positor`,
                a.`EV_in_AC_rollsattes_PositedAt`,
                a.`EV_in_AC_rollsattes_Reliability`,
                a.`EV_in_AC_rollsattes_Assertion`
            FROM
                `ties`.`EV_in_AC_rollsattes_Posit` p
            JOIN (
                SELECT
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`,
                    max(`EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_PositedAt`,
                    max_by(`Metadata_EV_in_AC_rollsattes`, `EV_in_AC_rollsattes_PositedAt`) AS `Metadata_EV_in_AC_rollsattes`,
                    max_by(`EV_in_AC_rollsattes_Reliability`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Reliability`,
                    max_by(`EV_in_AC_rollsattes_Assertion`, `EV_in_AC_rollsattes_PositedAt`) AS `EV_in_AC_rollsattes_Assertion`
                FROM
                    `ties`.`EV_in_AC_rollsattes_Annex`
                GROUP BY
                    `EV_in_AC_rollsattes_ID`,
                    `EV_in_AC_rollsattes_Positor`
            ) a
            ON
                a.`EV_in_AC_rollsattes_ID` = p.`EV_in_AC_rollsattes_ID`
        ) r
    ) s
    WHERE
        s.`EV_in_AC_rollsattes_Assertion` = COALESCE('+', s.`EV_in_AC_rollsattes_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`EV_in_AC_rollsattes_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`tAC_deltar_PR_in_RAT_fick` AS
SELECT
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_deltar_PR_in_RAT_fick_Positor`,
                s.`AC_ID_deltar`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                s.`AC_deltar_PR_in_RAT_fick_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', r.`AC_deltar_PR_in_RAT_fick_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_deltar_PR_in_RAT_fick_Positor`,
                    r.`AC_ID_deltar`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                a.`AC_deltar_PR_in_RAT_fick_Positor`,
                a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                a.`AC_deltar_PR_in_RAT_fick_Assertion`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
            JOIN (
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
                GROUP BY
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`
            ) a
            ON
                a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
            WHERE
                p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_deltar_PR_in_RAT_fick_Assertion` = COALESCE(@assertion, s.`AC_deltar_PR_in_RAT_fick_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`AC_deltar_PR_in_RAT_fick_ChangedAt` = s.`inEffect`
    )
) t
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`shown` = 1
AND
    t.`AC_deltar_PR_in_RAT_fick_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_deltar_PR_in_RAT_fick` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_deltar_PR_in_RAT_fick_Positor`,
                s.`AC_ID_deltar`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                s.`AC_deltar_PR_in_RAT_fick_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', r.`AC_deltar_PR_in_RAT_fick_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_deltar_PR_in_RAT_fick_Positor`,
                    r.`AC_ID_deltar`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                a.`AC_deltar_PR_in_RAT_fick_Positor`,
                a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                a.`AC_deltar_PR_in_RAT_fick_Assertion`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
            JOIN (
                SELECT
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`,
                    max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                    max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
                FROM
                    `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
                GROUP BY
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`
            ) a
            ON
                a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
        ) r
    ) s
    WHERE
        s.`AC_deltar_PR_in_RAT_fick_Assertion` = COALESCE('+', s.`AC_deltar_PR_in_RAT_fick_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_deltar_PR_in_RAT_fick_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_deltar_PR_in_RAT_fick_Positor`
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_deltar_PR_in_RAT_fick` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_deltar_PR_in_RAT_fick_Positor`,
                s.`AC_ID_deltar`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                s.`AC_deltar_PR_in_RAT_fick_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', r.`AC_deltar_PR_in_RAT_fick_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_deltar_PR_in_RAT_fick_Positor`,
                    r.`AC_ID_deltar`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                a.`AC_deltar_PR_in_RAT_fick_Positor`,
                a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                a.`AC_deltar_PR_in_RAT_fick_Assertion`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
            JOIN (
                SELECT
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`,
                    max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                    max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
                FROM
                    `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
                GROUP BY
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`
            ) a
            ON
                a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
            WHERE
                p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_deltar_PR_in_RAT_fick_Assertion` = COALESCE('+', s.`AC_deltar_PR_in_RAT_fick_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_deltar_PR_in_RAT_fick_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_deltar_PR_in_RAT_fick_Positor`
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_deltar_PR_in_RAT_fick` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_deltar_PR_in_RAT_fick_Positor`,
                s.`AC_ID_deltar`,
                s.`PR_ID_in`
            ORDER BY
                s.`AC_deltar_PR_in_RAT_fick_ChangedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                s.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                s.`AC_deltar_PR_in_RAT_fick_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?', r.`AC_deltar_PR_in_RAT_fick_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`AC_deltar_PR_in_RAT_fick_Positor`,
                    r.`AC_ID_deltar`,
                    r.`PR_ID_in`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                a.`AC_deltar_PR_in_RAT_fick_Positor`,
                a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                a.`AC_deltar_PR_in_RAT_fick_Assertion`
            FROM
                `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
            JOIN (
                SELECT
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`,
                    max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                    max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
                    max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
                FROM
                    `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
                GROUP BY
                    `AC_deltar_PR_in_RAT_fick_ID`,
                    `AC_deltar_PR_in_RAT_fick_Positor`
            ) a
            ON
                a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
            WHERE
                p.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`AC_deltar_PR_in_RAT_fick_Assertion` = COALESCE('+', s.`AC_deltar_PR_in_RAT_fick_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`AC_deltar_PR_in_RAT_fick_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_deltar_PR_in_RAT_fick_Positor`
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
WHERE
    t.`shown` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dAC_deltar_PR_in_RAT_fick` AS
SELECT
    d.`Positor`,
    d.`inspectedTimepoint`,
    d.`Metadata_AC_deltar_PR_in_RAT_fick`,
    d.`AC_ID_deltar`,
    d.`PR_ID_in`,
    d.`fick_RAT_Checksum`,
    d.`fick_RAT_Betyg`,
    d.`fick_Metadata_RAT`,
    d.`RAT_ID_fick`,
    d.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    d.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    d.`AC_deltar_PR_in_RAT_fick_Positor`,
    d.`AC_deltar_PR_in_RAT_fick_Reliability`,
    d.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM (
SELECT
    positors.`Positor`,
    tp.`inspectedTimepoint`,
    t.`Metadata_AC_deltar_PR_in_RAT_fick`,
    t.`AC_ID_deltar`,
    t.`PR_ID_in`,
    `kRAT_fick`.`RAT_Checksum` AS `fick_RAT_Checksum`,
    `kRAT_fick`.`RAT_Betyg` AS `fick_RAT_Betyg`,
    `kRAT_fick`.`Metadata_RAT` AS `fick_Metadata_RAT`,
    t.`RAT_ID_fick`,
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt`,
    t.`AC_deltar_PR_in_RAT_fick_PositedAt`,
    t.`AC_deltar_PR_in_RAT_fick_Positor`,
    t.`AC_deltar_PR_in_RAT_fick_Reliability`,
    t.`AC_deltar_PR_in_RAT_fick_Assertion`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        `AC_deltar_PR_in_RAT_fick_Positor` AS `positor`,
        CAST(`AC_deltar_PR_in_RAT_fick_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`AC_deltar_PR_in_RAT_fick`
    WHERE
        `AC_deltar_PR_in_RAT_fick_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Positor`
JOIN (
    SELECT
        y.*,
        lead(y.`AC_deltar_PR_in_RAT_fick_ChangedAt`) OVER (
            PARTITION BY
                y.`AC_deltar_PR_in_RAT_fick_Positor`,
                y.`AC_ID_deltar`,
                y.`PR_ID_in`
            ORDER BY y.`AC_deltar_PR_in_RAT_fick_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY
                        r.`AC_deltar_PR_in_RAT_fick_Positor`,
                        r.`AC_ID_deltar`,
                        r.`PR_ID_in`,
                        r.`AC_deltar_PR_in_RAT_fick_ChangedAt`
                    ORDER BY
                        IF(r.`AC_deltar_PR_in_RAT_fick_Assertion` = '+', 0, 1),
                        r.`AC_deltar_PR_in_RAT_fick_PositedAt` DESC,
                        r.`AC_deltar_PR_in_RAT_fick_Reliability` DESC,
                        r.`AC_deltar_PR_in_RAT_fick_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_AC_deltar_PR_in_RAT_fick`,
                    a.`AC_deltar_PR_in_RAT_fick_Positor`,
                    a.`AC_deltar_PR_in_RAT_fick_PositedAt`,
                    a.`AC_deltar_PR_in_RAT_fick_Reliability`,
                    a.`AC_deltar_PR_in_RAT_fick_Assertion`
                FROM
                    `ties`.`AC_deltar_PR_in_RAT_fick_Posit` p
                JOIN (
                    SELECT
                        `AC_deltar_PR_in_RAT_fick_ID`,
                        `AC_deltar_PR_in_RAT_fick_Positor`,
                        max(`AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_PositedAt`,
                        max_by(`Metadata_AC_deltar_PR_in_RAT_fick`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `Metadata_AC_deltar_PR_in_RAT_fick`,
                        max_by(`AC_deltar_PR_in_RAT_fick_Reliability`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Reliability`,
                        max_by(`AC_deltar_PR_in_RAT_fick_Assertion`, `AC_deltar_PR_in_RAT_fick_PositedAt`) AS `AC_deltar_PR_in_RAT_fick_Assertion`
                    FROM
                        `ties`.`AC_deltar_PR_in_RAT_fick_Annex`
                    GROUP BY
                        `AC_deltar_PR_in_RAT_fick_ID`,
                        `AC_deltar_PR_in_RAT_fick_Positor`
                ) a
                ON
                    a.`AC_deltar_PR_in_RAT_fick_ID` = p.`AC_deltar_PR_in_RAT_fick_ID`
            ) r
            WHERE
                r.`AC_deltar_PR_in_RAT_fick_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`AC_deltar_PR_in_RAT_fick_Positor` = tp.`positor`
AND
    t.`AC_deltar_PR_in_RAT_fick_Assertion` = '+'
AND
    t.`AC_deltar_PR_in_RAT_fick_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
LEFT JOIN
    `knots`.`RAT_Betyg` `kRAT_fick`
ON
    `kRAT_fick`.`RAT_ID` = t.`RAT_ID_fick`
) d
;
CREATE OR REPLACE VIEW `ties`.`tST_at_PR_spelas` AS
SELECT
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_spelas_Positor`,
                s.`ST_ID_at`,
                s.`PR_ID_spelas`
            ORDER BY
                s.`ST_at_PR_spelas_ChangedAt` DESC,
                s.`ST_at_PR_spelas_PositedAt` DESC,
                s.`ST_at_PR_spelas_Reliability` DESC,
                s.`ST_at_PR_spelas_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_spelas_Assertion` <> '?', r.`ST_at_PR_spelas_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_spelas_Positor`,
                    r.`ST_ID_at`,
                    r.`PR_ID_spelas`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_spelas`,
                a.`ST_at_PR_spelas_Positor`,
                a.`ST_at_PR_spelas_PositedAt`,
                a.`ST_at_PR_spelas_Reliability`,
                a.`ST_at_PR_spelas_Assertion`
            FROM
                `ties`.`ST_at_PR_spelas_Posit` p
            JOIN (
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
                GROUP BY
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`
            ) a
            ON
                a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
            WHERE
                p.`ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`ST_at_PR_spelas_Assertion` = COALESCE(@assertion, s.`ST_at_PR_spelas_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`ST_at_PR_spelas_ChangedAt` = s.`inEffect`
    )
) t
WHERE
    t.`shown` = 1
AND
    t.`ST_at_PR_spelas_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lST_at_PR_spelas` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_spelas_Positor`,
                s.`ST_ID_at`,
                s.`PR_ID_spelas`
            ORDER BY
                s.`ST_at_PR_spelas_ChangedAt` DESC,
                s.`ST_at_PR_spelas_PositedAt` DESC,
                s.`ST_at_PR_spelas_Reliability` DESC,
                s.`ST_at_PR_spelas_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_spelas_Assertion` <> '?', r.`ST_at_PR_spelas_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_spelas_Positor`,
                    r.`ST_ID_at`,
                    r.`PR_ID_spelas`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_spelas`,
                a.`ST_at_PR_spelas_Positor`,
                a.`ST_at_PR_spelas_PositedAt`,
                a.`ST_at_PR_spelas_Reliability`,
                a.`ST_at_PR_spelas_Assertion`
            FROM
                `ties`.`ST_at_PR_spelas_Posit` p
            JOIN (
                SELECT
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`,
                    max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                    max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                    max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
                    max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
                FROM
                    `ties`.`ST_at_PR_spelas_Annex`
                GROUP BY
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`
            ) a
            ON
                a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
        ) r
    ) s
    WHERE
        s.`ST_at_PR_spelas_Assertion` = COALESCE('+', s.`ST_at_PR_spelas_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`ST_at_PR_spelas_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`ST_at_PR_spelas_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pST_at_PR_spelas` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_spelas_Positor`,
                s.`ST_ID_at`,
                s.`PR_ID_spelas`
            ORDER BY
                s.`ST_at_PR_spelas_ChangedAt` DESC,
                s.`ST_at_PR_spelas_PositedAt` DESC,
                s.`ST_at_PR_spelas_Reliability` DESC,
                s.`ST_at_PR_spelas_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_spelas_Assertion` <> '?', r.`ST_at_PR_spelas_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_spelas_Positor`,
                    r.`ST_ID_at`,
                    r.`PR_ID_spelas`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_spelas`,
                a.`ST_at_PR_spelas_Positor`,
                a.`ST_at_PR_spelas_PositedAt`,
                a.`ST_at_PR_spelas_Reliability`,
                a.`ST_at_PR_spelas_Assertion`
            FROM
                `ties`.`ST_at_PR_spelas_Posit` p
            JOIN (
                SELECT
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`,
                    max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                    max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                    max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
                    max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
                FROM
                    `ties`.`ST_at_PR_spelas_Annex`
                GROUP BY
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`
            ) a
            ON
                a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
            WHERE
                p.`ST_at_PR_spelas_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`ST_at_PR_spelas_Assertion` = COALESCE('+', s.`ST_at_PR_spelas_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`ST_at_PR_spelas_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`ST_at_PR_spelas_Positor`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nST_at_PR_spelas` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`ST_at_PR_spelas_Positor`,
                s.`ST_ID_at`,
                s.`PR_ID_spelas`
            ORDER BY
                s.`ST_at_PR_spelas_ChangedAt` DESC,
                s.`ST_at_PR_spelas_PositedAt` DESC,
                s.`ST_at_PR_spelas_Reliability` DESC,
                s.`ST_at_PR_spelas_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`ST_at_PR_spelas_Assertion` <> '?', r.`ST_at_PR_spelas_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`ST_at_PR_spelas_Positor`,
                    r.`ST_ID_at`,
                    r.`PR_ID_spelas`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_ST_at_PR_spelas`,
                a.`ST_at_PR_spelas_Positor`,
                a.`ST_at_PR_spelas_PositedAt`,
                a.`ST_at_PR_spelas_Reliability`,
                a.`ST_at_PR_spelas_Assertion`
            FROM
                `ties`.`ST_at_PR_spelas_Posit` p
            JOIN (
                SELECT
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`,
                    max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                    max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                    max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
                    max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
                FROM
                    `ties`.`ST_at_PR_spelas_Annex`
                GROUP BY
                    `ST_at_PR_spelas_ID`,
                    `ST_at_PR_spelas_Positor`
            ) a
            ON
                a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
            WHERE
                p.`ST_at_PR_spelas_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`ST_at_PR_spelas_Assertion` = COALESCE('+', s.`ST_at_PR_spelas_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`ST_at_PR_spelas_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`ST_at_PR_spelas_Positor`
WHERE
    t.`shown` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dST_at_PR_spelas` AS
SELECT
    d.`Positor`,
    d.`inspectedTimepoint`,
    d.`Metadata_ST_at_PR_spelas`,
    d.`ST_ID_at`,
    d.`PR_ID_spelas`,
    d.`ST_at_PR_spelas_ChangedAt`,
    d.`ST_at_PR_spelas_PositedAt`,
    d.`ST_at_PR_spelas_Positor`,
    d.`ST_at_PR_spelas_Reliability`,
    d.`ST_at_PR_spelas_Assertion`
FROM (
SELECT
    positors.`Positor`,
    tp.`inspectedTimepoint`,
    t.`Metadata_ST_at_PR_spelas`,
    t.`ST_ID_at`,
    t.`PR_ID_spelas`,
    t.`ST_at_PR_spelas_ChangedAt`,
    t.`ST_at_PR_spelas_PositedAt`,
    t.`ST_at_PR_spelas_Positor`,
    t.`ST_at_PR_spelas_Reliability`,
    t.`ST_at_PR_spelas_Assertion`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        `ST_at_PR_spelas_Positor` AS `positor`,
        CAST(`ST_at_PR_spelas_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`ST_at_PR_spelas`
    WHERE
        `ST_at_PR_spelas_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Positor`
JOIN (
    SELECT
        y.*,
        lead(y.`ST_at_PR_spelas_ChangedAt`) OVER (
            PARTITION BY
                y.`ST_at_PR_spelas_Positor`,
                y.`ST_ID_at`,
                y.`PR_ID_spelas`
            ORDER BY y.`ST_at_PR_spelas_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY
                        r.`ST_at_PR_spelas_Positor`,
                        r.`ST_ID_at`,
                        r.`PR_ID_spelas`,
                        r.`ST_at_PR_spelas_ChangedAt`
                    ORDER BY
                        IF(r.`ST_at_PR_spelas_Assertion` = '+', 0, 1),
                        r.`ST_at_PR_spelas_PositedAt` DESC,
                        r.`ST_at_PR_spelas_Reliability` DESC,
                        r.`ST_at_PR_spelas_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_ST_at_PR_spelas`,
                    a.`ST_at_PR_spelas_Positor`,
                    a.`ST_at_PR_spelas_PositedAt`,
                    a.`ST_at_PR_spelas_Reliability`,
                    a.`ST_at_PR_spelas_Assertion`
                FROM
                    `ties`.`ST_at_PR_spelas_Posit` p
                JOIN (
                    SELECT
                        `ST_at_PR_spelas_ID`,
                        `ST_at_PR_spelas_Positor`,
                        max(`ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_PositedAt`,
                        max_by(`Metadata_ST_at_PR_spelas`, `ST_at_PR_spelas_PositedAt`) AS `Metadata_ST_at_PR_spelas`,
                        max_by(`ST_at_PR_spelas_Reliability`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Reliability`,
                        max_by(`ST_at_PR_spelas_Assertion`, `ST_at_PR_spelas_PositedAt`) AS `ST_at_PR_spelas_Assertion`
                    FROM
                        `ties`.`ST_at_PR_spelas_Annex`
                    GROUP BY
                        `ST_at_PR_spelas_ID`,
                        `ST_at_PR_spelas_Positor`
                ) a
                ON
                    a.`ST_at_PR_spelas_ID` = p.`ST_at_PR_spelas_ID`
            ) r
            WHERE
                r.`ST_at_PR_spelas_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`ST_at_PR_spelas_Positor` = tp.`positor`
AND
    t.`ST_at_PR_spelas_Assertion` = '+'
AND
    t.`ST_at_PR_spelas_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
) d
;
CREATE OR REPLACE VIEW `ties`.`tAC_förälder_AC_barn_PAT_har` AS
SELECT
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Positor`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_förälder_AC_barn_PAT_har_Positor`,
                s.`AC_ID_förälder`,
                s.`AC_ID_barn`,
                s.`PAT_ID_har`
            ORDER BY
                s.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC,
                s.`AC_förälder_AC_barn_PAT_har_Reliability` DESC,
                s.`AC_förälder_AC_barn_PAT_har_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_förälder_AC_barn_PAT_har`,
                a.`AC_förälder_AC_barn_PAT_har_Positor`,
                a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
                a.`AC_förälder_AC_barn_PAT_har_Reliability`,
                a.`AC_förälder_AC_barn_PAT_har_Assertion`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
            JOIN (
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
                GROUP BY
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`
            ) a
            ON
                a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        ) r
    ) s
    WHERE
        s.`AC_förälder_AC_barn_PAT_har_Assertion` = COALESCE(@assertion, s.`AC_förälder_AC_barn_PAT_har_Assertion`)
) t
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`shown` = 1
AND
    t.`AC_förälder_AC_barn_PAT_har_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lAC_förälder_AC_barn_PAT_har` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Positor`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_förälder_AC_barn_PAT_har_Positor`,
                s.`AC_ID_förälder`,
                s.`AC_ID_barn`,
                s.`PAT_ID_har`
            ORDER BY
                s.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC,
                s.`AC_förälder_AC_barn_PAT_har_Reliability` DESC,
                s.`AC_förälder_AC_barn_PAT_har_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_förälder_AC_barn_PAT_har`,
                a.`AC_förälder_AC_barn_PAT_har_Positor`,
                a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
                a.`AC_förälder_AC_barn_PAT_har_Reliability`,
                a.`AC_förälder_AC_barn_PAT_har_Assertion`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
            JOIN (
                SELECT
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`,
                    max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                    max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Assertion`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Assertion`
                FROM
                    `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
                GROUP BY
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`
            ) a
            ON
                a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        ) r
    ) s
    WHERE
        s.`AC_förälder_AC_barn_PAT_har_Assertion` = COALESCE('+', s.`AC_förälder_AC_barn_PAT_har_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_förälder_AC_barn_PAT_har_Positor`
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`pAC_förälder_AC_barn_PAT_har` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Positor`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_förälder_AC_barn_PAT_har_Positor`,
                s.`AC_ID_förälder`,
                s.`AC_ID_barn`,
                s.`PAT_ID_har`
            ORDER BY
                s.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC,
                s.`AC_förälder_AC_barn_PAT_har_Reliability` DESC,
                s.`AC_förälder_AC_barn_PAT_har_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_förälder_AC_barn_PAT_har`,
                a.`AC_förälder_AC_barn_PAT_har_Positor`,
                a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
                a.`AC_förälder_AC_barn_PAT_har_Reliability`,
                a.`AC_förälder_AC_barn_PAT_har_Assertion`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
            JOIN (
                SELECT
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`,
                    max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                    max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Assertion`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Assertion`
                FROM
                    `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
                GROUP BY
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`
            ) a
            ON
                a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        ) r
    ) s
    WHERE
        s.`AC_förälder_AC_barn_PAT_har_Assertion` = COALESCE('+', s.`AC_förälder_AC_barn_PAT_har_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_förälder_AC_barn_PAT_har_Positor`
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`nAC_förälder_AC_barn_PAT_har` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_AC_förälder_AC_barn_PAT_har`,
    t.`AC_ID_förälder`,
    t.`AC_ID_barn`,
    `kPAT_har`.`PAT_Föräldratyp` AS `har_PAT_Föräldratyp`,
    `kPAT_har`.`Metadata_PAT` AS `har_Metadata_PAT`,
    t.`PAT_ID_har`,
    t.`AC_förälder_AC_barn_PAT_har_PositedAt`,
    t.`AC_förälder_AC_barn_PAT_har_Positor`,
    t.`AC_förälder_AC_barn_PAT_har_Reliability`,
    t.`AC_förälder_AC_barn_PAT_har_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- for the identifiers
        row_number() OVER (
            PARTITION BY
                s.`AC_förälder_AC_barn_PAT_har_Positor`,
                s.`AC_ID_förälder`,
                s.`AC_ID_barn`,
                s.`PAT_ID_har`
            ORDER BY
                s.`AC_förälder_AC_barn_PAT_har_PositedAt` DESC,
                s.`AC_förälder_AC_barn_PAT_har_Reliability` DESC,
                s.`AC_förälder_AC_barn_PAT_har_ID` DESC
        ) AS `shown`
    FROM (
        SELECT
            r.*
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_AC_förälder_AC_barn_PAT_har`,
                a.`AC_förälder_AC_barn_PAT_har_Positor`,
                a.`AC_förälder_AC_barn_PAT_har_PositedAt`,
                a.`AC_förälder_AC_barn_PAT_har_Reliability`,
                a.`AC_förälder_AC_barn_PAT_har_Assertion`
            FROM
                `ties`.`AC_förälder_AC_barn_PAT_har_Posit` p
            JOIN (
                SELECT
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`,
                    max(`AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_PositedAt`,
                    max_by(`Metadata_AC_förälder_AC_barn_PAT_har`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `Metadata_AC_förälder_AC_barn_PAT_har`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Reliability`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Reliability`,
                    max_by(`AC_förälder_AC_barn_PAT_har_Assertion`, `AC_förälder_AC_barn_PAT_har_PositedAt`) AS `AC_förälder_AC_barn_PAT_har_Assertion`
                FROM
                    `ties`.`AC_förälder_AC_barn_PAT_har_Annex`
                GROUP BY
                    `AC_förälder_AC_barn_PAT_har_ID`,
                    `AC_förälder_AC_barn_PAT_har_Positor`
            ) a
            ON
                a.`AC_förälder_AC_barn_PAT_har_ID` = p.`AC_förälder_AC_barn_PAT_har_ID`
        ) r
    ) s
    WHERE
        s.`AC_förälder_AC_barn_PAT_har_Assertion` = COALESCE('+', s.`AC_förälder_AC_barn_PAT_har_Assertion`)
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`AC_förälder_AC_barn_PAT_har_Positor`
LEFT JOIN
    `knots`.`PAT_Föräldratyp` `kPAT_har`
ON
    `kPAT_har`.`PAT_ID` = t.`PAT_ID_har`
WHERE
    t.`shown` = 1
;
CREATE OR REPLACE VIEW `ties`.`tPR_innehåll_ST_plats_EV_of` AS
SELECT
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`PR_ID_innehåll`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`ST_ID_plats`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownST_ID_plats`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', r.`PR_innehåll_ST_plats_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_innehåll_ST_plats_EV_of_Positor`,
                    r.`PR_ID_innehåll`,
                    r.`ST_ID_plats`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                a.`PR_innehåll_ST_plats_EV_of_Positor`,
                a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                a.`PR_innehåll_ST_plats_EV_of_Assertion`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
            JOIN (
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
                GROUP BY
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`
            ) a
            ON
                a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
            WHERE
                p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`PR_innehåll_ST_plats_EV_of_Assertion` = COALESCE(@assertion, s.`PR_innehåll_ST_plats_EV_of_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE(@assertion, '?') = '?'
    OR
        s.`PR_innehåll_ST_plats_EV_of_ChangedAt` = s.`inEffect`
    )
) t
WHERE
    t.`shownPR_ID_innehåll` = 1
AND
    t.`shownST_ID_plats` = 1
AND
    t.`PR_innehåll_ST_plats_EV_of_Positor` = CAST(@positor AS smallint)
;
CREATE OR REPLACE VIEW `ties`.`lPR_innehåll_ST_plats_EV_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`PR_ID_innehåll`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`ST_ID_plats`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownST_ID_plats`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', r.`PR_innehåll_ST_plats_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_innehåll_ST_plats_EV_of_Positor`,
                    r.`PR_ID_innehåll`,
                    r.`ST_ID_plats`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                a.`PR_innehåll_ST_plats_EV_of_Positor`,
                a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                a.`PR_innehåll_ST_plats_EV_of_Assertion`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
            JOIN (
                SELECT
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`,
                    max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                    max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
                FROM
                    `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
                GROUP BY
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`
            ) a
            ON
                a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
        ) r
    ) s
    WHERE
        s.`PR_innehåll_ST_plats_EV_of_Assertion` = COALESCE('+', s.`PR_innehåll_ST_plats_EV_of_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`PR_innehåll_ST_plats_EV_of_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`PR_innehåll_ST_plats_EV_of_Positor`
WHERE
    t.`shownPR_ID_innehåll` = 1
AND
    t.`shownST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`pPR_innehåll_ST_plats_EV_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`PR_ID_innehåll`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`ST_ID_plats`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownST_ID_plats`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', r.`PR_innehåll_ST_plats_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_innehåll_ST_plats_EV_of_Positor`,
                    r.`PR_ID_innehåll`,
                    r.`ST_ID_plats`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                a.`PR_innehåll_ST_plats_EV_of_Positor`,
                a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                a.`PR_innehåll_ST_plats_EV_of_Assertion`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
            JOIN (
                SELECT
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`,
                    max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                    max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
                FROM
                    `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
                GROUP BY
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`
            ) a
            ON
                a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
            WHERE
                p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(@changingTimepoint AS datetime)
        ) r
    ) s
    WHERE
        s.`PR_innehåll_ST_plats_EV_of_Assertion` = COALESCE('+', s.`PR_innehåll_ST_plats_EV_of_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`PR_innehåll_ST_plats_EV_of_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`PR_innehåll_ST_plats_EV_of_Positor`
WHERE
    t.`shownPR_ID_innehåll` = 1
AND
    t.`shownST_ID_plats` = 1
;
CREATE OR REPLACE VIEW `ties`.`nPR_innehåll_ST_plats_EV_of` AS
SELECT
    positors.`Positor`,
    CAST(NULL AS decimal(5,2)) AS `Reliability`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
    -- the posit shown, picked by a window and kept by the filter outside it
    SELECT
        s.*,
        -- a tie without identifiers is one to one: for each of its anchors
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`PR_ID_innehåll`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownPR_ID_innehåll`,
        row_number() OVER (
            PARTITION BY s.`PR_innehåll_ST_plats_EV_of_Positor`, s.`ST_ID_plats`
            ORDER BY
                s.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                s.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                s.`PR_innehåll_ST_plats_EV_of_ID` DESC
        ) AS `shownST_ID_plats`
    FROM (
        SELECT
            r.*,
            -- the latest changing time with an assertion that is not a retraction, which supersedes those before it
            -- whatever its sign
            max(IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?', r.`PR_innehåll_ST_plats_EV_of_ChangedAt`, NULL)) OVER (
                PARTITION BY
                    r.`PR_innehåll_ST_plats_EV_of_Positor`,
                    r.`PR_ID_innehåll`,
                    r.`ST_ID_plats`,
                    r.`EV_ID_of`
            ) AS `inEffect`
        FROM (
            -- each posit with the latest annex row of each positor
            SELECT
                p.*,
                a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                a.`PR_innehåll_ST_plats_EV_of_Positor`,
                a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                a.`PR_innehåll_ST_plats_EV_of_Assertion`
            FROM
                `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
            JOIN (
                SELECT
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`,
                    max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                    max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
                    max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
                FROM
                    `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
                GROUP BY
                    `PR_innehåll_ST_plats_EV_of_ID`,
                    `PR_innehåll_ST_plats_EV_of_Positor`
            ) a
            ON
                a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
            WHERE
                p.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(utc_timestamp() AS datetime)
        ) r
    ) s
    WHERE
        s.`PR_innehåll_ST_plats_EV_of_Assertion` = COALESCE('+', s.`PR_innehåll_ST_plats_EV_of_Assertion`)
    AND ( -- asked for positive or negative assertions, only those at that changing time
        COALESCE('+', '?') = '?'
    OR
        s.`PR_innehåll_ST_plats_EV_of_ChangedAt` = s.`inEffect`
    )
) t
JOIN
    `dw`.`_Positor` positors
ON
    positors.`Positor` = t.`PR_innehåll_ST_plats_EV_of_Positor`
WHERE
    t.`shownPR_ID_innehåll` = 1
AND
    t.`shownST_ID_plats` = 1
;
-- the difference perspective: each changing time in the interval, with the posits in effect then as they are known now,
-- for each positor: the posit shown at each changing time is joined with the changing time until which it holds, when the
-- next changing time with an assertion that is not a retraction is
CREATE OR REPLACE VIEW `ties`.`dPR_innehåll_ST_plats_EV_of` AS
SELECT
    d.`Positor`,
    d.`inspectedTimepoint`,
    d.`Metadata_PR_innehåll_ST_plats_EV_of`,
    d.`PR_ID_innehåll`,
    d.`ST_ID_plats`,
    d.`EV_ID_of`,
    d.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    d.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    d.`PR_innehåll_ST_plats_EV_of_Positor`,
    d.`PR_innehåll_ST_plats_EV_of_Reliability`,
    d.`PR_innehåll_ST_plats_EV_of_Assertion`
FROM (
SELECT
    positors.`Positor`,
    tp.`inspectedTimepoint`,
    t.`Metadata_PR_innehåll_ST_plats_EV_of`,
    t.`PR_ID_innehåll`,
    t.`ST_ID_plats`,
    t.`EV_ID_of`,
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt`,
    t.`PR_innehåll_ST_plats_EV_of_PositedAt`,
    t.`PR_innehåll_ST_plats_EV_of_Positor`,
    t.`PR_innehåll_ST_plats_EV_of_Reliability`,
    t.`PR_innehåll_ST_plats_EV_of_Assertion`,
    -- a tie without identifiers is one to one: of the posits shown at the time, the latest for each of its anchors
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`PR_ID_innehåll`
        ORDER BY
            t.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
            t.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
            t.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
            t.`PR_innehåll_ST_plats_EV_of_ID` DESC
    ) AS `shownPR_ID_innehåll`,
    row_number() OVER (
        PARTITION BY tp.`positor`, tp.`inspectedTimepoint`, t.`ST_ID_plats`
        ORDER BY
            t.`PR_innehåll_ST_plats_EV_of_ChangedAt` DESC,
            t.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
            t.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
            t.`PR_innehåll_ST_plats_EV_of_ID` DESC
    ) AS `shownST_ID_plats`
FROM
    `dw`.`_Positor` positors
JOIN (
    SELECT DISTINCT
        `PR_innehåll_ST_plats_EV_of_Positor` AS `positor`,
        CAST(`PR_innehåll_ST_plats_EV_of_ChangedAt` AS datetime) AS `inspectedTimepoint`
    FROM
        `ties`.`PR_innehåll_ST_plats_EV_of`
    WHERE
        `PR_innehåll_ST_plats_EV_of_ChangedAt` BETWEEN CAST(@intervalStart AS datetime) AND CAST(@intervalEnd AS datetime)
) tp
ON
    tp.`positor` = positors.`Positor`
JOIN (
    SELECT
        y.*,
        lead(y.`PR_innehåll_ST_plats_EV_of_ChangedAt`) OVER (
            PARTITION BY
                y.`PR_innehåll_ST_plats_EV_of_Positor`,
                y.`PR_ID_innehåll`,
                y.`ST_ID_plats`,
                y.`EV_ID_of`
            ORDER BY y.`PR_innehåll_ST_plats_EV_of_ChangedAt`
        ) AS `until`
    FROM (
        -- one posit for each changing time with an assertion that is not a retraction: the positive one that is shown
        -- if there is one, and otherwise a negative one, which means that nothing is shown from that time on
        SELECT
            x.*
        FROM (
            SELECT
                r.*,
                row_number() OVER (
                    PARTITION BY
                        r.`PR_innehåll_ST_plats_EV_of_Positor`,
                        r.`PR_ID_innehåll`,
                        r.`ST_ID_plats`,
                        r.`EV_ID_of`,
                        r.`PR_innehåll_ST_plats_EV_of_ChangedAt`
                    ORDER BY
                        IF(r.`PR_innehåll_ST_plats_EV_of_Assertion` = '+', 0, 1),
                        r.`PR_innehåll_ST_plats_EV_of_PositedAt` DESC,
                        r.`PR_innehåll_ST_plats_EV_of_Reliability` DESC,
                        r.`PR_innehåll_ST_plats_EV_of_ID` DESC
                ) AS `shown`
            FROM (
                -- each posit with the latest annex row of each positor
                SELECT
                    p.*,
                    a.`Metadata_PR_innehåll_ST_plats_EV_of`,
                    a.`PR_innehåll_ST_plats_EV_of_Positor`,
                    a.`PR_innehåll_ST_plats_EV_of_PositedAt`,
                    a.`PR_innehåll_ST_plats_EV_of_Reliability`,
                    a.`PR_innehåll_ST_plats_EV_of_Assertion`
                FROM
                    `ties`.`PR_innehåll_ST_plats_EV_of_Posit` p
                JOIN (
                    SELECT
                        `PR_innehåll_ST_plats_EV_of_ID`,
                        `PR_innehåll_ST_plats_EV_of_Positor`,
                        max(`PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_PositedAt`,
                        max_by(`Metadata_PR_innehåll_ST_plats_EV_of`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `Metadata_PR_innehåll_ST_plats_EV_of`,
                        max_by(`PR_innehåll_ST_plats_EV_of_Reliability`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Reliability`,
                        max_by(`PR_innehåll_ST_plats_EV_of_Assertion`, `PR_innehåll_ST_plats_EV_of_PositedAt`) AS `PR_innehåll_ST_plats_EV_of_Assertion`
                    FROM
                        `ties`.`PR_innehåll_ST_plats_EV_of_Annex`
                    GROUP BY
                        `PR_innehåll_ST_plats_EV_of_ID`,
                        `PR_innehåll_ST_plats_EV_of_Positor`
                ) a
                ON
                    a.`PR_innehåll_ST_plats_EV_of_ID` = p.`PR_innehåll_ST_plats_EV_of_ID`
            ) r
            WHERE
                r.`PR_innehåll_ST_plats_EV_of_Assertion` <> '?'
        ) x
        WHERE
            x.`shown` = 1
    ) y
) t
ON
    t.`PR_innehåll_ST_plats_EV_of_Positor` = tp.`positor`
AND
    t.`PR_innehåll_ST_plats_EV_of_Assertion` = '+'
AND
    t.`PR_innehåll_ST_plats_EV_of_ChangedAt` <= CAST(tp.`inspectedTimepoint` AS datetime)
AND (
    t.`until` IS NULL
OR
    t.`until` > CAST(tp.`inspectedTimepoint` AS datetime)
)
) d
WHERE
    d.`shownPR_ID_innehåll` = 1
AND
    d.`shownST_ID_plats` = 1
;
